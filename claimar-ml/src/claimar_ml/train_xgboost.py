#!/usr/bin/env python
"""
ClaimAR ML - Entrena Stage 2 XGBoost (Residual Costos/Tiempos)
Entrena dos modelos: residual_cost y residual_time
Configurable 100% via params.yaml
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

import xgboost as xgb

from claimar_ml.config import get_config


def load_data():
    """Carga datasets de residuales"""
    processed_dir = Path('data/processed')

    train_df = pd.read_parquet(processed_dir / 'residuals_train.parquet')
    test_df = pd.read_parquet(processed_dir / 'residuals_test.parquet')

    with open(processed_dir / 'residuals_features.json', 'r') as f:
        feature_info = json.load(f)

    feature_cols = feature_info['feature_columns']
    target_cost = feature_info['target_cost']
    target_time = feature_info['target_time']

    X_train = train_df[feature_cols]
    y_cost_train = train_df[target_cost]
    y_time_train = train_df[target_time]

    X_test = test_df[feature_cols]
    y_cost_test = test_df[target_cost]
    y_time_test = test_df[target_time]

    print(f"✅ Train: {len(X_train)} | Test: {len(X_test)}")
    print(f"✅ Features: {len(feature_cols)}")

    return X_train, y_cost_train, y_time_train, X_test, y_cost_test, y_time_test, feature_cols


def get_xgb_params(cfg):
    """Obtiene hiperparámetros XGBoost desde params.yaml"""
    xgb_cfg = cfg.training.get('xgboost', {})

    return {
        'n_estimators': xgb_cfg.get('n_estimators', 500),
        'max_depth': xgb_cfg.get('max_depth', 6),
        'learning_rate': xgb_cfg.get('learning_rate', 0.05),
        'subsample': xgb_cfg.get('subsample', 0.8),
        'colsample_bytree': xgb_cfg.get('colsample_bytree', 0.8),
        'random_state': xgb_cfg.get('random_state', 42),
        'early_stopping_rounds': xgb_cfg.get('early_stopping_rounds', 50),
        'objective': 'reg:squarederror',
        'eval_metric': 'mae',
        'verbosity': 1,
        'n_jobs': -1,
        'tree_method': 'hist',
    }


def train_model(X_train, y_train, X_val, y_val, params, target_name):
    """Entrena un modelo XGBoost con early stopping"""
    print(f"\n🚀 Entrenando XGBoost: {target_name}")
    print(f"   Params: n_estimators={params['n_estimators']}, max_depth={params['max_depth']}, lr={params['learning_rate']}")

    model = xgb.XGBRegressor(**params)

    model.fit(
        X_train, y_train,
        eval_set=[(X_val, y_val)],
        verbose=50
    )

    return model


def evaluate_model(model, X_test, y_test, target_name):
    """Evalúa modelo en test set"""
    y_pred = model.predict(X_test)

    mae = mean_absolute_error(y_test, y_pred)
    rmse = np.sqrt(mean_squared_error(y_test, y_pred))
    r2 = r2_score(y_test, y_pred)

    # MAE relativo (%)
    mae_rel = mae / np.abs(y_test).mean() * 100 if np.abs(y_test).mean() > 0 else np.inf

    print(f"\n📊 {target_name} - Test Metrics:")
    print(f"   MAE:  {mae:.4f}")
    print(f"   RMSE: {rmse:.4f}")
    print(f"   R²:   {r2:.4f}")
    print(f"   MAE Relativo: {mae_rel:.2f}%")

    return {
        'mae': float(mae),
        'rmse': float(rmse),
        'r2': float(r2),
        'mae_relative_pct': float(mae_rel),
    }


def save_model(model, feature_cols, metrics, target_name, cfg):
    """Guarda modelo y metadatos"""
    models_dir = Path('models')
    models_dir.mkdir(exist_ok=True)

    reports_dir = Path('reports')
    reports_dir.mkdir(exist_ok=True)

    # Modelo
    model_path = models_dir / f'xgboost_{target_name}_residual.pkl'
    joblib.dump(model, model_path)
    print(f"✅ Modelo guardado: {model_path}")

    # Feature importance
    importance = pd.DataFrame({
        'feature': feature_cols,
        'importance': model.feature_importances_
    }).sort_values('importance', ascending=False)

    importance_path = reports_dir / f'xgboost_{target_name}_feature_importance.csv'
    importance.to_csv(importance_path, index=False)
    print(f"✅ Feature importance: {importance_path}")

    # Métricas
    metrics_path = reports_dir / f'xgboost_{target_name}_training_metrics.json'
    metrics_data = {
        'timestamp': datetime.now().isoformat(),
        'target': target_name,
        'metrics': metrics,
        'n_features': len(feature_cols),
        'top_10_features': importance.head(10).to_dict('records'),
        'params': model.get_params(),
    }
    with open(metrics_path, 'w') as f:
        json.dump(metrics_data, f, indent=2, default=str)
    print(f"✅ Métricas: {metrics_path}")

    return importance


def main():
    cfg = get_config()

    print("=" * 60)
    print("🚀 ENTRENAMIENTO STAGE 2 XGBOOST - Residual Costos/Tiempos")
    print("=" * 60)

    # 1. Cargar datos
    X_train, y_cost_train, y_time_train, X_test, y_cost_test, y_time_test, feature_cols = load_data()

    # 2. Hiperparámetros
    params = get_xgb_params(cfg)

    # 3. Entrenar modelo COSTO
    cost_model = train_model(X_train, y_cost_train, X_test, y_cost_test, params, 'residual_cost')
    cost_metrics = evaluate_model(cost_model, X_test, y_cost_test, 'RESIDUAL COSTO')
    cost_importance = save_model(cost_model, feature_cols, cost_metrics, 'cost', cfg)

    # 4. Entrenar modelo TIEMPO
    time_model = train_model(X_train, y_time_train, X_test, y_time_test, params, 'residual_time')
    time_metrics = evaluate_model(time_model, X_test, y_time_test, 'RESIDUAL TIEMPO')
    time_importance = save_model(time_model, feature_cols, time_metrics, 'time', cfg)

    # 5. Resumen final
    print("\n" + "=" * 60)
    print("✅ ENTRENAMIENTO XGBOOST COMPLETADO")
    print("=" * 60)
    print(f"💰 RESIDUAL COSTO:  MAE={cost_metrics['mae']:.2f} | RMSE={cost_metrics['rmse']:.2f} | R²={cost_metrics['r2']:.4f} | MAE%={cost_metrics['mae_relative_pct']:.2f}%")
    print(f"⏱️  RESIDUAL TIEMPO: MAE={time_metrics['mae']:.2f} | RMSE={time_metrics['rmse']:.2f} | R²={time_metrics['r2']:.4f} | MAE%={time_metrics['mae_relative_pct']:.2f}%")
    print(f"\n📁 Modelos en: models/")
    print(f"📊 Reportes en: reports/")

    # 6. Guardar resumen integrado
    summary = {
        'timestamp': datetime.now().isoformat(),
        'cost_model': 'models/xgboost_cost_residual.pkl',
        'time_model': 'models/xgboost_time_residual.pkl',
        'cost_metrics': cost_metrics,
        'time_metrics': time_metrics,
        'feature_count': len(feature_cols),
        'train_samples': len(X_train),
        'test_samples': len(X_test),
    }

    with open('reports/xgboost_training_metrics.json', 'w') as f:
        json.dump(summary, f, indent=2, default=str)

    print(f"\n📋 Resumen: reports/xgboost_training_metrics.json")

    return 0


if __name__ == "__main__":
    sys.exit(main())