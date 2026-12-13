#!/usr/bin/env python
"""
ClaimAR ML - Genera Dataset de Residuales para Stage 2 XGBoost
(Costo real - Costo Rules Engine) → Entrena XGBoost residual
Configurable 100% via params.yaml
"""
import sys
sys.path.insert(0, 'src')

import pandas as pd
import numpy as np
import json
from pathlib import Path
from sklearn.model_selection import train_test_split

from claimar_ml.config import get_config
from claimar_ml.rules_engine import CostRulesEngine, SeverityLevel, PartCode


def load_reference_data(cfg):
    """Carga tablas de referencia generadas en Stages 1-2"""
    processed_dir = Path(cfg.get('data.processed_dir', 'data/processed'))

    costs_ref = pd.read_csv(processed_dir / 'repair_costs_reference.csv')
    times_ref = pd.read_csv(processed_dir / 'repair_times_reference.csv')
    repair_orders = pd.read_csv('data/raw/repair_orders.csv', encoding='utf-8')

    print(f"✅ repair_costs_reference.csv: {len(costs_ref)} filas")
    print(f"✅ repair_times_reference.csv: {len(times_ref)} filas")
    print(f"✅ repair_orders.csv: {len(repair_orders)} filas")

    return costs_ref, times_ref, repair_orders


def prepare_training_data(costs_ref, times_ref, repair_orders, cfg):
    """
    Prepara dataset: para cada orden real, calcula predicción Rules Engine
    y el residual (real - predicho) como target para XGBoost
    """
    engine = CostRulesEngine()

    # Mapeo fault_type → partes afectadas (desde fault_mapping en params.yaml)
    fault_mapping = cfg.fault_mapping()

    # Preparar repair_orders con features necesarias
    df = repair_orders.copy()

    # Aplicar mapeo fault_type
    def get_fault_info(fault):
        return fault_mapping.get(fault, {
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
    df['fault_partes_afectadas'] = df['fault_type'].apply(lambda x: get_fault_info(x)['affected_parts'])

    # Age bins
    AGE_BINS = cfg.age_bins()
    def age_bin(age):
        for min_age, max_age, label in AGE_BINS:
            if min_age <= age <= max_age:
                return label
        return '13+_antiguo'
    df['car_age_bin'] = df['car_age_year'].apply(age_bin)

    # Para cada orden, calcular predicción Rules Engine
    rows = []
    for _, row in df.iterrows():
        partes = row['fault_partes_afectadas']
        if not partes or partes == '[]':
            continue

        try:
            partes_list = eval(partes) if isinstance(partes, str) else partes
        except:
            continue

        if not partes_list:
            continue

        # Mapear severidad string → enum
        sev_map = {'leve': 'leve', 'moderado': 'moderado', 'grave': 'grave', 'perdida_total': 'perdida_total'}
        severity = sev_map.get(row['fault_severidad_base'], 'moderado')
        severidad_por_parte = {p: severity for p in partes_list}

        vehicle_info = {
            'brand': row['car_brand'].lower(),
            'model': row['car_model'].lower(),
            'year': int(row['car_age_year'])
        }

        # Predicción Rules Engine
        try:
            result = engine.estimate(
                partes_dañadas=partes_list,
                severidad_por_parte=severidad_por_parte,
                vehicle_info=vehicle_info,
                region=row.get('region', 'quito'),
                technician_level=row.get('technician_level', 'medio'),
                fault_category=row['fault_category'],
                fault_level=row['fault_level'].lower(),
                car_age_bin=row['car_age_bin']
            )

            costo_predicho = result.costo_total_usd
            tiempo_predicho = result.tiempo_total_horas

            # Targets reales
            costo_real = row['parts_fee'] + row['labor_fee']
            tiempo_real = row['process_hours']

            # Residuales
            residual_costo = costo_real - costo_predicho
            residual_tiempo = tiempo_real - tiempo_predicho

            # Features para XGBoost
            rows.append({
                # Identificadores
                'case_id': row.get('case_id', len(rows)),

                # Features vehículo
                'car_brand': row['car_brand'],
                'car_model': row['car_model'],
                'car_age_year': row['car_age_year'],
                'car_age_bin': row['car_age_bin'],

                # Features fallo
                'fault_type': row['fault_type'],
                'fault_category': row['fault_category'],
                'fault_level': row['fault_level'],
                'fault_severidad_base': row['fault_severidad_base'],
                'fault_requiere_pintura': int(row['fault_requiere_pintura']),
                'fault_requiere_alineacion': int(row['fault_requiere_alineacion']),
                'n_partes_afectadas': len(partes_list),

                # Features técnico/taller
                'technician_level': row['technician_level'],
                'region': row.get('region', 'quito'),

                # Features partes (one-hot o count)
                'partes_str': ','.join(sorted(partes_list)),

                # Predicciones Rules Engine (baseline)
                'cost_pred': costo_predicho,
                'time_pred': tiempo_predicho,

                # Targets reales
                'cost_real': costo_real,
                'time_real': tiempo_real,

                # Targets residuales (lo que aprende XGBoost)
                'residual_cost': residual_costo,
                'residual_time': residual_tiempo,

                # Ratios útiles
                'labor_parts_ratio_real': row['labor_fee'] / row['parts_fee'] if row['parts_fee'] > 0 else np.nan,
                'parts_wait_hours': row['parts_wait_hours'],
                'is_rework': int(row['is_rework']),
                'is_timeout': int(row['is_timeout']),
                'satisfaction': row['satisfaction'],
            })

        except Exception as e:
            print(f"⚠️  Error procesando orden: {e}")
            continue

    df_residuals = pd.DataFrame(rows)
    print(f"\n📊 Dataset residuales: {len(df_residuals)} muestras")
    print(f"   Cost residual: mean={df_residuals['residual_cost'].mean():.2f}, std={df_residuals['residual_cost'].std():.2f}")
    print(f"   Time residual: mean={df_residuals['residual_time'].mean():.2f}, std={df_residuals['residual_time'].std():.2f}")
    print(f"   Cost real range: ${df_residuals['cost_real'].min():.0f} - ${df_residuals['cost_real'].max():.0f}")
    print(f"   Time real range: {df_residuals['time_real'].min():.1f} - {df_residuals['time_real'].max():.1f}h")

    return df_residuals


def encode_features(df):
    """Codifica variables categóricas para XGBoost"""
    df_enc = df.copy()

    # One-hot para categóricas de baja cardinalidad
    cat_cols = ['car_brand', 'car_model', 'car_age_bin', 'fault_category',
                'fault_level', 'fault_severidad_base', 'technician_level', 'region']

    for col in cat_cols:
        if col in df_enc.columns:
            dummies = pd.get_dummies(df_enc[col], prefix=col, dtype=int)
            df_enc = pd.concat([df_enc.drop(columns=[col]), dummies], axis=1)

    # Partes afectadas - multi-hot encoding
    if 'partes_str' in df_enc.columns:
        all_parts = set()
        for p_str in df_enc['partes_str']:
            all_parts.update(p_str.split(','))

        for part in sorted(all_parts):
            if part:
                df_enc[f'part_{part}'] = df_enc['partes_str'].apply(lambda x: 1 if part in x else 0)
        df_enc = df_enc.drop(columns=['partes_str'])

    # Fault type one-hot
    if 'fault_type' in df_enc.columns:
        dummies = pd.get_dummies(df_enc['fault_type'], prefix='fault', dtype=int)
        df_enc = pd.concat([df_enc.drop(columns=['fault_type']), dummies], axis=1)

    return df_enc


def main():
    cfg = get_config()

    print("=" * 60)
    print("🔬 GENERANDO DATASET RESIDUALES - Stage 2 XGBoost")
    print("=" * 60)

    # 1. Cargar datos de referencia
    costs_ref, times_ref, repair_orders = load_reference_data(cfg)

    # 2. Preparar dataset con residuales
    df_residuals = prepare_training_data(costs_ref, times_ref, repair_orders, cfg)

    if len(df_residuals) == 0:
        print("❌ No se generaron muestras válidas")
        return 1

    # 3. Codificar features
    df_encoded = encode_features(df_residuals)
    print(f"\n📐 Features codificadas: {df_encoded.shape[1]} columnas")

    # 4. Separar targets y features
    target_cols = ['residual_cost', 'residual_time']
    exclude_cols = target_cols + ['cost_real', 'time_real', 'cost_pred', 'time_pred', 'case_id']

    feature_cols = [c for c in df_encoded.columns if c not in exclude_cols]

    X = df_encoded[feature_cols]
    y_cost = df_encoded['residual_cost']
    y_time = df_encoded['residual_time']

    print(f"   Features (X): {len(feature_cols)}")
    print(f"   Target cost: {y_cost.name}")
    print(f"   Target time: {y_time.name}")

    # 5. Train/test split
    test_size = cfg.training.get('validation', {}).get('test_size', 0.2)
    random_state = cfg.training.get('validation', {}).get('random_state', 42)

    X_train, X_test, y_cost_train, y_cost_test, y_time_train, y_time_test = train_test_split(
        X, y_cost, y_time, test_size=test_size, random_state=random_state
    )

    print(f"\n📂 Split: train={len(X_train)}, test={len(X_test)}")

    # 6. Guardar datasets (incluir cost_real, time_real, cost_pred, time_pred para evaluación)
    processed_dir = Path(cfg.get('data.processed_dir', 'data/processed'))
    processed_dir.mkdir(parents=True, exist_ok=True)

    # Columnas extra para evaluación
    extra_cols = ['cost_real', 'time_real', 'cost_pred', 'time_pred', 'case_id']

    # Train
    train_extra = df_encoded.loc[X_train.index, extra_cols]
    train_df = pd.concat([X_train, y_cost_train, y_time_train, train_extra], axis=1)
    train_path = processed_dir / 'residuals_train.parquet'
    train_df.to_parquet(train_path, index=False)
    print(f"✅ Train guardado: {train_path} ({len(train_df)} filas)")

    # Test
    test_extra = df_encoded.loc[X_test.index, extra_cols]
    test_df = pd.concat([X_test, y_cost_test, y_time_test, test_extra], axis=1)
    test_path = processed_dir / 'residuals_test.parquet'
    test_df.to_parquet(test_path, index=False)
    print(f"✅ Test guardado: {test_path} ({len(test_df)} filas)")

    # 7. Guardar lista de features para uso posterior
    feature_info = {
        'feature_columns': feature_cols,
        'target_cost': 'residual_cost',
        'target_time': 'residual_time',
        'n_features': len(feature_cols),
        'n_train': len(X_train),
        'n_test': len(X_test),
        'test_size': test_size,
        'random_state': random_state,
    }

    with open(processed_dir / 'residuals_features.json', 'w') as f:
        json.dump(feature_info, f, indent=2, default=str)
    print(f"✅ Feature info: {processed_dir}/residuals_features.json")

    # 8. Stats de validación
    print(f"\n📈 STATS TARGETS:")
    print(f"   Residual Cost - train: μ={y_cost_train.mean():.2f}, σ={y_cost_train.std():.2f}")
    print(f"   Residual Cost - test:  μ={y_cost_test.mean():.2f}, σ={y_cost_test.std():.2f}")
    print(f"   Residual Time - train: μ={y_time_train.mean():.2f}, σ={y_time_train.std():.2f}")
    print(f"   Residual Time - test:  μ={y_time_test.mean():.2f}, σ={y_time_test.std():.2f}")

    print("\n" + "=" * 60)
    print("✅ DATASET RESIDUALES GENERADO - Listo para train_xgboost.py")
    print("=" * 60)

    return 0


if __name__ == "__main__":
    sys.exit(main())