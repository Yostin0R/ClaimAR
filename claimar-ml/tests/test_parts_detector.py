import numpy as np
import pytest

from claimar_ml.parts_detector import PART_CODES, PartsDetector


class FakeModel:
    names = {index: name for index, name in enumerate(PART_CODES)}

    def __init__(self, results):
        self.results = results
        self.predict_arguments = None

    def predict(self, **kwargs):
        self.predict_arguments = kwargs
        return self.results


class FakeResult:
    boxes = type(
        "Boxes",
        (),
        {
            "cls": np.array([3]),
            "conf": np.array([0.91]),
            "xyxy": np.array([[10, 20, 120, 160]]),
        },
    )()
    masks = type(
        "Masks",
        (),
        {"xy": [np.array([[10, 20], [120, 20], [120, 160]])]},
    )()


def test_detect_returns_visible_part_and_segmentation(tmp_path):
    image = tmp_path / "photo.jpg"
    image.write_bytes(b"test")
    model = FakeModel([FakeResult()])

    detections = PartsDetector(model=model).detect(image)

    assert len(detections) == 1
    assert detections[0].part_code == "puerta_delantera_izq"
    assert detections[0].confidence == pytest.approx(0.91)
    assert detections[0].box_xyxy == (10.0, 20.0, 120.0, 160.0)
    assert detections[0].segmentation_xy == (
        (10.0, 20.0),
        (120.0, 20.0),
        (120.0, 160.0),
    )
    assert model.predict_arguments == {
        "source": str(image),
        "imgsz": 640,
        "conf": 0.25,
        "verbose": False,
    }


def test_detect_rejects_missing_image():
    detector = PartsDetector(model=FakeModel([]))

    with pytest.raises(FileNotFoundError, match="No se encontró la imagen"):
        detector.detect("missing.jpg")


def test_detector_rejects_model_with_different_class_catalog():
    model = FakeModel([])
    model.names = {0: "car"}

    with pytest.raises(ValueError, match="no coinciden"):
        PartsDetector(model=model)
