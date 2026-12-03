"""FastAPI application para el servicio de detección de partes ClaimAR."""

import logging
import secrets
import tempfile
import threading
from contextlib import asynccontextmanager
from pathlib import Path
from typing import Annotated

from fastapi import Depends, FastAPI, File, HTTPException, UploadFile, status
from fastapi.responses import JSONResponse
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel, ConfigDict, Field
from starlette.concurrency import run_in_threadpool

from claimar_ml.config import get_settings
from claimar_ml.parts_detector import PART_CODES, PartDetection, PartsDetector

logger = logging.getLogger(__name__)
service_bearer = HTTPBearer(auto_error=False, scheme_name="serviceBearerAuth")


def to_camel(string: str) -> str:
    first, *rest = string.split("_")
    return first + "".join(word.capitalize() for word in rest)


# Modelos Pydantic para request/response
class DetectionResponse(BaseModel):
    """Una parte detectada con su geometría."""

    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True)

    part_code: str = Field(
        description="Código de la parte según catálogo ClaimAR (snake_case)."
    )
    confidence: float = Field(
        ge=0.0, le=1.0, description="Confianza de la detección (0-1)."
    )
    bbox: list[float] = Field(
        min_length=4,
        max_length=4,
        description="Caja delimitadora [x1, y1, x2, y2] en píxeles de la imagen original.",
    )
    segmentation: list[list[float]] = Field(
        default_factory=list,
        description="Polígono de segmentación como lista de puntos [x, y] en píxeles. Vacío si no hay máscara.",
    )


class DetectPartsResponse(BaseModel):
    """Respuesta del endpoint de detección de partes."""

    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True)

    model_version: str = Field(description="Versión/checksum del modelo usado.")
    image_width: int = Field(ge=1, description="Ancho de la imagen en píxeles.")
    image_height: int = Field(ge=1, description="Alto de la imagen en píxeles.")
    detections: list[DetectionResponse] = Field(
        default_factory=list, description="Lista de partes detectadas (puede estar vacía)."
    )


class ErrorResponse(BaseModel):
    """Formato estándar de error de la API."""

    code: str = Field(description="Código de error estable para el cliente.")
    message: str = Field(description="Mensaje legible en español.")
    details: list[dict] | None = Field(
        default=None, description="Detalles por campo cuando aplica."
    )


# Estado global de la aplicación
class AppState:
    def __init__(self) -> None:
        self.detector: PartsDetector | None = None
        self.model_version = ""
        self.model_checksum = ""
        self.inference_lock = threading.Lock()


app_state = AppState()


def compute_model_checksum(model_path: Path) -> str:
    """Calcula SHA-256 del archivo del modelo."""
    import hashlib

    sha256 = hashlib.sha256()
    with model_path.open("rb") as f:
        for chunk in iter(lambda: f.read(8192), b""):
            sha256.update(chunk)
    return sha256.hexdigest()


@asynccontextmanager
async def lifespan(_app: FastAPI):
    """Ciclo de vida: carga el modelo al iniciar y limpia al apagar."""
    settings = get_settings()
    if settings.service_token is None:
        raise RuntimeError(
            "Falta CLAIMAR_SERVICE_TOKEN. Configure un token interno de al menos "
            "32 caracteres antes de iniciar el servicio."
        )

    model_path = Path(settings.model_path)

    if not model_path.is_file():
        raise RuntimeError(
            f"Modelo no encontrado en {model_path}. "
            "Configura MODEL_PATH o coloca el checkpoint en models/yolov8n_seg_best.pt"
        )

    # Cargar y validar detector
    app_state.detector = PartsDetector(model_path=model_path)
    app_state.model_checksum = compute_model_checksum(model_path)
    # Usar el nombre del archivo como versión base + checksum corto
    app_state.model_version = f"{model_path.stem}-{app_state.model_checksum[:8]}"

    yield

    # Cleanup (si fuera necesario)
    app_state.detector = None


def require_service_token(
    credentials: Annotated[
        HTTPAuthorizationCredentials | None, Depends(service_bearer)
    ],
    settings=Depends(get_settings),
) -> None:
    """Requiere el bearer token configurado para llamadas entre servicios."""
    expected = settings.service_token
    if expected is None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=ErrorResponse(
                code="service_auth_not_configured",
                message="La autenticación interna no está configurada.",
            ).model_dump(),
        )

    if credentials is None or not secrets.compare_digest(
        credentials.credentials, expected.get_secret_value()
    ):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            headers={"WWW-Authenticate": "Bearer"},
            detail=ErrorResponse(
                code="unauthorized",
                message="Se requiere autenticación de servicio.",
            ).model_dump(),
        )


def get_detector() -> PartsDetector:
    """Dependency que provee el detector cargado."""
    if app_state.detector is None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=ErrorResponse(
                code="model_not_loaded",
                message="El modelo de detección no está disponible.",
            ).model_dump(),
        )
    return app_state.detector


def validate_image_file(image: UploadFile) -> None:
    """Valida que el archivo subido sea una imagen JPEG o PNG válida."""
    # Validar content-type declarado
    allowed_content_types = {"image/jpeg", "image/png"}
    if image.content_type not in allowed_content_types:
        raise HTTPException(
            status_code=status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            detail=ErrorResponse(
                code="unsupported_media_type",
                message="Formato de imagen no soportado. Use JPEG o PNG.",
                details=[{"field": "image", "message": "Content-Type no permitido."}],
            ).model_dump(),
        )

    # Validar extensión del nombre
    allowed_extensions = {".jpg", ".jpeg", ".png"}
    file_ext = Path(image.filename or "").suffix.lower()
    if file_ext not in allowed_extensions:
        raise HTTPException(
            status_code=status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            detail=ErrorResponse(
                code="unsupported_media_type",
                message="Extensión de archivo no soportada. Use .jpg, .jpeg o .png.",
                details=[{"field": "image", "message": "Extensión no permitida."}],
            ).model_dump(),
        )


def validate_image_content(
    image_bytes: bytes,
    *,
    content_type: str,
    max_pixels: int,
) -> tuple[int, int, str]:
    """Valida el formato real, dimensiones y contenido de una imagen."""
    from PIL import Image
    from PIL import UnidentifiedImageError
    import io

    try:
        image = Image.open(io.BytesIO(image_bytes))
        image_format = image.format
        image.verify()
        image = Image.open(io.BytesIO(image_bytes))
        width, height = image.size
        expected_format = {"image/jpeg": "JPEG", "image/png": "PNG"}[content_type]
        if image_format != expected_format:
            raise ValueError("El contenido no coincide con el formato declarado.")
        if width <= 0 or height <= 0 or width * height > max_pixels:
            raise ValueError("La imagen excede las dimensiones permitidas.")
        return width, height, image_format
    except (UnidentifiedImageError, OSError, ValueError, Image.DecompressionBombError):
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail=ErrorResponse(
                code="invalid_image",
                message="La imagen es inválida, excede el límite de píxeles o no coincide con el formato declarado.",
                details=[{"field": "image", "message": "Verifique el archivo y sus dimensiones."}],
            ).model_dump(),
        )


# Crear la aplicación FastAPI
app = FastAPI(
    title="ClaimAR Parts Detection Service",
    description="Servicio interno de detección de partes de vehículo con YOLOv8-seg.",
    version="0.1.0",
    lifespan=lifespan,
    docs_url="/docs",
    redoc_url="/redoc",
)


@app.get("/health", tags=["Sistema"], response_model=dict)
async def health_check():
    """Health check básico - no verifica el modelo."""
    return {"status": "ok", "service": "parts-detection"}


@app.get("/readiness", tags=["Sistema"])
async def readiness_check(_detector: PartsDetector = Depends(get_detector)):
    """Readiness check - verifica que el modelo esté cargado y válido."""
    return {
        "status": "ready",
        "service": "parts-detection",
        "model_version": app_state.model_version,
        "model_checksum": app_state.model_checksum,
        "classes": list(PART_CODES),
    }


@app.post(
    "/ia/detectar-partes",
    tags=["IA"],
    summary="Detecta partes visibles del vehículo en una imagen",
    description=(
        "Endpoint interno para detectar y segmentar las 9 partes del catálogo ClaimAR "
        "en una imagen JPEG o PNG. No determina daños ni severidad; solo partes visibles."
    ),
    response_model=DetectPartsResponse,
    responses={
        200: {"description": "Detección exitosa (lista puede estar vacía)"},
        401: {"model": ErrorResponse, "description": "No autenticado"},
        413: {"model": ErrorResponse, "description": "Archivo demasiado grande"},
        415: {"model": ErrorResponse, "description": "Formato no soportado (solo JPEG/PNG)"},
        422: {"model": ErrorResponse, "description": "Imagen corrupta o inválida"},
        503: {"model": ErrorResponse, "description": "Modelo no disponible"},
        500: {"model": ErrorResponse, "description": "Error interno de inferencia"},
    },
    dependencies=[Depends(require_service_token)],
)
async def detectar_partes(
    image: Annotated[UploadFile, File(description="Imagen JPEG o PNG del vehículo")],
    detector: PartsDetector = Depends(get_detector),
    settings=Depends(get_settings),
) -> DetectPartsResponse:
    """
    Detecta partes visibles del vehículo en la imagen proporcionada.

    - **image**: Imagen JPEG o PNG (máx. 10 MB por defecto, configurable).
    - **Retorna**: versión del modelo, dimensiones de la imagen y lista de detecciones.
      Cada detección incluye part_code, confidence, bbox [x1,y1,x2,y2] y segmentation polygon.
    """
    # Validar tipo y extensión
    validate_image_file(image)

    # Leer y validar contenido (con límite de tamaño)
    max_size = settings.max_upload_size_mb * 1024 * 1024
    image_bytes = await image.read(max_size + 1)
    if len(image_bytes) > max_size:
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail=ErrorResponse(
                code="file_too_large",
                message=f"El archivo excede el tamaño máximo de {settings.max_upload_size_mb} MB.",
                details=[{"field": "image", "message": f"Tamaño máximo: {max_size} bytes."}],
            ).model_dump(),
        )

    # Validar contenido real de la imagen
    width, height, image_format = validate_image_content(
        image_bytes,
        content_type=image.content_type or "",
        max_pixels=settings.max_image_pixels,
    )

    try:
        with tempfile.TemporaryDirectory() as temp_dir:
            image_path = Path(temp_dir) / (
                "image.jpg" if image_format == "JPEG" else "image.png"
            )
            image_path.write_bytes(image_bytes)
            detections = await run_in_threadpool(
                _detect_with_lock,
                detector,
                image_path,
                settings.detection_confidence,
                settings.detection_image_size,
            )
    except Exception:
        logger.exception("Falló la inferencia del detector de partes.")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=ErrorResponse(
                code="inference_failed",
                message="Falló la inferencia del modelo.",
            ).model_dump(),
        ) from None

    # Convertir a response model
    detection_responses = [
        DetectionResponse(
            part_code=d.part_code,
            confidence=d.confidence,
            bbox=list(d.box_xyxy),
            segmentation=[list(point) for point in d.segmentation_xy],
        )
        for d in detections
    ]

    return DetectPartsResponse(
        model_version=app_state.model_version,
        image_width=width,
        image_height=height,
        detections=detection_responses,
    )


def _detect_with_lock(
    detector: PartsDetector,
    image_path: Path,
    confidence: float,
    image_size: int,
) -> list[PartDetection]:
    """Serializa inferencias para no ejecutar el modelo concurrentemente."""
    with app_state.inference_lock:
        return detector.detect(
            image_path,
            confidence=confidence,
            image_size=image_size,
        )


# Handler global de excepciones para formato consistente
@app.exception_handler(HTTPException)
async def http_exception_handler(_request, exc: HTTPException):
    if isinstance(exc.detail, dict) and "code" in exc.detail:
        return JSONResponse(
            status_code=exc.status_code,
            content=exc.detail,
            headers=exc.headers,
        )
    return JSONResponse(
        status_code=exc.status_code,
        content=ErrorResponse(
            code="http_error",
            message=exc.detail if isinstance(exc.detail, str) else "Error en la petición",
        ).model_dump(),
        headers=exc.headers,
    )


@app.exception_handler(Exception)
async def generic_exception_handler(request, _exc: Exception):
    # No exponer stack traces internos
    logger.exception(
        "Error no controlado al atender %s %s", request.method, request.url.path
    )
    return JSONResponse(
        status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
        content=ErrorResponse(
            code="internal_error",
            message="Error interno del servidor.",
        ).model_dump(),
    )