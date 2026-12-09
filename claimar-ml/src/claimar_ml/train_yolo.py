#!/usr/bin/env python
"""
ClaimAR ML - Entrenamiento YOLOv8n-seg (Detector Partes Vehículo)
Configurable 100% via params.yaml
"""
import sys
sys.path.insert(0, 'src')

import yaml
from pathlib import Path
from ultralytics import YOLO

from claimar_ml.config import get_config


def load_training_config():
    """Carga configuración de entrenamiento desde params.yaml"""
    cfg = get_config()
    yolo_cfg = cfg.training.get('yolo', {})
    return {
        'model': yolo_cfg.get('model', 'yolov8n-seg.pt'),
        'epochs': yolo_cfg.get('epochs', 50),
        'imgsz': yolo_cfg.get('imgsz', 640),
        'batch': yolo_cfg.get('batch', 16),
        'device': yolo_cfg.get('device', 'auto'),
        'lr0': yolo_cfg.get('lr0', 0.01),
        'lrf': yolo_cfg.get('lrf', 0.01),
        'momentum': yolo_cfg.get('momentum', 0.937),
        'weight_decay': yolo_cfg.get('weight_decay', 0.0005),
        'warmup_epochs': yolo_cfg.get('warmup_epochs', 3),
        'patience': yolo_cfg.get('patience', 50),
        'save_period': yolo_cfg.get('save_period', 10),
        'workers': yolo_cfg.get('workers', 8),
        'project': yolo_cfg.get('project', 'models'),
        'name': yolo_cfg.get('name', 'yolo_partes'),
        'exist_ok': True,
        'pretrained': yolo_cfg.get('pretrained', True),
        'optimizer': yolo_cfg.get('optimizer', 'auto'),
        'verbose': True,
        'seed': yolo_cfg.get('seed', 42),
        'deterministic': True,
        'single_cls': False,
        'rect': False,
        'cos_lr': yolo_cfg.get('cos_lr', False),
        'close_mosaic': yolo_cfg.get('close_mosaic', 10),
        'resume': False,
        'amp': True,
        'fraction': 1.0,
        'profile': False,
        'freeze': None,
        'multi_scale': False,
        'overlap_mask': True,
        'mask_ratio': 4,
        'dropout': 0.0,
        'val': True,
    }


def main():
    cfg = get_config()
    train_cfg = load_training_config()

    # Rutas de datos
    data_dir = Path(cfg.get('data.labeled_dir', 'data/labeled')) / 'vehiclemex_pilot'
    data_yaml = data_dir / 'data.yaml'

    if not data_yaml.exists():
        print(f"❌ No se encuentra data.yaml en: {data_yaml}")
        print("   Ejecuta primero: download_vehiclemex.py o coloca dataset Roboflow en data/labeled/vehiclemex_pilot/")
        return 1

    print("=" * 60)
    print("🚀 ENTRENAMIENTO YOLOv8n-seg - ClaimAR Parts Detector")
    print("=" * 60)
    print(f"Data YAML: {data_yaml}")
    print(f"Config: {train_cfg['model']} | {train_cfg['epochs']} epochs | batch={train_cfg['batch']} | imgsz={train_cfg['imgsz']}")
    print(f"Device: {train_cfg['device']}")

    # Cargar modelo
    model = YOLO(train_cfg['model'])

    # Entrenar
    results = model.train(
        data=str(data_yaml),
        epochs=train_cfg['epochs'],
        imgsz=train_cfg['imgsz'],
        batch=train_cfg['batch'],
        device=train_cfg['device'],
        lr0=train_cfg['lr0'],
        lrf=train_cfg['lrf'],
        momentum=train_cfg['momentum'],
        weight_decay=train_cfg['weight_decay'],
        warmup_epochs=train_cfg['warmup_epochs'],
        patience=train_cfg['patience'],
        save_period=train_cfg['save_period'],
        workers=train_cfg['workers'],
        project=train_cfg['project'],
        name=train_cfg['name'],
        exist_ok=train_cfg['exist_ok'],
        pretrained=train_cfg['pretrained'],
        optimizer=train_cfg['optimizer'],
        verbose=train_cfg['verbose'],
        seed=train_cfg['seed'],
        deterministic=train_cfg['deterministic'],
        single_cls=train_cfg['single_cls'],
        rect=train_cfg['rect'],
        cos_lr=train_cfg['cos_lr'],
        close_mosaic=train_cfg['close_mosaic'],
        resume=train_cfg['resume'],
        amp=train_cfg['amp'],
        fraction=train_cfg['fraction'],
        profile=train_cfg['profile'],
        freeze=train_cfg['freeze'],
        multi_scale=train_cfg['multi_scale'],
        overlap_mask=train_cfg['overlap_mask'],
        mask_ratio=train_cfg['mask_ratio'],
        dropout=train_cfg['dropout'],
        val=train_cfg['val'],
    )

    # Métricas finales
    print("\n" + "=" * 60)
    print("✅ ENTRENAMIENTO COMPLETADO")
    print("=" * 60)

    # Guardar métricas en reports/
    import json
    from datetime import datetime

    metrics = {
        'timestamp': datetime.now().isoformat(),
        'model': train_cfg['model'],
        'epochs': train_cfg['epochs'],
        'imgsz': train_cfg['imgsz'],
        'batch': train_cfg['batch'],
        'device': str(train_cfg['device']),
        'best_map50': float(results.best_fitness) if hasattr(results, 'best_fitness') else None,
        'config': train_cfg,
    }

    reports_dir = Path('reports')
    reports_dir.mkdir(exist_ok=True)
    with open(reports_dir / 'yolo_training_metrics.json', 'w') as f:
        json.dump(metrics, f, indent=2, default=str)

    print(f"📊 Métricas guardadas en: {reports_dir}/yolo_training_metrics.json")
    print(f"🏆 Mejor modelo: {Path(train_cfg['project']) / train_cfg['name'] / 'weights' / 'best.pt'}")

    return 0


if __name__ == "__main__":
    sys.exit(main())