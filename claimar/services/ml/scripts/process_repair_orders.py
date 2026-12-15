#!/usr/bin/env python
"""
Procesar repair_orders.csv -> repair_times_reference.csv + fault_mapping.json
Ejecuta la misma lógica que notebooks/02_explore_repair_orders.ipynb
"""
import sys
sys.path.insert(0, 'src')

import pandas as pd
import numpy as np
import json
from pathlib import Path

from claimar_ml.config import get_config

# Cargar configuración centralizada
cfg = get_config()

# Rutas absolutas
RAW_PATH = Path("/home/derky/Documentos/partes") / cfg.get('data.repair_orders', 'repair_orders.csv')
PROCESSED_DIR = Path(cfg.get('data.processed_dir', '../data/processed')).resolve()
PROCESSED_DIR.mkdir(parents=True, exist_ok=True)

print(f"Raw existe: {RAW_PATH.exists()}")
print(f"Raw path: {RAW_PATH}")
print(f"Tamaño: {RAW_PATH.stat().st_size / 1024 / 1024:.1f} MB")
print(f"Processed dir: {PROCESSED_DIR.absolute()}")

print(f"Config cargada:")
print(f"  Age bins: {cfg.age_bins()}")
print(f"  Fault mapping keys: {list(cfg.fault_mapping().keys())}")
print(f"  Min samples per group: {cfg.min_samples_per_group()}")

# 1. Cargar completo
df = pd.read_csv(RAW_PATH, encoding='utf-8')
print(f"Shape completo: {df.shape}")
print(f"Memoria: {df.memory_usage(deep=True).sum() / 1024 / 1024:.1f} MB")

# 2. Explorar variables clave
print("=== FAULT_TYPE ===")
print(df['fault_type'].value_counts())

print("\n=== FAULT_LEVEL ===")
print(df['fault_level'].value_counts())

print("\n=== CAR_BRAND ===")
print(df['car_brand'].value_counts())

print("\n=== CAR_MODEL (top 20) ===")
print(df['car_model'].value_counts().head(20))

print("\n=== TECHNICIAN_LEVEL ===")
print(df['technician_level'].value_counts())

print("\n=== CAR_AGE_YEAR stats ===")
print(df['car_age_year'].describe())

print("\n=== PROCESS_HOURS stats ===")
print(df['process_hours'].describe())

print("\n=== LABOR_FEE stats ===")
print(df['labor_fee'].describe())

print("\n=== PARTS_FEE stats ===")
print(df['parts_fee'].describe())

print("\n=== TOTAL_FEE stats ===")
print(df['total_fee'].describe())

# 3. Mapeo fault_type (desde config params.yaml)
FAULT_MAPPING = cfg.fault_mapping()

print(f"Fault types en datos: {df['fault_type'].unique()}")
print(f"Mapeados en config: {list(FAULT_MAPPING.keys())}")

unmapped = set(df['fault_type'].unique()) - set(FAULT_MAPPING.keys())
if unmapped:
    print(f"SIN MAPEAR: {unmapped}")
else:
    print("✅ Todos mapeados")

# Mostrar detalle de cada mapeo
for k, v in FAULT_MAPPING.items():
    print(f"  {k} → category={v['category']}, severity={v['severity']}, paint={v['paint']}, alignment={v['alignment']}")

# 4. Aplicar mapeo
def get_fault_info(fault):
    return FAULT_MAPPING.get(fault, {
        'category': 'otro',
        'severity': 'leve',
        'paint': False,
        'alignment': False,
        'affected_parts': []
    })

df['fault_category'] = df['fault_type'].apply(lambda x: get_fault_info(x)['category'])
df['fault_severidad_base'] = df['fault_type'].apply(lambda x: get_fault_info(x)['severity'])
df['fault_requiere_pintura'] = df['fault_type'].apply(lambda x: get_fault_info(x)['paint'])
df['fault_requiere_alineacion'] = df['fault_type'].apply(lambda x: get_fault_info(x)['alignment'])
df['fault_partes_afectadas'] = df['fault_type'].apply(lambda x: str(get_fault_info(x)['affected_parts']))

print("Distribución fault_category:")
print(df['fault_category'].value_counts())

print("Distribución fault_severidad_base:")
print(df['fault_severidad_base'].value_counts())

# 5. Crear bins de edad del vehículo (desde config)
AGE_BINS = cfg.age_bins()

def age_bin(age):
    for min_age, max_age, label in AGE_BINS:
        if min_age <= age <= max_age:
            return label
    return '13+_antiguo'

df['car_age_bin'] = df['car_age_year'].apply(age_bin)

print("Distribución car_age_bin:")
print(df['car_age_bin'].value_counts().sort_index())

# 6. Agregar tiempos y costos por fault_type × fault_level × car_age_bin
MIN_SAMPLES = cfg.min_samples_per_group()

agg = df.groupby([
    'fault_type',
    'fault_category',
    'fault_level',
    'car_age_bin',
    'fault_severidad_base',
    'fault_requiere_pintura',
    'fault_requiere_alineacion',
    'fault_partes_afectadas'
]).agg(
    n_casos=('process_hours', 'count'),
    avg_process_hours=('process_hours', 'mean'),
    std_process_hours=('process_hours', 'std'),
    median_process_hours=('process_hours', 'median'),
    min_process_hours=('process_hours', 'min'),
    max_process_hours=('process_hours', 'max'),
    avg_labor_fee=('labor_fee', 'mean'),
    avg_parts_fee=('parts_fee', 'mean'),
    avg_total_fee=('total_fee', 'mean'),
    avg_parts_wait_hours=('parts_wait_hours', 'mean'),
    pct_timeout=('is_timeout', 'mean'),
    pct_rework=('is_rework', 'mean'),
    avg_satisfaction=('satisfaction', 'mean'),
    avg_technician_level=('technician_level', lambda x: x.mode().iloc[0] if not x.mode().empty else 'medio')
).reset_index()

print(f"Combinaciones únicas: {len(agg)}")
print(agg.head(15).to_string())

agg_filtered = agg[agg['n_casos'] >= MIN_SAMPLES].copy()
print(f"Con n_casos >= {MIN_SAMPLES}: {len(agg_filtered)} / {len(agg)}")

# 7. Calcular ratios labor_fee / parts_fee y process_hours por $1000 parts
agg_filtered['labor_to_parts_ratio'] = agg_filtered['avg_labor_fee'] / agg_filtered['avg_parts_fee'].replace(0, np.nan)
agg_filtered['hours_per_1k_parts'] = (agg_filtered['avg_process_hours'] / (agg_filtered['avg_parts_fee'] / 1000)).replace([np.inf, -np.inf], np.nan)

print("Labor/Parts ratio stats:")
print(agg_filtered['labor_to_parts_ratio'].describe())

print("Hours per $1k parts stats:")
print(agg_filtered['hours_per_1k_parts'].describe())

for cat in agg_filtered['fault_category'].unique():
    subset = agg_filtered[agg_filtered['fault_category'] == cat]
    print(f"\n{cat} (n={len(subset)}):")
    print(f"  Labor/Parts: {subset['labor_to_parts_ratio'].median():.2f} (mediana)")
    print(f"  Horas/$1k parts: {subset['hours_per_1k_parts'].median():.2f} (mediana)")
    print(f"  Process hours: {subset['avg_process_hours'].median():.1f} (mediana)")

# 8. Preparar tabla de referencia final
ref_cols = [
    'fault_type',
    'fault_category',
    'fault_level',
    'car_age_bin',
    'fault_severidad_base',
    'fault_requiere_pintura',
    'fault_requiere_alineacion',
    'fault_partes_afectadas',
    'n_casos',
    'avg_process_hours',
    'std_process_hours',
    'median_process_hours',
    'avg_labor_fee',
    'avg_parts_fee',
    'avg_total_fee',
    'labor_to_parts_ratio',
    'hours_per_1k_parts',
    'avg_parts_wait_hours',
    'pct_timeout',
    'pct_rework',
    'avg_satisfaction',
    'avg_technician_level'
]

df_ref = agg_filtered[ref_cols].copy()
df_ref = df_ref.round(2)

df_ref = df_ref.rename(columns={
    'avg_process_hours': 'avg_hours',
    'std_process_hours': 'std_hours',
    'median_process_hours': 'median_hours',
    'avg_labor_fee': 'avg_labor_usd',
    'avg_parts_fee': 'avg_parts_usd',
    'avg_total_fee': 'avg_total_usd',
    'labor_to_parts_ratio': 'labor_parts_ratio',
    'hours_per_1k_parts': 'hours_per_1k_parts_usd',
    'avg_parts_wait_hours': 'avg_parts_wait_hours',
    'pct_timeout': 'timeout_rate',
    'pct_rework': 'rework_rate',
    'avg_satisfaction': 'avg_satisfaction_1_5',
    'avg_technician_level': 'typical_technician_level'
})

print(f"Tabla referencia: {len(df_ref)} filas × {len(df_ref.columns)} columnas")
print(df_ref.head(10).to_string())

# 9. Guardar archivos
output_csv = PROCESSED_DIR / "repair_times_reference.csv"
df_ref.to_csv(output_csv, index=False)
print(f"✅ Guardado: {output_csv} ({len(df_ref)} filas)")

# JSON fault_mapping (desde config para trazabilidad)
output_json = PROCESSED_DIR / "fault_mapping.json"
with open(output_json, 'w') as f:
    json.dump(FAULT_MAPPING, f, indent=2, ensure_ascii=False)
print(f"✅ Guardado: {output_json}")

print(f"\n--- RESUMEN ---")
print(f"Filas: {len(df_ref)}")
print(f"Fault categories: {df_ref['fault_category'].nunique()}")
print(f"Fault levels: {df_ref['fault_level'].nunique()}")
print(f"Age bins: {df_ref['car_age_bin'].nunique()}")
print(f"Rango horas: {df_ref['avg_hours'].min():.1f} - {df_ref['avg_hours'].max():.1f}")
print(f"Rango labor/parts ratio: {df_ref['labor_parts_ratio'].min():.2f} - {df_ref['labor_parts_ratio'].max():.2f}")
print(f"Rango horas/$1k parts: {df_ref['hours_per_1k_parts_usd'].min():.1f} - {df_ref['hours_per_1k_parts_usd'].max():.1f}")

# 10. Validaciones
key_cols = ['fault_type', 'fault_category', 'fault_level', 'car_age_bin', 'avg_hours']
for col in key_cols:
    na_count = df_ref[col].isna().sum()
    print(f"{col}: {na_count} NaN")

assert (df_ref['avg_hours'] > 0).all(), "Horas deben ser > 0"
assert (df_ref['avg_hours'] < 100).all(), "Horas > 100 parece outlier"
assert (df_ref['labor_parts_ratio'] >= 0).all(), "Ratio negativo"
assert (df_ref['n_casos'] >= MIN_SAMPLES).all(), f"Debe tener n>={MIN_SAMPLES}"

print("✅ Validaciones pasadas")

for cat in sorted(df_ref['fault_category'].unique()):
    sub = df_ref[df_ref['fault_category'] == cat]
    print(f"\n{cat}: {len(sub)} combos")
    for _, r in sub.iterrows():
        print(f"  {r['fault_type']} | {r['fault_level']} | {r['car_age_bin']} → {r['avg_hours']:.1f}h | ${r['avg_labor_usd']:.0f}/${r['avg_parts_usd']:.0f} | ratio={r['labor_parts_ratio']:.2f}")

print("✅ PROCESAMIENTO REPAIR ORDERS COMPLETADO")