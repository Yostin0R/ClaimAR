"""
ClaimAR ML - Data Preparation Utilities
Funciones reutilizables para limpieza, transformación y validación de datos.
Todo configurable via params.yaml / Config singleton.
"""

from pathlib import Path
from typing import Dict, List, Optional, Any, Union
import pandas as pd
import numpy as np
import json

from .config import get_config, Config


cfg = get_config()


# ============================================================
# LIMPIEZA GENERAL
# ============================================================

def clean_price(val: Any) -> float:
    """Limpia valores de precio: quita comas, 'null', espacios, convierte a float."""
    if pd.isna(val):
        return np.nan
    if isinstance(val, str):
        val = val.strip().replace(',', '').replace('null', '').replace(' ', '')
        if val == '' or val.lower() == 'nan':
            return np.nan
    try:
        return float(val)
    except (ValueError, TypeError):
        return np.nan


def clean_column_names(df: pd.DataFrame) -> pd.DataFrame:
    """Normaliza nombres de columnas: lowercase, snake_case, sin paréntesis/espacios."""
    df = df.copy()
    df.columns = (df.columns
                  .str.strip()
                  .str.lower()
                  .str.replace(' ', '_')
                  .str.replace('(', '', regex=False)
                  .str.replace(')', '', regex=False)
                  .str.replace('/', '_', regex=False)
                  .str.replace('-', '_', regex=False))
    return df


def standardize_string(val: Any) -> str:
    """Estandariza string para matching: lowercase, sin espacios/paréntesis/slashes."""
    if pd.isna(val):
        return ''
    return (str(val)
            .strip()
            .lower()
            .replace(' ', '_')
            .replace('(', '')
            .replace(')', '')
            .replace('/', '_')
            .replace('-', '_'))


# ============================================================
# MAPEOS Y TRANSFORMACIONES
# ============================================================

def apply_mapping(series: pd.Series, mapping: Dict[str, str], default: str = 'unmapped') -> pd.Series:
    """
    Aplica mapeo diccionario a una serie usando matching flexible.
    Busca coincidencia exacta o parcial (substring) en keys.
    """
    def map_val(val):
        clean_val = standardize_string(val)
        for k, v in mapping.items():
            if k.lower() in clean_val or clean_val in k.lower():
                return v
        return default
    return series.apply(map_val)


def create_age_bins(series: pd.Series, bins_config: List[List]) -> pd.Series:
    """
    Crea bins de edad desde config: [[min, max, label], ...]
    """
    def bin_age(age):
        if pd.isna(age):
            return 'unknown'
        for min_age, max_age, label in bins_config:
            if min_age <= age <= max_age:
                return label
        return bins_config[-1][2]  # último bin por defecto
    return series.apply(bin_age)


# ============================================================
# AGREGACIONES ESTÁNDAR
# ============================================================

def aggregate_by_groups(
    df: pd.DataFrame,
    group_cols: List[str],
    value_cols: Dict[str, Union[str, List[str]]],
    min_samples: int = 5
) -> pd.DataFrame:
    """
    Agrega DataFrame por columnas de grupo con múltiples agregaciones.

    Args:
        df: DataFrame origen
        group_cols: Columnas para agrupar
        value_cols: Dict {columna: [funciones]} o {columna: 'funcion'}
        min_samples: Filtro mínimo de muestras por grupo

    Returns:
        DataFrame agregado con filtro min_samples
    """
    # Construir dict de agregación
    agg_dict = {}
    for col, funcs in value_cols.items():
        if isinstance(funcs, str):
            funcs = [funcs]
        agg_dict[col] = funcs

    agg = df.groupby(group_cols).agg(agg_dict)
    agg.columns = ['_'.join(col).strip('_') for col in agg.columns.values]
    agg = agg.reset_index()

    # Filtrar por mínimo de muestras
    if 'count' in agg.columns or any('count' in c for c in agg.columns):
        # Buscar columna de conteo
        count_col = [c for c in agg.columns if 'count' in c.lower()][0]
        agg = agg[agg[count_col] >= min_samples].copy()

    return agg


def compute_ratios(df: pd.DataFrame, numerator: str, denominator: str, new_col: str) -> pd.DataFrame:
    """Calcula ratio numerator/denominator manejando división por cero."""
    df = df.copy()
    df[new_col] = df[numerator] / df[denominator].replace(0, np.nan)
    return df


# ============================================================
# VALIDACIONES
# ============================================================

def validate_no_negative(df: pd.DataFrame, cols: List[str]) -> bool:
    """Verifica que no hay valores negativos en columnas especificadas."""
    for col in cols:
        if (df[col] < 0).any():
            neg_count = (df[col] < 0).sum()
            raise ValueError(f"Columna '{col}' tiene {neg_count} valores negativos")
    return True


def validate_range(df: pd.DataFrame, col: str, min_val: float = None, max_val: float = None) -> bool:
    """Verifica que valores están en rango esperado."""
    if min_val is not None and (df[col] < min_val).any():
        raise ValueError(f"Columna '{col}' tiene valores < {min_val}")
    if max_val is not None and (df[col] > max_val).any():
        raise ValueError(f"Columna '{col}' tiene valores > {max_val}")
    return True


def validate_min_samples(df: pd.DataFrame, group_cols: List[str], min_samples: int) -> pd.DataFrame:
    """Filtra grupos con menos de min_samples."""
    counts = df.groupby(group_cols).size().reset_index(name='n_samples')
    valid_groups = counts[counts['n_samples'] >= min_samples][group_cols]
    return df.merge(valid_groups, on=group_cols, how='inner')


def check_required_columns(df: pd.DataFrame, required: List[str]) -> bool:
    """Verifica que todas las columnas requeridas existen."""
    missing = set(required) - set(df.columns)
    if missing:
        raise ValueError(f"Columnas faltantes: {missing}")
    return True


# ============================================================
# EXPORT/IMPORT CON METADATA
# ============================================================

def save_with_metadata(
    df: pd.DataFrame,
    path: Union[str, Path],
    metadata: Dict[str, Any],
    format: str = 'csv'
) -> None:
    """
    Guarda DataFrame con metadata adjunta.
    CSV: metadata en archivo .json separado
    Parquet: metadata en metadatos del archivo
    """
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)

    if format == 'csv':
        df.to_csv(path, index=False)
        meta_path = path.with_suffix('.json')
        with open(meta_path, 'w') as f:
            json.dump(metadata, f, indent=2, ensure_ascii=False, default=str)
    elif format == 'parquet':
        df.to_parquet(path, index=False)
        # Parquet no soporta metadata custom fácilmente, guardar JSON aparte
        meta_path = path.with_suffix('.json')
        with open(meta_path, 'w') as f:
            json.dump(metadata, f, indent=2, ensure_ascii=False, default=str)
    else:
        raise ValueError(f"Formato no soportado: {format}")

    print(f"✅ Guardado: {path} (+ metadata en {meta_path})")


def load_with_metadata(path: Union[str, Path], format: str = 'csv') -> tuple:
    """Carga DataFrame y su metadata."""
    path = Path(path)
    meta_path = path.with_suffix('.json')

    if format == 'csv':
        df = pd.read_csv(path)
    elif format == 'parquet':
        df = pd.read_parquet(path)
    else:
        raise ValueError(f"Formato no soportado: {format}")

    metadata = {}
    if meta_path.exists():
        with open(meta_path, 'r') as f:
            metadata = json.load(f)

    return df, metadata


# ============================================================
# FUNCIONES ESPECÍFICAS CLAIMAR
# ============================================================

def build_part_mapping_json(mapping: Dict[str, str], output_path: Path) -> None:
    """Guarda mapeo partes limpio (sin 'unmapped') como JSON."""
    clean_mapping = {k: v for k, v in mapping.items() if v != 'unmapped'}
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with open(output_path, 'w') as f:
        json.dump(clean_mapping, f, indent=2, ensure_ascii=False)
    print(f"✅ Part mapping guardado: {output_path}")


def build_fault_mapping_json(fault_mapping: Dict, output_path: Path) -> None:
    """Guarda mapeo fault types como JSON."""
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with open(output_path, 'w') as f:
        json.dump(fault_mapping, f, indent=2, ensure_ascii=False)
    print(f"✅ Fault mapping guardado: {output_path}")


def expand_operations(
    df: pd.DataFrame,
    part_col: str,
    base_cost_col: str,
    operation_ratios: Dict[str, float],
    painted_parts: set,
    alignment_parts: set,
    alignment_fixed_cost: float,
    operations: List[str]
) -> pd.DataFrame:
    """
    Expande filas base (parte × modelo × año) a parte × operación × modelo × año
    aplicando ratios de operación desde config.
    """
    rows = []

    for _, r in df.iterrows():
        part = r[part_col]
        base_cost = r[base_cost_col]

        for op in operations:
            ratio = operation_ratios.get(op, 1.0)

            if op == 'alineacion':
                cost = alignment_fixed_cost if part in alignment_parts else 0.0
            elif op == 'pintura' and part not in painted_parts:
                cost = 0.0
            elif op == 'alineacion' and part not in alignment_parts:
                cost = 0.0
            else:
                cost = base_cost * ratio

            rows.append({
                'part_code': part,
                'operation': op,
                'brand': r.get('brand', r.get('model', 'unknown')).capitalize(),
                'model': r.get('model', 'unknown'),
                'year': int(r.get('year', 2020)),
                'cost_usd': round(cost, 2),
                'base_cost_usd': round(base_cost, 2),
                'ratio_applied': ratio if ratio > 0 else 'fixed',
                'source': 'prices_dataset_avg3shops',
                'n_samples': int(r.get('n_samples', 1)),
            })

    return pd.DataFrame(rows)


# ============================================================
# TESTS RÁPIDOS
# ============================================================

if __name__ == "__main__":
    print("=== DATA PREP TESTS ===")

    # Test clean_price
    assert clean_price("1,234.56") == 1234.56
    assert clean_price("  100 ") == 100.0
    assert clean_price("null") is np.nan
    assert clean_price("") is np.nan
    assert np.isnan(clean_price(np.nan))
    print("✅ clean_price")

    # Test clean_column_names
    df_test = pd.DataFrame(columns=['Precio Total (USD)', 'Nombre Modelo', 'Año (2023)'])
    df_clean = clean_column_names(df_test)
    assert list(df_clean.columns) == ['precio_total_usd', 'nombre_modelo', 'ano_2023']
    print("✅ clean_column_names")

    # Test standardize_string
    assert standardize_string("Front Bumper (L)") == "front_bumper_l"
    assert standardize_string("  CAR HOOD  ") == "car_hood"
    print("✅ standardize_string")

    # Test apply_mapping
    mapping = {'front_bumper': 'paragolpes_delantero', 'car_hood': 'capo'}
    s = pd.Series(['Front Bumper', 'Car Hood', 'Unknown Part'])
    mapped = apply_mapping(s, mapping)
    assert list(mapped) == ['paragolpes_delantero', 'capo', 'unmapped']
    print("✅ apply_mapping")

    # Test create_age_bins
    bins = [[0, 3, '0-3'], [4, 7, '4-7'], [8, 12, '8-12'], [13, 99, '13+']]
    ages = pd.Series([1, 5, 10, 15, 2, np.nan])
    binned = create_age_bins(ages, bins)
    assert list(binned) == ['0-3', '4-7', '8-12', '13+', '0-3', 'unknown']
    print("✅ create_age_bins")

    print("\\n✅ ALL TESTS PASSED")