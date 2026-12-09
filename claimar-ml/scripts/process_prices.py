#!/usr/bin/env python
"""
Procesar prices_dataset.csv -> repair_costs_reference.csv + part_mapping.json
Ejecuta la misma lógica que notebooks/01_explore_prices.ipynb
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
RAW_PATH = Path("/home/derky/Documentos/partes") / cfg.get('data.prices_dataset', 'prices_dataset.csv')
PROCESSED_DIR = Path(cfg.get('data.processed_dir', '../data/processed')).resolve()
PROCESSED_DIR.mkdir(parents=True, exist_ok=True)

print(f"Raw existe: {RAW_PATH.exists()}")
print(f"Raw path: {RAW_PATH}")
print(f"Processed dir: {PROCESSED_DIR.absolute()}")

# 1. Cargar y explorar
df = pd.read_csv(RAW_PATH, encoding='latin-1')
print(f"Shape: {df.shape}")
print(f"Columnas: {list(df.columns)}")

# 2. Limpiar nombres de columnas
df.columns = df.columns.str.strip().str.lower().str.replace(' ', '_').str.replace('(', '').str.replace(')', '')
print(f"Columnas limpias: {list(df.columns)}")

shop_cols = [c for c in df.columns if c.startswith('shop')]
print(f"Columnas tiendas: {shop_cols}")

# El CSV tiene: 'car' = modelo, 'model' = año, 'body_part' = parte
# Renombrar para claridad
df = df.rename(columns={'car': 'model_name', 'model': 'year'})
print(f"Modelos únicos: {df['model_name'].nunique()} → {sorted(df['model_name'].unique())}")
print(f"Años únicos: {df['year'].nunique()} → {sorted(df['year'].unique())}")
print(f"Partes únicas: {df['body_part'].nunique()} → {sorted(df['body_part'].unique())}")

# 3. Limpiar valores de precio
def clean_price(val):
    if pd.isna(val):
        return np.nan
    if isinstance(val, str):
        val = val.strip().replace(',', '').replace('null', '').replace(' ', '')
        if val == '' or val.lower() == 'nan':
            return np.nan
    try:
        return float(val)
    except:
        return np.nan

for col in shop_cols:
    df[col] = df[col].apply(clean_price)

print("Valores nulos por tienda:")
for col in shop_cols:
    print(f"  {col}: {df[col].isna().sum()} / {len(df)}")

all_prices = pd.concat([df[c] for c in shop_cols]).dropna()
print(f"Stats precios (todas tiendas combinadas):")
print(all_prices.describe())

# 4. Mapeo partes dataset -> 8 partes ClaimAR
PART_MAPPING = {
    'front_bumper': 'paragolpes_delantero',
    'rear_bumper': 'paragolpes_trasero',
    'car_hood': 'capo',
    'hood': 'capo',
    'driver_door(f/r)': 'puerta_delantera_izq',
    'driver_door': 'puerta_delantera_izq',
    'passenger_door_(f/l)': 'puerta_delantera_der',
    'passenger_door_(r/l)': 'puerta_delantera_der',
    'passenger_door_(r/r)': 'puerta_delantera_der',
    'passenger_door': 'puerta_delantera_der',
    'fender_(f/l)': 'paragolpes_delantero',
    'fender_(f/r)': 'paragolpes_delantero',
    'fender_(r/l)': 'paragolpes_trasero',
    'fender_(r/r)': 'paragolpes_trasero',
    'headlight_(l)': 'faro_delantero_izq',
    'headlight_(r)': 'faro_delantero_der',
    'rear_light_(l)': 'paragolpes_trasero',
    'rear_light_(r)': 'paragolpes_trasero',
    'car_boot': 'capo',
    'side_bumper(l)': 'paragolpes_delantero',
    'side_bumper(r)': 'paragolpes_trasero',
}

# Verificar cobertura
dataset_parts = sorted(df['body_part'].unique())
mapped = set()
unmapped = []
for p in dataset_parts:
    p_clean = p.strip().lower().replace(' ', '_').replace('(', '').replace(')', '').replace('/', '_')
    found = False
    for k, v in PART_MAPPING.items():
        if k.lower() in p_clean or p_clean in k.lower():
            mapped.add(p)
            found = True
            break
    if not found:
        unmapped.append(p)

print(f"Partes en dataset ({len(dataset_parts)}): {dataset_parts}")
print(f"Partes mapeadas ({len(mapped)}): {sorted(mapped)}")
print(f"Partes SIN mapear ({len(unmapped)}): {unmapped}")

CLAIMAR_PARTS = cfg.claimar_parts()
print(f"Partes ClaimAR objetivo ({len(CLAIMAR_PARTS)}): {CLAIMAR_PARTS}")

# 5. Aplicar mapeo y agregar precios
def map_part(body_part):
    p_clean = body_part.strip().lower().replace(' ', '_').replace('(', '').replace(')', '').replace('/', '_')
    for k, v in PART_MAPPING.items():
        if k.lower() in p_clean or p_clean in k.lower():
            return v
    return 'unmapped'

df['claimar_part'] = df['body_part'].apply(map_part)
print("Distribución partes ClaimAR:")
print(df['claimar_part'].value_counts())

df_mapped = df[df['claimar_part'] != 'unmapped'].copy()
print(f"Filas mapeadas: {len(df_mapped)} / {len(df)} ({len(df_mapped)/len(df)*100:.1f}%)")

# 6. Calcular precio promedio por parte ClaimAR × modelo × año
df_mapped['price_mean'] = df_mapped[shop_cols].mean(axis=1, skipna=True)
df_mapped['price_std'] = df_mapped[shop_cols].std(axis=1, skipna=True)
df_mapped['price_count'] = df_mapped[shop_cols].notna().sum(axis=1)

agg = df_mapped.groupby(['claimar_part', 'model_name', 'year']).agg(
    cost_usd=('price_mean', 'mean'),
    cost_std=('price_mean', 'std'),
    n_samples=('price_mean', 'count'),
    shops_used=('price_count', 'mean')
).reset_index()

print(f"Combinaciones únicas parte×modelo×año: {len(agg)}")
print(agg.head(20).to_string())

coverage = agg.groupby('claimar_part').agg(
    n_combos=('model_name', 'count'),
    models=('model_name', lambda x: list(x.unique())),
    years=('year', lambda x: sorted(x.unique()))
).reset_index()
print(f"Cobertura por parte ClaimAR:")
for _, row in coverage.iterrows():
    print(f"  {row['claimar_part']}: {row['n_combos']} combos, modelos={row['models']}, años={row['years']}")

# 7. Expandir a 4 operaciones (desde config)
OPERATION_RATIOS_COST = cfg.operation_ratios_cost()
PAINTED_PARTS = cfg.painted_parts()
ALIGNMENT_PARTS = cfg.alignment_parts()
ALIGNMENT_FIXED_COST = cfg.alignment_fixed_cost()

print(f"Operation ratios cost: {OPERATION_RATIOS_COST}")
print(f"Painted parts: {PAINTED_PARTS}")
print(f"Alignment parts: {ALIGNMENT_PARTS}")
print(f"Alignment fixed cost: ${ALIGNMENT_FIXED_COST}")

# 8. Generar filas finales
rows = []
for _, r in agg.iterrows():
    part = r['claimar_part']
    base_cost = r['cost_usd']

    for op_name, ratio in OPERATION_RATIOS_COST.items():
        if ratio == 0.0 and op_name == 'alineacion':
            cost = ALIGNMENT_FIXED_COST if part in ALIGNMENT_PARTS else 0.0
        elif op_name == 'pintura' and part not in PAINTED_PARTS:
            cost = 0.0
        elif op_name == 'alineacion' and part not in ALIGNMENT_PARTS:
            cost = 0.0
        else:
            cost = base_cost * ratio

        rows.append({
            'part_code': part,
            'operation': op_name,
            'brand': r['model_name'].capitalize(),
            'model': r['model_name'],
            'year': int(r['year']),
            'cost_usd': round(cost, 2),
            'base_cost_usd': round(base_cost, 2),
            'ratio_applied': ratio if ratio > 0 else 'fixed',
            'source': 'prices_dataset_avg3shops',
            'n_samples': int(r['n_samples']),
        })

df_final = pd.DataFrame(rows)
print(f"Filas finales: {len(df_final)}")
print(df_final.head(10).to_string())

print(f"Distribución operaciones:")
print(df_final['operation'].value_counts())

for op in cfg.operations():
    subset = df_final[(df_final['operation'] == op) & (df_final['cost_usd'] > 0)]
    print(f"  {op}: {len(subset)} filas con costo > 0, rango ${subset['cost_usd'].min():.0f}-${subset['cost_usd'].max():.0f}")

# 9. Guardar archivos de salida
output_csv = PROCESSED_DIR / "repair_costs_reference.csv"
df_final.to_csv(output_csv, index=False)
print(f"✅ Guardado: {output_csv} ({len(df_final)} filas)")

# JSON de mapeo partes
part_mapping_clean = {k: v for k, v in PART_MAPPING.items() if v != 'unmapped'}
output_json = PROCESSED_DIR / "part_mapping.json"
with open(output_json, 'w') as f:
    json.dump(part_mapping_clean, f, indent=2, ensure_ascii=False)
print(f"✅ Guardado: {output_json}")

print(f"\n--- RESUMEN ---")
print(f"Filas totales: {len(df_final)}")
print(f"Partes ClaimAR cubiertas: {df_final['part_code'].nunique()}/8")
print(f"Modelos: {df_final['model'].nunique()}")
print(f"Años: {df_final['year'].nunique()} ({df_final['year'].min()}-{df_final['year'].max()})")
print(f"Operaciones: {df_final['operation'].nunique()} ({list(df_final['operation'].unique())})")
print(f"Rango costos: ${df_final['cost_usd'].min():.2f} - ${df_final['cost_usd'].max():.2f}")

# 10. Validaciones
parts_present = set(df_final['part_code'].unique())
parts_expected = set(CLAIMAR_PARTS)
print(f"Partes esperadas: {parts_expected}")
print(f"Partes presentes: {parts_present}")
print(f"Faltantes: {parts_expected - parts_present}")
print(f"Extra: {parts_present - parts_expected}")

assert (df_final['cost_usd'] >= 0).all(), "¡Hay costos negativos!"
print("✅ No hay costos negativos")

expected_ops = set(cfg.operations())
actual_ops = set(df_final['operation'].unique())
assert actual_ops == expected_ops, f"Operaciones mismatch: {actual_ops} vs {expected_ops}"
print("✅ 4 operaciones correctas")

print("✅ PROCESAMIENTO PRECIOS COMPLETADO")