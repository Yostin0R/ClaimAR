"""
ClaimAR Rules Engine - Stage 1 (Deterministic Base Costs/Times)

Arquitectura Híbrida Rules + ML (Two-Stage Ligero):
- Stage 1: Rules Engine determinista (este archivo) — 100% testeable, auditable, configurable
- Stage 2: XGBoost Residual ML — aprende correcciones sobre salida Stage 1

TODA LA CONFIGURACIÓN VIENE DE params.yaml (via Config singleton).
Cero hardcodeo: para cambiar factores, edita params.yaml y recarga.

Uso:
    from claimar_ml.rules_engine import CostRulesEngine
    from claimar_ml.config import get_config, reload_config

    # Opcional: forzar recarga si cambiaste params.yaml en runtime
    reload_config()

    engine = CostRulesEngine()
    result = engine.estimate(
        partes_dañadas=['paragolpes_delantero', 'faro_delantero_izq'],
        severidad_por_parte={'paragolpes_delantero': 'moderado', 'faro_delantero_izq': 'leve'},
        vehicle_info={'brand': 'toyota', 'model': 'corolla', 'year': 2022},
        region='quito'
    )
"""

from dataclasses import dataclass
from typing import Dict, List, Optional, Literal, Set
from pathlib import Path
import pandas as pd
import json

from .config import get_config, Config


# ============================================================
# TIPOS
# ============================================================

SeverityLevel = Literal['leve', 'moderado', 'grave', 'perdida_total']
OperationType = Literal['repuesto', 'mano_obra', 'pintura', 'alineacion']
PartCode = Literal[
    'paragolpes_delantero', 'paragolpes_trasero', 'capo',
    'puerta_delantera_izq', 'puerta_delantera_der',
    'puerta_trasera_izq', 'puerta_trasera_der',
    'faro_delantero_izq', 'faro_delantero_der'
]


@dataclass
class CostBreakdown:
    """Desglose de costo por parte × operación"""
    part_code: PartCode
    operation: OperationType
    base_cost_usd: float
    severity_factor: float
    vehicle_factor: float
    region_factor: float
    final_cost_usd: float


@dataclass
class TimeBreakdown:
    """Desglose de tiempo por parte × operación"""
    part_code: PartCode
    operation: OperationType
    base_hours: float
    severity_factor: float
    vehicle_factor: float
    technician_factor: float
    final_hours: float


@dataclass
class EstimationResult:
    """Resultado completo de estimación"""
    costo_total_usd: float
    tiempo_total_horas: float
    desglose_costos: List[CostBreakdown]
    desglose_tiempos: List[TimeBreakdown]
    confianza: float  # 0.0 - 1.0 basado en disponibilidad de datos
    metadata: Dict


# ============================================================
# MOTOR DE REGLAS (100% Configurable via params.yaml)
# ============================================================

class CostRulesEngine:
    """
    Motor determinista de estimación costos/tiempos (Stage 1).

    Fórmula costo final por parte × operación:
        costo_final = costo_base_repuesto × ratio_operación
                      × factor_severidad × factor_vehículo × factor_año × factor_región

    Fórmula tiempo final por parte × operación:
        tiempo_final = horas_base × ratio_operación_tiempo
                       × factor_severidad_tiempo × factor_vehículo × factor_técnico

    TODOS los factores se leen de params.yaml via Config singleton.
    """

    def __init__(
        self,
        costs_ref_path: Optional[Path] = None,
        times_ref_path: Optional[Path] = None,
        config: Optional[Config] = None
    ):
        """
        Args:
            costs_ref_path: CSV con columnas [part_code, operation, brand, model, year, cost_usd]
            times_ref_path: CSV con columnas [fault_type, fault_level, car_age_bin, avg_hours, ...]
            config: Instancia Config (usa singleton global si None)
        """
        self.config = config or get_config()
        self.costs_df = None
        self.times_df = None

        if costs_ref_path and costs_ref_path.exists():
            self.costs_df = pd.read_csv(costs_ref_path)
            print(f"✅ Costos referencia cargados: {len(self.costs_df)} filas")

        if times_ref_path and times_ref_path.exists():
            self.times_df = pd.read_csv(times_ref_path)
            print(f"✅ Tiempos referencia cargados: {len(self.times_df)} filas")

        # Cargar configuración dinámica
        self._load_config()

    def _load_config(self):
        """Carga todos los factores desde params.yaml (recargable en runtime)."""
        cfg = self.config

        # Factores severidad
        self.SEVERITY_FACTORS_COST = cfg.severity_factors_cost()
        self.SEVERITY_FACTORS_TIME = cfg.severity_factors_time()

        # Factores vehículo
        self.VEHICLE_FACTORS = cfg.vehicle_factors()
        # Factores año - parsear claves string "2024-2025" -> (2024, 2025)
        raw_year_factors = cfg.year_factors()
        self.YEAR_FACTORS = {}
        for k, v in raw_year_factors.items():
            if isinstance(k, str) and '-' in k:
                parts = k.split('-')
                if len(parts) == 2:
                    try:
                        y_min = int(parts[0])
                        y_max = int(parts[1])
                        self.YEAR_FACTORS[(y_min, y_max)] = v
                    except ValueError:
                        self.YEAR_FACTORS[k] = v
                else:
                    self.YEAR_FACTORS[k] = v
            else:
                self.YEAR_FACTORS[k] = v

        # Factores región/técnico
        self.REGION_FACTORS = cfg.region_factors()
        self.TECHNICIAN_FACTORS = cfg.technician_factors()

        # Ratios operación
        self.OPERATION_RATIOS_COST = cfg.operation_ratios_cost()
        self.OPERATION_RATIOS_TIME = cfg.operation_ratios_time()

        # Partes especiales
        self.PAINTED_PARTS: Set[PartCode] = cfg.painted_parts()
        self.ALIGNMENT_PARTS: Set[PartCode] = cfg.alignment_parts()

        # Valores fijos
        self.ALIGNMENT_FIXED_COST = cfg.alignment_fixed_cost()
        self.ALIGNMENT_FIXED_HOURS = cfg.alignment_fixed_hours()

        # Partes ClaimAR y operaciones
        self.CLAIMAR_PARTS = cfg.claimar_parts()
        self.OPERATIONS = cfg.operations()

        # Costos default hardcoded (fallback si no hay CSV)
        self.DEFAULT_COSTS = {
            'paragolpes_delantero': 450,
            'paragolpes_trasero': 400,
            'capo': 500,
            'puerta_delantera_izq': 600,
            'puerta_delantera_der': 600,
            'puerta_trasera_izq': 550,
            'puerta_trasera_der': 550,
            'faro_delantero_izq': 350,
            'faro_delantero_der': 350,
        }

        # Horas default hardcoded (fallback si no hay CSV)
        self.DEFAULT_HOURS = {
            'paragolpes_delantero': 3.0,
            'paragolpes_trasero': 2.5,
            'capo': 2.0,
            'puerta_delantera_izq': 4.0,
            'puerta_delantera_der': 4.0,
            'puerta_trasera_izq': 3.5,
            'puerta_trasera_der': 3.5,
            'faro_delantero_izq': 1.5,
            'faro_delantero_der': 1.5,
        }

    def reload_config(self):
        """Recarga configuración desde params.yaml (útil si cambió el archivo)."""
        self.config = get_config()
        self._load_config()
        print("🔄 Configuración recargada desde params.yaml")

    # ============================================================
    # MÉTODOS AUXILIARES (Leen de config dinámica)
    # ============================================================

    def _get_base_cost(self, part_code: PartCode, operation: OperationType,
                       brand: str, model: str, year: int) -> float:
        """Obtiene costo base de tabla referencia o calcula por defecto."""

        if self.costs_df is not None:
            # Buscar match exacto
            mask = (
                (self.costs_df['part_code'] == part_code) &
                (self.costs_df['operation'] == operation) &
                (self.costs_df['brand'].str.lower() == brand.lower()) &
                (self.costs_df['model'].str.lower() == model.lower()) &
                (self.costs_df['year'] == year)
            )
            matches = self.costs_df[mask]
            if len(matches) > 0:
                return float(matches['cost_usd'].iloc[0])

            # Fallback: mismo parte/op, cualquier marca/modelo/año → promedio
            mask2 = (
                (self.costs_df['part_code'] == part_code) &
                (self.costs_df['operation'] == operation)
            )
            matches2 = self.costs_df[mask2]
            if len(matches2) > 0:
                return float(matches2['cost_usd'].mean())

        # Fallback hardcoded
        base = self.DEFAULT_COSTS.get(part_code, 400)
        return base * self.OPERATION_RATIOS_COST.get(operation, 1.0)

    def _get_base_hours(self, part_code: PartCode, operation: OperationType,
                        fault_category: str, fault_level: str, car_age_bin: str) -> float:
        """Obtiene horas base de tabla tiempos referencia."""

        if self.times_df is not None:
            fault_cat = self._part_to_fault_category(part_code)

            mask = (
                (self.times_df['fault_category'] == fault_cat) &
                (self.times_df['fault_level'] == fault_level) &
                (self.times_df['car_age_bin'] == car_age_bin)
            )
            matches = self.times_df[mask]
            if len(matches) > 0:
                return float(matches['avg_hours'].iloc[0]) * self.OPERATION_RATIOS_TIME.get(operation, 1.0)

        # Fallback hardcoded
        base = self.DEFAULT_HOURS.get(part_code, 2.0)
        return base * self.OPERATION_RATIOS_TIME.get(operation, 1.0)

    def _part_to_fault_category(self, part_code: PartCode) -> str:
        """Mapea parte ClaimAR → fault_category de repair_orders (configurable)."""
        # Por ahora mapeo fijo; en futuro se puede mover a params.yaml
        mapping = {
            'paragolpes_delantero': 'carroceria_pintura',
            'paragolpes_trasero': 'carroceria_pintura',
            'capo': 'carroceria_pintura',
            'puerta_delantera_izq': 'carroceria_pintura',
            'puerta_delantera_der': 'carroceria_pintura',
            'puerta_trasera_izq': 'carroceria_pintura',
            'puerta_trasera_der': 'carroceria_pintura',
            'faro_delantero_izq': 'electrico',
            'faro_delantero_der': 'electrico',
        }
        return mapping.get(part_code, 'carroceria_pintura')

    def _get_severity_factor(self, severity: SeverityLevel, cost_or_time: str) -> float:
        if cost_or_time == 'cost':
            return self.SEVERITY_FACTORS_COST.get(severity, 1.0)
        return self.SEVERITY_FACTORS_TIME.get(severity, 1.0)

    def _get_vehicle_factor(self, brand: str, model: str, year: int) -> float:
        brand = brand.lower()
        model = model.lower()
        brand_factors = self.VEHICLE_FACTORS.get(brand, self.VEHICLE_FACTORS.get('default', {}))
        model_factor = brand_factors.get(model, brand_factors.get('default', 1.0))

        # Factor año
        year_factor = 1.0
        for (y_min, y_max), factor in self.YEAR_FACTORS.items():
            if y_min <= year <= y_max:
                year_factor = factor
                break

        return model_factor * year_factor

    def _get_region_factor(self, region: str) -> float:
        return self.REGION_FACTORS.get(region.lower(), self.REGION_FACTORS.get('default', 1.0))

    def _get_technician_factor(self, level: str) -> float:
        return self.TECHNICIAN_FACTORS.get(level.lower(), self.TECHNICIAN_FACTORS.get('default', 1.0))

    # ============================================================
    # API PRINCIPAL
    # ============================================================

    def estimate(
        self,
        partes_dañadas: List[PartCode],
        severidad_por_parte: Dict[PartCode, SeverityLevel],
        vehicle_info: Dict,
        region: str = 'quito',
        technician_level: str = 'medio',
        fault_category: str = 'carroceria_pintura',
        fault_level: str = 'moderado',
        car_age_bin: str = '4-7_seminuevo'
    ) -> EstimationResult:
        """
        Estima costo y tiempo total para un caso.

        Args:
            partes_dañadas: Lista de códigos de partes ClaimAR dañadas
            severidad_por_parte: Dict {part_code: severity}
            vehicle_info: {'brand': 'toyota', 'model': 'corolla', 'year': 2022}
            region: Ciudad/región del taller
            technician_level: Nivel técnico del taller
            fault_category: Categoría de fallo (para lookup tiempos)
            fault_level: Severidad del fallo (leve/moderado/grave)
            car_age_bin: Bin de edad vehículo

        Returns:
            EstimationResult con desglose completo
        """

        brand = vehicle_info.get('brand', 'toyota').lower()
        model = vehicle_info.get('model', 'corolla').lower()
        year = int(vehicle_info.get('year', 2020))

        vehicle_factor = self._get_vehicle_factor(brand, model, year)
        region_factor = self._get_region_factor(region)
        technician_factor = self._get_technician_factor(technician_level)

        desglose_costos = []
        desglose_tiempos = []
        costo_total = 0.0
        tiempo_total = 0.0

        for part in partes_dañadas:
            severity = severidad_por_parte.get(part, 'moderado')
            severity_factor_cost = self._get_severity_factor(severity, 'cost')
            severity_factor_time = self._get_severity_factor(severity, 'time')

            # Operaciones para esta parte (según config)
            ops = ['repuesto', 'mano_obra']
            if part in self.PAINTED_PARTS:
                ops.append('pintura')
            if part in self.ALIGNMENT_PARTS:
                ops.append('alineacion')

            for op in ops:
                # --- COSTO ---
                base_cost = self._get_base_cost(part, op, brand, model, year)

                if op == 'alineacion':
                    final_cost = self.ALIGNMENT_FIXED_COST * region_factor
                else:
                    final_cost = (base_cost
                                 * severity_factor_cost
                                 * vehicle_factor
                                 * region_factor)

                if final_cost > 0:
                    desglose_costos.append(CostBreakdown(
                        part_code=part,
                        operation=op,
                        base_cost_usd=round(base_cost, 2),
                        severity_factor=severity_factor_cost,
                        vehicle_factor=vehicle_factor,
                        region_factor=region_factor,
                        final_cost_usd=round(final_cost, 2)
                    ))
                    costo_total += final_cost

                # --- TIEMPO ---
                base_hours = self._get_base_hours(part, op, fault_category, fault_level, car_age_bin)

                if op == 'alineacion':
                    final_hours = self.ALIGNMENT_FIXED_HOURS
                else:
                    final_hours = (base_hours
                                  * severity_factor_time
                                  * vehicle_factor
                                  * technician_factor)

                if final_hours > 0:
                    desglose_tiempos.append(TimeBreakdown(
                        part_code=part,
                        operation=op,
                        base_hours=round(base_hours, 2),
                        severity_factor=severity_factor_time,
                        vehicle_factor=vehicle_factor,
                        technician_factor=technician_factor,
                        final_hours=round(final_hours, 2)
                    ))
                    tiempo_total += final_hours

        # Confianza basada en disponibilidad de datos de referencia
        has_cost_ref = self.costs_df is not None
        has_time_ref = self.times_df is not None
        confianza = 0.5 + (0.25 if has_cost_ref else 0) + (0.25 if has_time_ref else 0)

        return EstimationResult(
            costo_total_usd=round(costo_total, 2),
            tiempo_total_horas=round(tiempo_total, 2),
            desglose_costos=desglose_costos,
            desglose_tiempos=desglose_tiempos,
            confianza=confianza,
            metadata={
                'vehicle': vehicle_info,
                'region': region,
                'technician_level': technician_level,
                'fault_category': fault_category,
                'fault_level': fault_level,
                'car_age_bin': car_age_bin,
                'partes_evaluadas': len(partes_dañadas),
                'has_cost_ref': has_cost_ref,
                'has_time_ref': has_time_ref,
                'config_version': 'params.yaml',  # trazabilidad
            }
        )


# ============================================================
# EJEMPLO DE USO / TEST
# ============================================================

if __name__ == "__main__":
    # Test rápido sin archivos de referencia
    engine = CostRulesEngine()

    result = engine.estimate(
        partes_dañadas=['paragolpes_delantero', 'faro_delantero_izq', 'capo'],
        severidad_por_parte={
            'paragolpes_delantero': 'moderado',
            'faro_delantero_izq': 'leve',
            'capo': 'grave'
        },
        vehicle_info={'brand': 'toyota', 'model': 'corolla', 'year': 2022},
        region='quito',
        technician_level='senior',
        fault_category='carroceria_pintura',
        fault_level='moderado',
        car_age_bin='4-7_seminuevo'
    )

    print("=" * 60)
    print(f"COSTO TOTAL: ${result.costo_total_usd:,.2f}")
    print(f"TIEMPO TOTAL: {result.tiempo_total_horas:.1f} horas")
    print(f"CONFIANZA: {result.confianza:.0%}")
    print("=" * 60)

    print("\n--- DESGLOSE COSTOS ---")
    for d in result.desglose_costos:
        print(f"  {d.part_code:25s} | {d.operation:12s} | base=${d.base_cost_usd:>7.0f} "
              f"× sev={d.severity_factor} × veh={d.vehicle_factor:.2f} × reg={d.region_factor:.2f} "
              f"= ${d.final_cost_usd:>8.2f}")

    print("\n--- DESGLOSE TIEMPOS ---")
    for d in result.desglose_tiempos:
        print(f"  {d.part_code:25s} | {d.operation:12s} | base={d.base_hours:>4.1f}h "
              f"× sev={d.severity_factor} × veh={d.vehicle_factor:.2f} × tec={d.technician_factor:.2f} "
              f"= {d.final_hours:>5.2f}h")

    print(f"\nMetadata: {json.dumps(result.metadata, indent=2)}")

    # Demo: recarga config en caliente
    print("\n🔄 Demo recarga config en caliente...")
    from claimar_ml.config import reload_config
    reload_config()
    engine.reload_config()
    print("✅ Config recargada sin reiniciar proceso")