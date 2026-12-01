"""
ClaimAR ML Package
==================

Módulos principales:
- config: Cargador de configuración centralizado (params.yaml)
- rules_engine: Rules Engine Stage 1 (determinista, configurable)
- data_prep: Utilidades de procesamiento de datos (limpieza, mapeos, validaciones)

Uso:
    from claimar_ml import get_config, CostRulesEngine, clean_price, apply_mapping
    from claimar_ml.config import reload_config

    # Cargar config
    cfg = get_config()

    # Rules Engine
    engine = CostRulesEngine()
    result = engine.estimate(...)

    # Si cambias params.yaml en runtime:
    reload_config()
    engine.reload_config()
"""

from .config import Config, get_config, reload_config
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

__version__ = "0.1.0"
__author__ = "Derky Sánchez (IA/Datos)"

__all__ = [
    # Config
    "Config",
    "get_config",
    "reload_config",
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
]