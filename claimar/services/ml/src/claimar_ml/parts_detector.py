"""Inferencia de partes visibles con el modelo YOLOv8-seg de ClaimAR."""

from dataclasses import dataclass
from pathlib import Path

from ultralytics import YOLO

PART_CODES = (
    "paragolpes_delantero",
    "paragolpes_trasero",
    "capo",
    "puerta_delantera_izq",
    "puerta_delantera_der",
    "puerta_trasera_izq",
    "puerta_trasera_der",
    "faro_delantero_izq",
    "faro_delantero_der",
)

DEFAULT_MODEL_PATH = (
    Path(__file__).resolve().parents[2] / "models" / "yolov8n_seg_best.pt"
)


@dataclass(frozen=True)
class PartDetection:
    """Parte visible segmentada; no representa un diagnóstico de daño."""

    part_code: str
    confidence: float
    box_xyxy: tuple[float, float, float, float]
    segmentation_xy: tuple[tuple[float, float], ...]


class PartsDetector:
    """Carga el checkpoint entrenado y devuelve partes detectadas en una foto."""

    def __init__(
        self,
        model_path: str | Path | None = None,
        *,
        model: YOLO | None = None,
    ) -> None:
        if model is not None and model_path is not None:
            raise ValueError("Indica model o model_path, no ambos.")

        if model is None:
            path = Path(model_path) if model_path is not None else DEFAULT_MODEL_PATH
            if not path.is_file():
                raise FileNotFoundError(f"No se encontró el modelo YOLO: {path}")
            model = YOLO(str(path), task="segment")

        self._model = model
        names = model.names
        labels = (
            tuple(names[index] for index in range(len(names)))
            if isinstance(names, dict)
            else tuple(names)
        )
        if labels != PART_CODES:
            raise ValueError(
                "Las clases del modelo no coinciden con el catálogo ClaimAR: "
                f"{labels}"
            )

    def detect(
        self,
        image_path: str | Path,
        *,
        confidence: float = 0.25,
        image_size: int = 640,
    ) -> list[PartDetection]:
        """Segmenta partes visibles; no estima daños ni severidad."""
        if not 0 <= confidence <= 1:
            raise ValueError("confidence debe estar entre 0 y 1.")
        if image_size <= 0:
            raise ValueError("image_size debe ser mayor que 0.")

        path = Path(image_path)
        if not path.is_file():
            raise FileNotFoundError(f"No se encontró la imagen: {path}")

        detections: list[PartDetection] = []
        results = self._model.predict(
            source=str(path),
            imgsz=image_size,
            conf=confidence,
            verbose=False,
        )
        for result in results:
            boxes = result.boxes
            if boxes is None:
                continue

            class_ids = boxes.cls.tolist()
            scores = boxes.conf.tolist()
            coordinates = boxes.xyxy.tolist()
            for index, (class_id, score, box) in enumerate(
                zip(class_ids, scores, coordinates, strict=True)
            ):
                class_index = int(class_id)
                if not 0 <= class_index < len(PART_CODES):
                    raise RuntimeError(
                        f"El modelo devolvió un índice de clase inválido: "
                        f"{class_index}"
                    )

                polygon: tuple[tuple[float, float], ...] = ()
                if result.masks is not None:
                    points = result.masks.xy[index].tolist()
                    polygon = tuple((float(x), float(y)) for x, y in points)

                detections.append(
                    PartDetection(
                        part_code=PART_CODES[class_index],
                        confidence=float(score),
                        box_xyxy=tuple(float(value) for value in box),
                        segmentation_xy=polygon,
                    )
                )

        return detections
