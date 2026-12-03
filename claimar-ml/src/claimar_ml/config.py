"""
ClaimAR ML - Configuration Loader
Centraliza TODA la configuración en params.yaml (single source of truth).
Ningún valor hardcodeado en el código: todo viene de config.
"""

from pathlib import Path
from typing import Any, Dict, Optional
import yaml
import functools
from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict
from pydantic import SecretStr


class Config:
    """
    Singleton configuration loader.
    Carga params.yaml una vez y provee acceso tipado a todas las secciones.
    """

    _instance: Optional["Config"] = None
    _data: Dict[str, Any] = {}

    def __new__(cls, config_path: Optional[Path] = None):
        if cls._instance is None:
            cls._instance = super().__new__(cls)
            cls._instance._load(config_path)
        return cls._instance

    def _load(self, config_path: Optional[Path] = None):
        """Carga params.yaml desde ruta dada o busca en ubicaciones estándar."""
        if config_path is None:
            # Buscar en ubicaciones estándar
            search_paths = [
                Path.cwd() / "params.yaml",
                Path(__file__).parent.parent.parent / "params.yaml",  # claimar-ml/params.yaml
                Path("/home/derky/escritorio/proyecto/claimar-ml/params.yaml"),
            ]
            for p in search_paths:
                if p.exists():
                    config_path = p
                    break
            else:
                raise FileNotFoundError("No se encontró params.yaml en ubicaciones estándar")

        with open(config_path, "r", encoding="utf-8") as f:
            self._data = yaml.safe_load(f)

        self._config_path = config_path
        print(f"✅ Config cargada desde: {config_path}")

    def get(self, key: str, default: Any = None) -> Any:
        """Acceso por clave anidada: 'section.subsection.key'"""
        keys = key.split(".")
        value = self._data
        for k in keys:
            if isinstance(value, dict) and k in value:
                value = value[k]
            else:
                return default
        return value

    def section(self, name: str) -> Dict[str, Any]:
        """Devuelve sección completa como dict."""
        return self._data.get(name, {})

    @property
    def prices(self) -> Dict:
        return self.section("prices")

    @property
    def repair_orders(self) -> Dict:
        return self.section("repair_orders")

    @property
    def rules_engine(self) -> Dict:
        return self.section("rules_engine")

    @property
    def training(self) -> Dict:
        return self.section("training")

    @property
    def mlflow(self) -> Dict:
        return self.section("mlflow")

    @property
    def data_paths(self) -> Dict:
        return self.section("data")

    # --- Helpers tipados para Rules Engine ---

    def severity_factors_cost(self) -> Dict[str, float]:
        return self.rules_engine.get("severity_factors_cost", {})

    def severity_factors_time(self) -> Dict[str, float]:
        return self.rules_engine.get("severity_factors_time", {})

    def vehicle_factors(self) -> Dict:
        return self.rules_engine.get("vehicle_factors", {})

    def year_factors(self) -> Dict[str, float]:
        # params.yaml usa claves string "2024-2025": 1.0
        return self.rules_engine.get("year_factors", {})

    def region_factors(self) -> Dict[str, float]:
        return self.rules_engine.get("region_factors", {})

    def technician_factors(self) -> Dict[str, float]:
        return self.rules_engine.get("technician_factors", {})

    def operation_ratios_cost(self) -> Dict[str, float]:
        return self.prices.get("operation_ratios_cost", {})

    def operation_ratios_time(self) -> Dict[str, float]:
        return self.prices.get("operation_ratios_time", {})

    def painted_parts(self) -> set:
        return set(self.prices.get("painted_parts", []))

    def alignment_parts(self) -> set:
        return set(self.prices.get("alignment_parts", []))

    def alignment_fixed_cost(self) -> float:
        return self.prices.get("alignment_fixed_cost", 75.0)

    def alignment_fixed_hours(self) -> float:
        return self.prices.get("alignment_fixed_hours", 0.5)

    def claimar_parts(self) -> list:
        return self.prices.get("claimar_parts", [])

    def operations(self) -> list:
        return self.prices.get("operations", [])

    def age_bins(self) -> list:
        return self.repair_orders.get("age_bins", [])

    def fault_mapping(self) -> Dict:
        return self.repair_orders.get("fault_mapping", {})

    def min_samples_per_group(self) -> int:
        return self.repair_orders.get("min_samples_per_group", 5)

    # Targets de métricas
    def targets(self) -> Dict:
        return self.training.get("targets", {})


# Instancia global (singleton)
_config: Optional[Config] = None


def get_config(config_path: Optional[Path] = None) -> Config:
    """Obtiene instancia singleton de Config."""
    global _config
    if _config is None:
        _config = Config(config_path)
    return _config


def reload_config(config_path: Optional[Path] = None) -> Config:
    """Fuerza recarga de configuración (útil en tests/notebooks)."""
    global _config
    _config = Config(config_path)
    return _config


# --- Decorador para inyección de config en funciones ---

def with_config(func):
    """Decorador que inyecta config como primer argumento."""
    @functools.wraps(func)
    def wrapper(*args, **kwargs):
        cfg = get_config()
        return func(cfg, *args, **kwargs)
    return wrapper


# --- Uso directo en notebooks/scripts ---
if __name__ == "__main__":
    cfg = get_config()
    print("=== CONFIG LOAD TEST ===")
    print(f"ClaimAR parts: {cfg.claimar_parts()}")
    print(f"Operations: {cfg.operations()}")
    print(f"Severity factors cost: {cfg.severity_factors_cost()}")
    print(f"Painted parts: {cfg.painted_parts()}")
    print(f"Alignment fixed cost: {cfg.alignment_fixed_cost()}")
    print(f"Fault mapping keys: {list(cfg.fault_mapping().keys())}")
    print(f"Targets: {cfg.targets()}")


# --- Settings para API (Pydantic Settings) ---

class Settings(BaseSettings):
    """Configuración del servicio de API (se puede sobrescribir con variables de entorno)."""

    model_config = SettingsConfigDict(
        env_prefix="CLAIMAR_",
        case_sensitive=False,
        extra="ignore",
    )

    # Ruta al modelo (archivo .pt)
    model_path: str = Field(
        default="models/yolov8n_seg_best.pt",
        description="Ruta al checkpoint YOLOv8-seg entrenado.",
    )

    service_token: SecretStr | None = Field(
        default=None,
        min_length=32,
        description="Token bearer interno requerido para invocar el servicio.",
    )

    # Límites de carga
    max_upload_size_mb: int = Field(
        default=10,
        ge=1,
        le=100,
        description="Tamaño máximo de archivo subido en MB.",
    )
    max_image_pixels: int = Field(
        default=40_000_000,
        ge=1,
        description="Cantidad máxima de píxeles aceptada por imagen.",
    )

    # Parámetros de inferencia
    detection_confidence: float = Field(
        default=0.25,
        ge=0.0,
        le=1.0,
        description="Umbral de confianza para detección.",
    )
    detection_image_size: int = Field(
        default=640,
        ge=320,
        le=1280,
        description="Tamaño de imagen para inferencia (imgsz).",
    )


# Instancia global de settings
_settings: Settings | None = None


def get_settings() -> Settings:
    """Obtiene la instancia singleton de Settings."""
    global _settings
    if _settings is None:
        _settings = Settings()
    return _settings