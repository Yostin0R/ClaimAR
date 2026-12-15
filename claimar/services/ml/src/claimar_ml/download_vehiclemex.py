#!/usr/bin/env python
"""
ClaimAR ML - Descarga Dataset VehicleMex desde Kaggle
Requiere: kaggle CLI configurado (kaggle.json en ~/.kaggle/)
"""
import sys
sys.path.insert(0, 'src')

import os
import zipfile
from pathlib import Path
import subprocess

from claimar_ml.config import get_config


# Dataset VehicleMex en Kaggle
# Buscar: "vehiclemex" o "vehicle damage segmentation mexico"
# Posibles IDs: "username/vehiclemex" o similar
KAGGLE_DATASETS_TO_TRY = [
    "rithwik/vehiclemex",
    "andrewmvd/vehicle-damage-segmentation",
    "cordsma/vehicle-damage-dataset",
    "ultimak/vehicle-damage",
]


def check_kaggle_credentials() -> bool:
    """Verifica si kaggle.json existe"""
    kaggle_path = Path.home() / '.kaggle' / 'kaggle.json'
    if not kaggle_path.exists():
        print(f"❌ No se encuentra {kaggle_path}")
        print("   1. Ve a https://www.kaggle.com/settings/account")
        print("   2. 'Create New Token' → descarga kaggle.json")
        print("   3. mkdir -p ~/.kaggle && mv kaggle.json ~/.kaggle/")
        print("   4. chmod 600 ~/.kaggle/kaggle.json")
        return False
    return True


def download_dataset(dataset_id: str, output_dir: Path) -> bool:
    """Descarga dataset de Kaggle usando CLI"""
    try:
        cmd = ['kaggle', 'datasets', 'download', '-d', dataset_id, '-p', str(output_dir), '--unzip']
        print(f"⬇️  Descargando: {dataset_id}")
        print(f"   Comando: {' '.join(cmd)}")

        result = subprocess.run(cmd, capture_output=True, text=True, timeout=300)

        if result.returncode == 0:
            print(f"✅ Descargado y descomprimido en: {output_dir}")
            return True
        else:
            print(f"❌ Error: {result.stderr}")
            return False

    except subprocess.TimeoutExpired:
        print("❌ Timeout (5 min) - dataset muy grande")
        return False
    except FileNotFoundError:
        print("❌ 'kaggle' CLI no instalado")
        print("   pip install kaggle")
        return False
    except Exception as e:
        print(f"❌ Error inesperado: {e}")
        return False


def find_vehiclemex_dataset(output_dir: Path) -> list:
    """Busca archivos de imágenes en directorio descargado"""
    img_exts = {'.jpg', '.jpeg', '.png', '.bmp', '.webp', '.JPG', '.PNG'}
    img_files = []

    for ext in img_exts:
        img_files.extend(output_dir.rglob(f'*{ext}'))

    return img_files


def organize_for_yolo(image_dir: Path, output_root: Path, sample_size: int = 100):
    """
    Organiza imágenes descargadas en estructura YOLO básica
    (sin labels - solo para subir a Roboflow y auto-label)
    """
    import random
    import shutil

    img_files = find_vehiclemex_dataset(image_dir)

    if not img_files:
        print("❌ No se encontraron imágenes")
        return

    print(f"📸 Encontradas {len(img_files)} imágenes")

    # Muestreo aleatorio si hay muchas
    if len(img_files) > sample_size:
        selected = random.sample(img_files, sample_size)
        print(f"🔍 Muestreo aleatorio: {sample_size} imágenes")
    else:
        selected = img_files

    # Crear estructura para Roboflow upload
    upload_dir = output_root / 'vehiclemex_for_roboflow'
    upload_dir.mkdir(parents=True, exist_ok=True)

    for i, img in enumerate(selected):
        dst = upload_dir / f"vehiclemex_{i:04d}{img.suffix}"
        shutil.copy2(img, dst)

    print(f"✅ {len(selected)} imágenes copiadas a: {upload_dir}")
    print(f"   Sube esta carpeta a Roboflow → 'Upload Images'")

    return upload_dir


def main():
    import argparse

    parser = argparse.ArgumentParser(description='Descarga VehicleMex desde Kaggle')
    parser.add_argument('--dataset', help='Kaggle dataset ID (ej: user/dataset-name)')
    parser.add_argument('--sample', type=int, default=100, help='Tamaño muestra para Roboflow')
    parser.add_argument('--output', default='data/raw/vehiclemex', help='Directorio salida')
    parser.add_argument('--list', action='store_true', help='Listar datasets sugeridos')
    args = parser.parse_args()

    cfg = get_config()

    if args.list:
        print("🔍 Datasets sugeridos para probar:")
        for ds in KAGGLE_DATASETS_TO_TRY:
            print(f"   kaggle datasets download -d {ds}")
        return

    if not check_kaggle_credentials():
        sys.exit(1)

    output_dir = Path(args.output)
    output_dir.mkdir(parents=True, exist_ok=True)

    # Intentar datasets conocidos
    datasets_to_try = [args.dataset] if args.dataset else KAGGLE_DATASETS_TO_TRY

    success = False
    for ds in datasets_to_try:
        print(f"\n{'='*50}")
        print(f"Probando: {ds}")
        print(f"{'='*50}")

        if download_dataset(ds, output_dir):
            # Buscar imágenes descargadas
            img_files = find_vehiclemex_dataset(output_dir)
            if img_files:
                print(f"✅ Dataset encontrado con {len(img_files)} imágenes")

                # Organizar muestra para Roboflow
                upload_dir = organize_for_yolo(output_dir, Path(cfg.get('data.raw_dir', 'data/raw')), args.sample)

                print(f"\n🎯 SIGUIENTE PASO:")
                print(f"   1. Ve a https://app.roboflow.com")
                print(f"   2. Sube carpeta: {upload_dir}")
                print(f"   3. Auto-Label → Export YOLOv8-seg")
                print(f"   4. Descomprime en: data/labeled/vehiclemex_pilot/")
                success = True
                break
            else:
                print(f"⚠️  Descargado pero no hay imágenes válidas")

    if not success:
        print(f"\n❌ No se pudo descargar ningún dataset")
        print(f"   Opciones:")
        print(f"   1. Busca dataset correcto en kaggle.com/datasets")
        print(f"   2. Usa --dataset TU_USUARIO/TU_DATASET")
        print(f"   3. Descarga manual desde web y coloca en {output_dir}")
        sys.exit(1)


if __name__ == "__main__":
    main()