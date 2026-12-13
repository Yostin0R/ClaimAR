#!/usr/bin/env python
"""
ClaimAR ML - Evaluación Integrada Pipeline Completo
Usa residuals_test.parquet (features ya alineados) + Rules Engine recalculado
"""
import sys
sys.path.insert(0, 'src')

import pandas as pd
import numpy as np
import json
import joblib
from pathlib import Path
from datetime import datetime
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score

from claimar_ml.config import get_config
from claimar_ml.rules_engine import CostRulesEngine


def load_data():
    """Carga modelos XGBoost y test set ya generado"""
    cost_model = joblib.load('models/xgboost_cost_residual.pkl')
    time_model = joblib.load('models/xgboost_time_residual.pkl')

    # Test set con features ya codificados y targets reales
    test_df = pd.read_parquet('data/processed/residuals_test.parquet')

    with open('data/processed/residuals_features.json', 'r') as f:
        feature_info = json.load(f)

    feature_cols = feature_info['feature_columns']
    X_test = test_df[feature_cols]
    y_cost_test = test_df['residual_cost']  # target residual
    y_time_test = test_df['residual_time']  # target residual
    cost_real = test_df['cost_real']
    time_real = test_df['time_real']
    cost_pred_stage1 = test_df['cost_pred']  # Rules Engine Stage 1 prediction
    time_pred_stage1 = test_df['time_pred']  # Rules Engine Stage 1 prediction

    print(f"✅ Test samples: {len(test_df)}")
    print(f"✅ Features: {len(feature_cols)}")

    return cost_model, time_model, X_test, y_cost_test, y_time_test, \
           cost_real, time_real, cost_pred_stage1, time_pred_stage1


def main():
    cfg = get_config()

    print("=" * 60)
    print("📊 EVALUACIÓN INTEGRADA - Pipeline Completo ClaimAR")
    print("=" * 60)

    # 1. Cargar modelos y test set alineado
    print("\n1️⃣  Cargando modelos y test set...")
    cost_model, time_model, X_test, y_cost_test, y_time_test, \
    cost_real, time_real, cost_stage1, time_stage1 = load_data()

    # 2. Predicciones XGBoost (residuales)
    print("2️⃣  Prediciendo residuales con XGBoost...")
    cost_residual_pred = cost_model.predict(X_test)
    time_residual_pred = time_model.predict(X_test)

    # 3. Predicción integrada = Stage 1 + Residual
    cost_integrated = cost_stage1 + cost_residual_pred
    time_integrated = time_stage1 + time_residual_pred

    # 4. Métricas
    def eval_metrics(y_true, y_pred, name):
        mae = mean_absolute_error(y_true, y_pred)
        rmse = np.sqrt(mean_squared_error(y_true, y_pred))
        r2 = r2_score(y_true, y_pred)
        mape = np.mean(np.abs((y_true - y_pred) / np.maximum(np.abs(y_true), 1))) * 100
        within_10 = np.mean(np.abs(y_true - y_pred) / np.maximum(np.abs(y_true), 1) <= 0.10) * 100
        within_20 = np.mean(np.abs(y_true - y_pred) / np.maximum(np.abs(y_true), 1) <= 0.20) * 100
        return {
            'mae': float(mae), 'rmse': float(rmse), 'r2': float(r2),
            'mape_pct': float(mape), 'within_10_pct': float(within_10),
            'within_20_pct': float(within_20)
        }

    # Stage 1 only
    m_cost_s1 = eval_metrics(cost_real, cost_stage1, 'COSTO Stage 1')
    m_time_s1 = eval_metrics(time_real, time_stage1, 'TIEMPO Stage 1')

    # Integrated (Stage 1 + Stage 2)
    m_cost_int = eval_metrics(cost_real, cost_integrated, 'COSTO Integrado')
    m_time_int = eval_metrics(time_real, time_integrated, 'TIEMPO Integrado')

    # 5. Resultados
    print("\n" + "=" * 60)
    print("📈 RESULTADOS vs TARGETS")
    print("=" * 60)

    print(f"\n{'Métrica':<25} {'Stage 1':>12} {'Integrado':>12} {'Target':>10} {'Status':>8}")
    print("-" * 67)

    def status(met_int, target, higher_better=False):
        if higher_better:
            return "✅" if met_int >= target else "⚠️"
        return "✅" if met_int <= target else "⚠️"

    # MAE%
    s = status(m_cost_int['mape_pct'], 15)
    print(f"{'MAE% Cost':<25} {m_cost_s1['mape_pct']:>11.2f}% {m_cost_int['mape_pct']:>11.2f}% {'15%':>10} {s:>8}")

    s = status(m_time_int['mape_pct'], 15)
    print(f"{'MAE% Time':<25} {m_time_s1['mape_pct']:>11.2f}% {m_time_int['mape_pct']:>11.2f}% {'15%':>10} {s:>8}")

    # R²
    s = status(m_cost_int['r2'], 0.80, higher_better=True)
    print(f"{'R² Cost':<25} {m_cost_s1['r2']:>11.4f} {m_cost_int['r2']:>11.4f} {'0.80':>10} {s:>8}")

    s = status(m_time_int['r2'], 0.80, higher_better=True)
    print(f"{'R² Time':<25} {m_time_s1['r2']:>11.4f} {m_time_int['r2']:>11.4f} {'0.80':>10} {s:>8}")

    # Within 10%
    print(f"\n{'Within 10% accuracy:':<25}")
    print(f"   Cost Stage 1:  {m_cost_s1['within_10_pct']:.1f}% → Integrado: {m_cost_int['within_10_pct']:.1f}%")
    print(f"   Time Stage 1:  {m_time_s1['within_10_pct']:.1f}% → Integrado: {m_time_int['within_10_pct']:.1f}%")

    # 6. Guardar reporte
    reports_dir = Path('reports')
    reports_dir.mkdir(exist_ok=True)

    report = {
        'timestamp': datetime.now().isoformat(),
        'test_samples': len(cost_real),
        'stage1_cost_metrics': m_cost_s1,
        'stage1_time_metrics': m_time_s1,
        'integrated_cost_metrics': m_cost_int,
        'integrated_time_metrics': m_time_int,
        'targets': {'cost_mape_pct': 15, 'time_mape_pct': 15, 'r2_min': 0.80},
        'meets_targets': {
            'cost_mape': m_cost_int['mape_pct'] <= 15,
            'time_mape': m_time_int['mape_pct'] <= 15,
            'cost_r2': m_cost_int['r2'] >= 0.80,
            'time_r2': m_time_int['r2'] >= 0.80,
        }
    }

    with open(reports_dir / 'integrated_evaluation.json', 'w') as f:
        json.dump(report, f, indent=2, default=str)

    print(f"\n✅ Reporte: {reports_dir}/integrated_evaluation.json")

    # 7. Resumen CLAIMAR_PROJECT_SPEC.md §5.2
    print("\n" + "=" * 60)
    print("🎯 TARGETS REGRESIÓN (Costo/Tiempo)")
    print("=" * 60)
    print(f"   MAE% Costo < 15%:  {'✅' if m_cost_int['mape_pct'] <= 15 else '⚠️'} ({m_cost_int['mape_pct']:.1f}%)")
    print(f"   MAE% Tiempo < 15%: {'✅' if m_time_int['mape_pct'] <= 15 else '⚠️'} ({m_time_int['mape_pct']:.1f}%)")
    print(f"   R² Costo > 0.80:   {'✅' if m_cost_int['r2'] >= 0.80 else '⚠️'} ({m_cost_int['r2']:.4f})")
    print(f"   R² Tiempo > 0.80:  {'✅' if m_time_int['r2'] >= 0.80 else '⚠️'} ({m_time_int['r2']:.4f})")

    # Métricas de clasificación (pendientes modelos YOLO/EfficientNet)
    print("\n📋 Métricas clasificación (pendientes modelos):")
    print("   parts_accuracy > 0.90:  ⏳ (requiere YOLO evaluación)")
    print("   severity_f1 > 0.85:     ⏳ (requiere EfficientNet evaluación)")
    print("   anomaly_precision > 0.80: ⏳ (requiere detector anomalías)")
    print("   anomaly_recall > 0.70:   ⏳ (requiere detector anomalías)")

    return 0


if __name__ == "__main__":
    sys.exit(main())