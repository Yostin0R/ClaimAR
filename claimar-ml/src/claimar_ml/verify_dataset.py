#!/usr/bin/env python
"""
ClaimAR ML - Verificación de Dataset YOLO (Roboflow/Kaggle)
Valida estructura, clases, balanceo y calidad antes de entrenar.
"""
import sys
sys.path.insert(0, 'src')

import yaml
from pathlib import Path
import numpy as np
from collections import Counter

from claimar_ml.config import get_config


EXPECTED_CLASSES = [
    'paragolpes_delantero', 'paragolpes_trasero', 'capo',
    'puerta_delantera_izq', 'puerta_delantera_der',
    'puerta_trasera_izq', 'puerta_trasera_der',
    'faro_delantero_izq', 'faro_delantero_der',
    'vehiculo_completo'  # opcional
]


def verify_yolo_dataset(data_root: Path) -> dict:
    """
    Verifica dataset YOLO (images/ + labels/ con .txt YOLO-seg format)
    Retorna dict con resultados de validación.
    """
    results = {
        'valid': True,
        'errors': [],
        'warnings': [],
        'stats': {},
        'class_distribution': {},
        'split_sizes': {},
    }

    # 1. Verificar data.yaml
    data_yaml = data_root / 'data.yaml'
    if not data_yaml.exists():
        results['valid'] = False
        results['errors'].append(f"Falta data.yaml en {data_root}")
        return results

    with open(data_yaml) as f:
        data_cfg = yaml.safe_load(f)

    print(f"📄 data.yaml cargado:")
    print(f"   train: {data_cfg.get('train')}")
    print(f"   val: {data_cfg.get('val')}")
    print(f"   nc: {data_cfg.get('nc')}")
    print(f"   names: {data_cfg.get('names')}")

    # 2. Verificar clases
    yaml_names = data_cfg.get('names', [])
    yaml_nc = data_cfg.get('nc', 0)

    if isinstance(yaml_names, dict):
        yaml_names = [yaml_names[i] for i in sorted(yaml_names.keys())]

    print(f"\n🔍 Verificando clases...")
    print(f"   Esperadas ({len(EXPECTED_CLASSES)}): {EXPECTED_CLASSES}")
    print(f"   En YAML ({yaml_nc}): {yaml_names}")

    missing = set(EXPECTED_CLASSES) - set(yaml_names)
    extra = set(yaml_names) - set(EXPECTED_CLASSES)
    if missing:
        results['warnings'].append(f"Clases esperadas faltantes en YAML: {missing}")
    if extra:
        results['warnings'].append(f"Clases extra en YAML: {extra}")

    # 3. Verificar splits
    splits = ['train', 'val']
    for split in splits:
        split_path = data_root / split
        if not split_path.exists():
            # Probar rutas relativas desde data.yaml
            rel_path = data_cfg.get(split)
            if rel_path:
                split_path = (data_root / rel_path).resolve()

        if not split_path.exists():
            results['warnings'].append(f"Split '{split}' no encontrado en {split_path}")
            continue

        images_dir = split_path / 'images'
        labels_dir = split_path / 'labels'

        if not images_dir.exists():
            results['errors'].append(f"Falta {images_dir}")
            results['valid'] = False
            continue

        if not labels_dir.exists():
            results['warnings'].append(f"Falta {labels_dir} (¿solo detección sin segmentación?)")

        # Contar archivos
        img_exts = {'.jpg', '.jpeg', '.png', '.bmp', '.webp'}
        img_files = [f for f in images_dir.iterdir() if f.suffix.lower() in img_exts]
        label_files = list(labels_dir.glob('*.txt')) if labels_dir.exists() else []

        results['split_sizes'][split] = {
            'images': len(img_files),
            'labels': len(label_files),
            'path': str(split_path)
        }

        print(f"\n📂 Split: {split}")
        print(f"   Imágenes: {len(img_files)}")
        print(f"   Labels: {len(label_files)}")

        # Verificar correspondencia img-label
        img_stems = {f.stem for f in img_files}
        lbl_stems = {f.stem for f in label_files}
        missing_labels = img_stems - lbl_stems
        orphan_labels = lbl_stems - img_stems

        if missing_labels:
            results['warnings'].append(f"Split {split}: {len(missing_labels)} imágenes sin label")
        if orphan_labels:
            results['warnings'].append(f"Split {split}: {len(orphan_labels)} labels huérfanos")

        # 4. Analizar labels (distribución clases, formato YOLO-seg)
        if label_files:
            class_counts = Counter()
            total_instances = 0
            format_errors = 0
            seg_format = True  # YOLO-seg tiene polígonos (class x1 y1 x2 y2 ...)

            for lbl_file in label_files[:100]:  # Muestra 100 para velocidad
                try:
                    with open(lbl_file) as f:
                        for line in f:
                            line = line.strip()
                            if not line:
                                continue
                            parts = line.split()
                            if len(parts) < 5:
                                format_errors += 1
                                continue
                            cls_id = int(parts[0])
                            class_counts[cls_id] += 1
                            total_instances += 1

                            # Verificar formato segmentación (número impar > 5 de coords)
                            if len(parts) > 5 and (len(parts) - 1) % 2 == 0:
                                seg_format = True
                            else:
                                seg_format = False

                except Exception as e:
                    format_errors += 1

            # Mapear IDs a nombres
            class_dist = {}
            for cls_id, count in class_counts.items():
                name = yaml_names[cls_id] if cls_id < len(yaml_names) else f'class_{cls_id}'
                class_dist[name] = count

            results['class_distribution'][split] = class_dist
            results['stats'][f'{split}_instances'] = total_instances
            results['stats'][f'{split}_format_errors'] = format_errors
            results['stats'][f'{split}_seg_format'] = seg_format

            print(f"   Instancias (muestra 100 labels): {total_instances}")
            print(f"   Distribución clases: {dict(class_dist)}")
            print(f"   Formato segmentación (polígonos): {'✅' if seg_format else '❌ (solo boxes)'}")
            if format_errors:
                print(f"   ⚠️ Errores formato: {format_errors}")

    # 5. Resumen global
    total_imgs = sum(s['images'] for s in results['split_sizes'].values())
    total_labels = sum(s['labels'] for s in results['split_sizes'].values())
    results['stats']['total_images'] = total_imgs
    results['stats']['total_labels'] = total_labels

    print(f"\n{'='*50}")
    print(f"📊 RESUMEN DATASET")
    print(f"{'='*50}")
    print(f"Total imágenes: {total_imgs}")
    print(f"Total labels: {total_labels}")
    print(f"Clases en YAML: {yaml_nc} ({yaml_names})")
    print(f"Formato: {'YOLO-seg (polígonos)' if results['stats'].get('train_seg_format') else 'YOLO (boxes)'}")

    if results['errors']:
        print(f"\n❌ ERRORES ({len(results['errors'])}):")
        for e in results['errors']:
            print(f"   - {e}")
    if results['warnings']:
        print(f"\n⚠️ ADVERTENCIAS ({len(results['warnings'])}):")
        for w in results['warnings']:
            print(f"   - {w}")

    if not results['errors']:
        print(f"\n✅ DATASET VÁLIDO PARA ENTRENAMIENTO")
    else:
        print(f"\n❌ DATASET TIENE ERRORES - CORREGIR ANTES DE ENTRENAR")

    return results


def verify_roboflow_export(zip_path: Path, extract_to: Path) -> dict:
    """Verifica export ZIP de Roboflow antes de extraer."""
    import zipfile

    print(f"📦 Verificando export Roboflow: {zip_path}")

    with zipfile.ZipFile(zip_path, 'r') as z:
        files = z.namelist()
        print(f"   Archivos en ZIP: {len(files)}")

        # Buscar data.yaml
        yaml_files = [f for f in files if f.endswith('data.yaml')]
        if not yaml_files:
            print("   ❌ No hay data.yaml en ZIP")
            return {'valid': False, 'error': 'No data.yaml'}

        print(f"   data.yaml encontrado: {yaml_files}")

        # Extraer a directorio temporal
        extract_to.mkdir(parents=True, exist_ok=True)
        z.extractall(extract_to)

    # Verificar dataset extraído
    return verify_yolo_dataset(extract_to)


def main():
    import argparse

    parser = argparse.ArgumentParser(description='Verifica dataset YOLO ClaimAR')
    parser.add_argument('data_root', nargs='?', default='data/labeled/vehiclemex_pilot',
                        help='Ruta al dataset (default: data/labeled/vehiclemex_pilot)')
    parser.add_argument('--zip', help='Verificar ZIP export Roboflow directamente')
    args = parser.parse_args()

    cfg = get_config()

    if args.zip:
        zip_path = Path(args.zip)
        extract_to = Path(cfg.get('data.labeled_dir', 'data/labeled')) / 'vehiclemex_pilot'
        results = verify_roboflow_export(zip_path, extract_to)
    else:
        data_root = Path(args.data_root)
        results = verify_yolo_dataset(data_root)

    # Exit code para CI/CD
    sys.exit(0 if results.get('valid', False) else 1)


if __name__ == "__main__":
    main()