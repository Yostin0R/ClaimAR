"""Tests para el endpoint /ia/detectar-partes de la API ClaimAR."""

import io
from pathlib import Path

import pytest
from fastapi.testclient import TestClient
from PIL import Image
from pydantic import SecretStr, ValidationError

from claimar_ml.config import Settings
from claimar_ml.api import (
    app,
    DetectionResponse,
    DetectPartsResponse,
    app_state,
    get_detector,
    get_settings,
)
from claimar_ml.parts_detector import (
    DEFAULT_MODEL_PATH,
    PART_CODES,
    PartDetection,
    PartsDetector,
)


# --- Fixtures ---

class FakeDetector:
    """Detector falso para tests unitarios sin modelo real."""

    def __init__(self, detections: list[PartDetection] | None = None):
        self.detections = detections or []
        self.called_with = None

    def detect(self, image_path: str | Path, *, confidence: float = 0.25, image_size: int = 640) -> list[PartDetection]:
        self.called_with = {"image_path": str(image_path), "confidence": confidence, "image_size": image_size}
        return self.detections


def create_test_image(width: int = 640, height: int = 480, format: str = "JPEG") -> bytes:
    """Crea una imagen de prueba válida en bytes."""
    img = Image.new("RGB", (width, height), color="red")
    buf = io.BytesIO()
    img.save(buf, format=format)
    return buf.getvalue()


def create_fake_detector_with_detections() -> FakeDetector:
    """Crea un detector falso con detecciones de ejemplo."""
    detections = [
        PartDetection(
            part_code="paragolpes_delantero",
            confidence=0.92,
            box_xyxy=(10.0, 20.0, 120.0, 160.0),
            segmentation_xy=((10.0, 20.0), (120.0, 20.0), (120.0, 160.0), (10.0, 160.0)),
        ),
        PartDetection(
            part_code="capo",
            confidence=0.87,
            box_xyxy=(200.0, 50.0, 400.0, 200.0),
            segmentation_xy=(),
        ),
    ]
    return FakeDetector(detections)


def create_fake_detector_empty() -> FakeDetector:
    """Crea un detector falso que no devuelve detecciones."""
    return FakeDetector([])


# Configuración de prueba
class TestSettings:
    model_path: str = "models/yolov8n_seg_best.pt"
    service_token: SecretStr = SecretStr("test-service-token-" + "x" * 32)
    max_upload_size_mb: int = 10
    max_image_pixels: int = 1_000_000
    detection_confidence: float = 0.25
    detection_image_size: int = 640


@pytest.fixture(scope="function")
def client():
    """Cliente de prueba FastAPI - configura estado de prueba antes de crear."""
    # Configurar estado de prueba ANTES de crear TestClient
    app_state.detector = None
    app_state.model_version = "yolov8n_seg_best-test1234"
    app_state.model_checksum = "test1234567890abcdef"

    # Override settings para tests
    test_settings = TestSettings()
    app.dependency_overrides[get_settings] = lambda: test_settings

    test_client = TestClient(
        app,
        headers={
            "Authorization": f"Bearer {test_settings.service_token.get_secret_value()}"
        },
    )
    yield test_client

    # Cleanup
    app.dependency_overrides.clear()
    app_state.detector = None
    app_state.model_version = ""
    app_state.model_checksum = ""


@pytest.fixture
def override_detector_with_detections():
    """Override del detector con detecciones."""
    fake = create_fake_detector_with_detections()
    app.dependency_overrides[get_detector] = lambda: fake
    app_state.detector = fake
    yield fake
    # No limpiar aquí - el fixture client lo hace


@pytest.fixture
def override_detector_empty():
    """Override del detector sin detecciones."""
    fake = create_fake_detector_empty()
    app.dependency_overrides[get_detector] = lambda: fake
    app_state.detector = fake
    yield fake


@pytest.fixture
def override_detector_none():
    """Simula detector no cargado (app_state.detector = None)."""
    # NO sobrescribir get_detector - dejar que verifique app_state.detector
    app_state.detector = None
    yield
    # Cleanup lo hace el fixture client


# --- Tests de validación de archivo ---

class TestFileValidation:
    """Tests de validación de archivo subido."""

    def test_rejects_non_image_content_type(self, client, override_detector_empty):
        """Rechaza content-type no soportado."""
        files = {"image": ("test.txt", b"not an image", "text/plain")}
        response = client.post("/ia/detectar-partes", files=files)
        assert response.status_code == 415
        data = response.json()
        assert data["code"] == "unsupported_media_type"
        assert "JPEG o PNG" in data["message"]

    def test_rejects_invalid_extension(self, client, override_detector_empty):
        """Rechaza extensión no permitida."""
        files = {"image": ("test.gif", b"fake", "image/gif")}
        response = client.post("/ia/detectar-partes", files=files)
        assert response.status_code == 415
        data = response.json()
        assert data["code"] == "unsupported_media_type"

    def test_accepts_jpeg_extension(self, client, override_detector_empty):
        """Acepta extensión .jpg."""
        img_bytes = create_test_image(format="JPEG")
        files = {"image": ("test.jpg", img_bytes, "image/jpeg")}
        response = client.post("/ia/detectar-partes", files=files)
        assert response.status_code == 200

    def test_accepts_png_extension(self, client, override_detector_empty):
        """Acepta extensión .png."""
        img_bytes = create_test_image(format="PNG")
        files = {"image": ("test.png", img_bytes, "image/png")}
        response = client.post("/ia/detectar-partes", files=files)
        assert response.status_code == 200

    def test_rejects_file_too_large(self, client, override_detector_empty):
        """Rechaza archivo que excede el límite."""
        # Crear imagen grande (>10MB)
        large_img = b"x" * (11 * 1024 * 1024)
        files = {"image": ("large.jpg", large_img, "image/jpeg")}
        response = client.post("/ia/detectar-partes", files=files)
        assert response.status_code == 413
        data = response.json()
        assert data["code"] == "file_too_large"

    def test_rejects_corrupt_image(self, client, override_detector_empty):
        """Rechaza imagen corrupta."""
        files = {"image": ("corrupt.jpg", b"not a real image", "image/jpeg")}
        response = client.post("/ia/detectar-partes", files=files)
        assert response.status_code == 422
        data = response.json()
        assert data["code"] == "invalid_image"

    def test_rejects_image_exceeding_pixel_limit(self, client, override_detector_empty):
        image_bytes = create_test_image(width=1024, height=1024)
        files = {"image": ("large-dimensions.jpg", image_bytes, "image/jpeg")}

        response = client.post("/ia/detectar-partes", files=files)

        assert response.status_code == 422
        assert response.json()["code"] == "invalid_image"

    def test_rejects_mismatched_declared_image_format(
        self, client, override_detector_empty
    ):
        image_bytes = create_test_image(format="PNG")
        files = {"image": ("test.jpg", image_bytes, "image/jpeg")}

        response = client.post("/ia/detectar-partes", files=files)

        assert response.status_code == 422
        assert response.json()["code"] == "invalid_image"


# --- Tests de respuesta exitosa ---

class TestSuccessfulDetection:
    """Tests de detección exitosa."""

    def test_returns_detections_with_correct_structure(
        self, client, override_detector_with_detections
    ):
        """Devuelve detecciones con estructura correcta."""
        img_bytes = create_test_image(640, 480)
        files = {"image": ("test.jpg", img_bytes, "image/jpeg")}
        response = client.post("/ia/detectar-partes", files=files)

        assert response.status_code == 200
        data = response.json()

        # Verificar estructura principal
        assert set(data) == {
            "modelVersion",
            "imageWidth",
            "imageHeight",
            "detections",
        }
        assert "modelVersion" in data
        assert data["imageWidth"] == 640
        assert data["imageHeight"] == 480
        assert "detections" in data
        assert len(data["detections"]) == 2

        # Verificar primera detección
        det1 = data["detections"][0]
        assert det1["partCode"] == "paragolpes_delantero"
        assert det1["confidence"] == pytest.approx(0.92)
        assert det1["bbox"] == [10.0, 20.0, 120.0, 160.0]
        assert len(det1["segmentation"]) == 4  # 4 puntos del polígono

        # Verificar segunda detección (sin segmentación)
        det2 = data["detections"][1]
        assert det2["partCode"] == "capo"
        assert det2["confidence"] == pytest.approx(0.87)
        assert det2["bbox"] == [200.0, 50.0, 400.0, 200.0]
        assert det2["segmentation"] == []

    def test_inference_failure_is_not_returned_as_empty_success(
        self, client, override_detector_empty, monkeypatch
    ):
        def fail_inference(*_args, **_kwargs):
            raise RuntimeError("internal model detail")

        monkeypatch.setattr(override_detector_empty, "detect", fail_inference)
        response = client.post(
            "/ia/detectar-partes",
            files={"image": ("test.jpg", create_test_image(), "image/jpeg")},
        )

        assert response.status_code == 500
        assert response.json()["code"] == "inference_failed"
        assert "internal model detail" not in response.text

    def test_returns_empty_list_when_no_detections(self, client, override_detector_empty):
        """Devuelve lista vacía cuando no hay detecciones."""
        img_bytes = create_test_image(640, 480)
        files = {"image": ("test.jpg", img_bytes, "image/jpeg")}
        response = client.post("/ia/detectar-partes", files=files)

        assert response.status_code == 200
        data = response.json()
        assert data["detections"] == []
        assert data["imageWidth"] == 640
        assert data["imageHeight"] == 480

    def test_model_version_is_set(self, client, override_detector_empty):
        """La versión del modelo está configurada (no vacía)."""
        img_bytes = create_test_image()
        files = {"image": ("test.jpg", img_bytes, "image/jpeg")}
        response = client.post("/ia/detectar-partes", files=files)

        assert response.status_code == 200
        data = response.json()
        assert "modelVersion" in data
        assert data["modelVersion"] != ""
        assert "yolov8n_seg_best" in data["modelVersion"]


# --- Tests de health/readiness ---

class TestHealthEndpoints:
    """Tests de endpoints de salud."""

    def test_health_endpoint(self, client):
        """Health check básico."""
        response = client.get("/health")
        assert response.status_code == 200
        data = response.json()
        assert data["status"] == "ok"
        assert data["service"] == "parts-detection"

    def test_readiness_endpoint_when_model_loaded(
        self, client, override_detector_empty
    ):
        """Readiness check cuando el modelo está cargado."""
        response = client.get("/readiness")
        assert response.status_code == 200
        data = response.json()
        assert data["status"] == "ready"
        assert data["service"] == "parts-detection"
        assert "model_version" in data
        assert "model_checksum" in data
        assert data["classes"] == list(PART_CODES)


# --- Tests de errores de modelo ---

class TestModelErrors:
    """Tests de errores relacionados con el modelo."""

    def test_503_when_detector_not_loaded(self, client, override_detector_none):
        """503 cuando el detector no está cargado."""
        img_bytes = create_test_image()
        files = {"image": ("test.jpg", img_bytes, "image/jpeg")}
        response = client.post("/ia/detectar-partes", files=files)
        assert response.status_code == 503
        data = response.json()
        assert data["code"] == "model_not_loaded"


class TestServiceAuthentication:
    def test_rejects_service_tokens_shorter_than_32_characters(self):
        with pytest.raises(ValidationError):
            Settings(service_token="x" * 31)

    def test_startup_fails_when_service_token_is_not_configured(self, monkeypatch):
        monkeypatch.setattr(
            "claimar_ml.api.get_settings",
            lambda: Settings(service_token=None),
        )

        with pytest.raises(RuntimeError, match="CLAIMAR_SERVICE_TOKEN"):
            with TestClient(app):
                pass

    def test_rejects_missing_bearer_token(self, client, override_detector_empty):
        response = client.post(
            "/ia/detectar-partes",
            files={"image": ("test.jpg", create_test_image(), "image/jpeg")},
            headers={"Authorization": ""},
        )

        assert response.status_code == 401
        assert response.json()["code"] == "unauthorized"
        assert response.headers["www-authenticate"] == "Bearer"

    def test_rejects_invalid_bearer_token(self, client, override_detector_empty):
        response = client.post(
            "/ia/detectar-partes",
            files={"image": ("test.jpg", create_test_image(), "image/jpeg")},
            headers={"Authorization": "Bearer invalid-token"},
        )

        assert response.status_code == 401
        assert response.json()["code"] == "unauthorized"

    def test_returns_503_if_service_token_is_not_configured(
        self, client, override_detector_empty
    ):
        unconfigured_settings = TestSettings()
        unconfigured_settings.service_token = None
        app.dependency_overrides[get_settings] = lambda: unconfigured_settings

        response = client.post(
            "/ia/detectar-partes",
            files={"image": ("test.jpg", create_test_image(), "image/jpeg")},
        )

        assert response.status_code == 503
        assert response.json()["code"] == "service_auth_not_configured"


# --- Tests de validación de response model ---

class TestResponseModels:
    """Tests de validación de modelos de respuesta."""

    def test_detection_response_validation(self):
        """Valida DetectionResponse con datos correctos."""
        resp = DetectionResponse(
            part_code="paragolpes_delantero",
            confidence=0.9,
            bbox=[10.0, 20.0, 100.0, 200.0],
            segmentation=[[10.0, 20.0], [100.0, 20.0], [100.0, 200.0]],
        )
        assert resp.part_code == "paragolpes_delantero"
        assert resp.confidence == 0.9

    def test_detection_response_rejects_invalid_confidence(self):
        """Rechaza confidence fuera de rango."""
        with pytest.raises(ValueError):
            DetectionResponse(
                part_code="paragolpes_delantero",
                confidence=1.5,  # inválido
                bbox=[10.0, 20.0, 100.0, 200.0],
            )

    def test_detection_response_rejects_invalid_bbox(self):
        """Rechaza bbox con longitud incorrecta."""
        with pytest.raises(ValueError):
            DetectionResponse(
                part_code="paragolpes_delantero",
                confidence=0.9,
                bbox=[10.0, 20.0],  # debe ser 4 elementos
            )

    def test_detect_parts_response_validation(self):
        """Valida DetectPartsResponse completo."""
        resp = DetectPartsResponse(
            model_version="yolov8n_seg_best-abc12345",
            image_width=640,
            image_height=480,
            detections=[
                DetectionResponse(
                    part_code="paragolpes_delantero",
                    confidence=0.9,
                    bbox=[10.0, 20.0, 100.0, 200.0],
                    segmentation=[[10.0, 20.0], [100.0, 20.0]],
                )
            ],
        )
        assert resp.image_width == 640
        assert len(resp.detections) == 1


# --- Tests de integración con detector real (opcional, requiere modelo) ---

@pytest.mark.integration
class TestRealDetectorIntegration:
    """Prueba opcional de carga e inferencia con el checkpoint real."""

    def test_real_inference_if_model_exists(self, tmp_path):
        """Ejecuta una imagen sintética cuando el checkpoint está disponible."""
        if not DEFAULT_MODEL_PATH.is_file():
            pytest.skip("No está instalado el checkpoint de integración.")

        image_bytes = create_test_image(width=640, height=480)
        image_path = tmp_path / "test-real-detector.jpg"
        image_path.write_bytes(image_bytes)
        detections = PartsDetector().detect(image_path)

        assert isinstance(detections, list)
        assert all(detection.part_code in PART_CODES for detection in detections)


# --- Tests de error format ---

class TestErrorFormat:
    """Tests de formato de errores consistente."""

    def test_error_response_has_code_and_message(self, client, override_detector_empty):
        """Todos los errores tienen code y message."""
        files = {"image": ("test.txt", b"x", "text/plain")}
        response = client.post("/ia/detectar-partes", files=files)
        data = response.json()
        assert "code" in data
        assert "message" in data
        assert isinstance(data["message"], str)
        assert len(data["message"]) > 0

    def test_no_stack_traces_in_errors(self, client, override_detector_empty):
        """Los errores no exponen stack traces."""
        files = {"image": ("test.txt", b"x", "text/plain")}
        response = client.post("/ia/detectar-partes", files=files)
        data = response.json()
        # Verificar que no hay traceback ni rutas internas
        error_str = str(data)
        assert "traceback" not in error_str.lower()
        assert "file " not in error_str.lower() or "field" in error_str.lower()


def test_generated_openapi_matches_endpoint_contract():
    schema = app.openapi()
    operation = schema["paths"]["/ia/detectar-partes"]["post"]
    multipart_schema = operation["requestBody"]["content"]["multipart/form-data"][
        "schema"
    ]
    request_schema = schema["components"]["schemas"][
        multipart_schema["$ref"].rsplit("/", maxsplit=1)[-1]
    ]

    assert request_schema["properties"].keys() == {"image"}
    assert operation["security"] == [{"serviceBearerAuth": []}]
    response_schema = schema["components"]["schemas"]["DetectPartsResponse"]
    assert response_schema["properties"].keys() == {
        "modelVersion",
        "imageWidth",
        "imageHeight",
        "detections",
    }