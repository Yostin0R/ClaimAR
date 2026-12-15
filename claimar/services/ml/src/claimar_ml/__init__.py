"""
ClaimAR ML Package
==================

Módulos principales:
- config: Cargador de configuración centralizado (params.yaml)
- rules_engine: Rules Engine Stage 1 (determinista, configurable)
- data_prep: Utilidades de procesamiento de datos (limpieza, mapeos, validaciones)
- train_yolo: Entrenamiento YOLOv8n-seg (detector partes)
- verify_dataset: Validación datasets YOLO (Roboflow/Kaggle)
- download_vehiclemex: Descarga VehicleMex desde Kaggle
- parts_detector: Inferencia de partes visibles con YOLOv8-seg
- api: Servicio FastAPI interno /ia/detectar-partes

Uso:
    from claimar_ml import get_config, CostRulesEngine, clean_price, apply_mapping
    from claimar_ml.config import reload_config
    from claimar_ml.parts_detector import PartsDetector, PartDetection

    # Cargar config
    cfg = get_config()

    # Rules Engine
    engine = CostRulesEngine()
    result = engine.estimate(...)

    # Detector de partes
    detector = PartsDetector()
    parts = detector.detect("foto.jpg")

    # Si cambias params.yaml en runtime:
    reload_config()
    engine.reload_config()
"""

from .config import Config, get_config, reload_config, Settings, get_settings
from .rules_engine import (
    CostRulesEngine,
    CostBreakdown,
    TimeBreakdown,
    EstimationResult,
    SeverityLevel,
    OperationType,
    PartCode,
)
from .data_prep import (
    clean_price,
    clean_column_names,
    standardize_string,
    apply_mapping,
    create_age_bins,
    aggregate_by_groups,
    compute_ratios,
    validate_no_negative,
    validate_range,
    validate_min_samples,
    check_required_columns,
    save_with_metadata,
    load_with_metadata,
    build_part_mapping_json,
    build_fault_mapping_json,
    expand_operations,
)
from .parts_detector import PartsDetector, PartDetection, PART_CODES

# Módulos de entrenamiento (import lazy para evitar dependencias pesadas)
def _lazy_import_train_yolo():
    from .train_yolo import main as train_yolo_main
    return train_yolo_main

def _lazy_import_verify_dataset():
    from .verify_dataset import main as verify_dataset_main, verify_yolo_dataset
    return verify_dataset_main, verify_yolo_dataset

def _lazy_import_download_vehiclemex():
    from .download_vehiclemex import main as download_vehiclemex_main
    return download_vehiclemex_main

def _lazy_import_api():
    from .api import app as fastapi_app
    return fastapi_app

__version__ = "0.1.0"
__author__ = "Derky Sánchez (IA/Datos)"

__all__ = [
    # Config
    "Config",
    "get_config",
    "reload_config",
    "Settings",
    "get_settings",
    # Rules Engine
    "CostRulesEngine",
    "CostBreakdown",
    "TimeBreakdown",
    "EstimationResult",
    # Types
    "SeverityLevel",
    "OperationType",
    "PartCode",
    # Data Prep
    "clean_price",
    "clean_column_names",
    "standardize_string",
    "apply_mapping",
    "create_age_bins",
    "aggregate_by_groups",
    "compute_ratios",
    "validate_no_negative",
    "validate_range",
    "validate_min_samples",
    "check_required_columns",
    "save_with_metadata",
    "load_with_metadata",
    "build_part_mapping_json",
    "build_fault_mapping_json",
    "expand_operations",
    # Parts Detector
    "PartsDetector",
    "PartDetection",
    "PART_CODES",
    # API
    "_lazy_import_api",
    # Training (lazy)
    "_lazy_import_train_yolo",
    "_lazy_import_verify_dataset",
    "_lazy_import_download_vehiclemex",
]