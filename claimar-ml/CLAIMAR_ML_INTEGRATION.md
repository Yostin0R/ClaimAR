# ClaimAR - ML Integration Guide

## 🎯 Qué Estamos Haciendo

**Entrenando un modelo YOLOv8n-seg** para detectar y segmentar partes visibles
del vehículo (paragolpes, capó, puertas y faros) en fotos de siniestros.

El modelo actual reconoce partes, pero **no determina si están dañadas ni su
severidad**. La IA sugiere y la persona de la aseguradora decide.

---

## 🔧 Cómo Lo Estamos Haciendo

### 1. Dataset (Roboflow Universe)
- **Dataset:** `person-detector/car-parts-segmentation` (v2) — exportado formato YOLOv8-seg
- **18 clases fuente:** `front_bumper`, `rear_bumper`, `hood`, `front_left_door`, `front_right_door`, `back_left_door`, `back_right_door`, `front_left_light`, `front_right_light`, `front_glass`, `back_glass`, `left_mirror`, `right_mirror`, `hood`, `tailgate`, `trunk`, `wheel`, `object`
- **~1,500 imágenes** (train/val/test) con aumento de datos
- Formato: YOLOv8-seg (polígonos normalizados)

### 2. Mapeo a Catálogo ClaimAR (9 partes)
| Fuente (Roboflow) | ClaimAR (catálogo API) |
|-------------------|------------------------|
| `front_bumper` | `paragolpes_delantero` |
| `rear_bumper` | `paragolpes_trasero` |
| `hood` | `capo` |
| `front_left_door` | `puerta_delantera_izq` |
| `front_right_door` | `puerta_delantera_der` |
| `back_left_door` | `puerta_trasera_izq` |
| `back_right_door` | `puerta_trasera_der` |
| `front_left_light` | `faro_delantero_izq` |
| `front_right_light` | `faro_delantero_der` |

> Clases ignoradas: cristales, espejos, maletero, portón, ruedas, objeto genérico.

### 3. Entrenamiento (Google Colab - GPU T4 Gratis)
**Notebook:** `claimar-ml/notebooks/train_claimar_yolov8_seg_colab.ipynb`

```bash
# Modelo base: yolov8n-seg.pt (pre-entrenado COCO)
# 50 epochs | imgsz=640 | batch=8 | T4 GPU
# Tiempo: ~15-25 min
# Output: best.pt (copiado a Drive: claimar_yolo_runs/yolov8n_seg_best.pt)
```

**Pipeline del notebook:**
1. Montar Drive + extraer ZIP dataset → validar `data.yaml`
2. Validar formato + crear `claimar_data_colab.yaml` (9 clases mapeadas)
3. Entrenar YOLOv8n-seg (50 épocas, early stopping patience=10)
4. Evaluar en test split (mAP@0.5 segmentación — target > 0.80)
5. Revisión visual predicciones + guardar pesos/métricas en Drive
6. (Opcional) Exportar TFLite **solo tras aprobación humana** y mAP@0.5 > 0.80

### 4. Modelo Resultante
- **best.pt** → Pesos PyTorch entrenado (9 clases ClaimAR)
- **best.tflite** → Exportación TFLite disponible para evaluación móvil
- **Clases detectadas:** 9 partes del catálogo ClaimAR
- **mAP@0.5 de segmentación en test:** 0.878
- **mAP@0.5:0.95 de segmentación en test:** 0.772

Este detector identifica y segmenta partes visibles del vehículo; **no detecta
si están dañadas ni estima severidad**. Sus resultados no deben convertirse en
un daño o decisión de cobertura. Esas capacidades requieren modelos y validación
adicionales; la decisión final corresponde a una persona de la aseguradora.

---

## 📦 Datasets Pendientes / Próximos Pasos (Requisitos)

| Dataset | Propósito | Estado | Acción Requerida |
|---------|-----------|--------|------------------|
| **Kaggle Car Damage Dataset** | Fine-tuning detector + variedad daños/ángulos | 📋 Pendiente | Descargar + convertir a YOLO-seg + merge con Roboflow |
| **COCO (clases vehicle)** | Pre-training / Transfer learning backbone | 📋 Pendiente | Filtrar clases vehicle/car/truck + entrenar backbone |
| **Renders 3D Blender controlados** | Validación edge cases (iluminación extrema, oclusiones, ángulos raros) | 📋 Pendiente | Generar en Blender (modelos 3D genéricos + HDRI) |
| **Fotos reales (taller convenio)** | Test set real + domain adaptation (sim2real) | 📋 Pendiente | Coordinar acceso + etiquetar 200-500 imgs |
| **VehicleMex (etiquetado partes + severidad)** | Dataset propio ClaimAR para fine-tune + validación real | 📋 Pendiente | Desplegar CVAT/LabelStudio + etiquetar 500-1000 imgs |
| **Datos sintéticos fraude** | Entrenar detector anomalías (pHash, GPS, daños previos) | 📋 Pendiente | Generar scripts de augmentación + pHash |

> **Estrategia:** Baseline Roboflow (✅) → Fine-tune Kaggle/Blender → Validar en fotos reales → Dataset propio VehicleMex → Iterar

---

## Servicio de inferencia backend

El paquete `claimar-ml` incluye `claimar_ml.parts_detector.PartsDetector`, que
carga `models/yolov8n_seg_best.pt` y devuelve código de parte, confianza, caja
y polígono de segmentación. El checkpoint actual alcanza mAP@0.5 de 0.878 y
mAP@0.5:0.95 de 0.772 en el conjunto de prueba. El checkpoint y los datos de
evaluación se guardan localmente en `models/` y `reports/`; ambos directorios
están excluidos de Git.

```python
from claimar_ml.parts_detector import PartsDetector

detector = PartsDetector()
parts = detector.detect("/ruta/a/foto.jpg")
for part in parts:
    print(part.part_code, part.confidence, part.box_xyxy)
```

### Servicio HTTP interno: `POST /ia/detectar-partes`

Se implementó un servicio FastAPI interno en `claimar_ml.api` que expone el
detector como endpoint HTTP:

- **Endpoint:** `POST /ia/detectar-partes` (multipart/form-data con campo `image`)
- **Entrada:** Imagen JPEG o PNG (máx. 10 MB por defecto, configurable)
- **Salida:** JSON con `modelVersion`, `imageWidth`, `imageHeight`, `detections[]`
- **Cada detección:** `partCode`, `confidence`, `bbox` [x1,y1,x2,y2], `segmentation` polígono
- **Autenticación:** Solo servicio interno (bearer token entre servicios)
- **Validaciones:** content-type, extensión, tamaño, contenido real de imagen (PIL verify)
- **Límites:** Tamaño archivo, dimensiones imagen, concurrencia (configurable)
- **Health/Readiness:** `/health` (básico), `/readiness` (verifica modelo cargado)

```python
from claimar_ml.api import app
import uvicorn

# Ejecutar servidor
uvicorn.run(app, host="0.0.0.0", port=8001)
```

El contrato OpenAPI se actualizó en `claimar-api/docs/openapi.yaml` con los
schemas `DetectPartsRequest`, `DetectPartsResponse`, `PartDetection` y el
endpoint `/ia/detectar-partes` (tag IA, interno, no público).

La implementación local requiere `CLAIMAR_SERVICE_TOKEN` con al menos 32
caracteres y falla al iniciar si falta el token o el checkpoint. Calcula el
SHA-256 del archivo y lo incluye (abreviado) en `modelVersion`; `readiness`
comprueba que el detector está cargado. Por defecto acepta archivos de hasta
10 MB e imágenes de hasta 40 megapíxeles. La inferencia corre fuera del event
loop, se serializa por proceso y usa un temporal que se elimina al terminar.
La validación local más reciente pasó 31 pruebas enfocadas; Redocly validó el
contrato con dos advertencias ya existentes en `/health` y en las URLs de
servidores de ejemplo/desarrollo.

Esto demuestra implementación y validación local, no despliegue: el checkpoint
continúa excluido de Git, no hay mecanismo reproducible acordado para
distribuirlo y no se ha conectado este servicio con la API principal ni con
Flutter.

El endpoint **no determina daños ni severidad**; solo partes visibles con su
geometría. La decisión de cobertura/daño corresponde a una persona de la
aseguradora (regla de negocio transversal).

La cámara y las fotos de la app Flutter aún son simuladas. El endpoint de
clasificación `/ia/clasificar` solo debe conectarse cuando el backend pueda
recibir fotos reales y existan modelos validados para estimar daños/severidad.
Hasta entonces, las partes que devuelva este detector son observaciones técnicas
para revisión, no daños confirmados.

---

## 🔗 Flujo Completo ClaimAR

```
Fotos reales ──▶ API principal (integración pendiente)
                         │
                         ▼
             Servicio ML interno implementado
                         │
                         ▼
             Partes visibles + máscaras
                         │
         Modelo de daño/severidad pendiente
                         │
                         ▼
              Revisión y decisión humana
```

---

## 📋 Próximos Pasos

| Paso | Qué | Tiempo |
|------|-----|--------|
| 1. ✅ | Entrenar baseline YOLOv8-seg para 9 partes | Completado |
| 2. ✅ | Añadir inferencia de partes al paquete Python | Completado |
| 3. ✅ | Implementar y probar localmente API interna `/ia/detectar-partes` | 31 pruebas enfocadas pasan |
| 4. 🔜 | Acordar versionado del checkpoint, desplegar y conectar con API principal | Pendiente |
| 5. 🔜 | Reunir y etiquetar fotos reales autorizadas; medir calidad y latencia | Pendiente |
| 6. 🔜 | Entrenar un modelo de daño/severidad dedicado | Pendiente |
| 7. 🔜 | Integrar resultados orientativos con revisión humana | Pendiente |

---

## 📁 Archivos Clave

| Archivo | Qué es | Dónde |
|---------|--------|-------|
| `yolov8n_seg_best.pt` | Pesos PyTorch entrenados (9 partes) | `models/yolov8n_seg_best.pt` |
| `best.onnx` | Modelo portable | Mismo directorio |
| `yolov8n_seg_best.tflite` | Exportación TFLite para evaluación móvil (13.8 MB) | Drive / carpeta de modelos |
| `data.yaml` | Config dataset | Dataset root |
| `carparts-seg.yaml` | Config Roboflow | Ultralytics auto |
| `src/claimar_ml/api.py` | Servicio FastAPI `/ia/detectar-partes` | claimar-ml package |
| `src/claimar_ml/parts_detector.py` | Detector de partes (clase PartsDetector) | claimar-ml package |
| `tests/test_api.py` | Tests unitarios endpoint | claimar-ml/tests/ |
| `claimar-api/docs/openapi.yaml` | Contrato API actualizado | claimar-api/docs/ |

---

## 🎯 Resumen

| Qué | Cómo | Dónde |
|-----|------|-------|
| **Detectar partes visibles** | YOLOv8n-seg | Servicio Python `claimar_ml.parts_detector` |
| **Detectar daños / severidad** | Modelo dedicado pendiente | No implementar con el detector de partes |
| **Estimar costo/tiempo** | Rules Engine + tablas referencia | Dart/Python |
| **Decidir cobertura** | Inspector de la aseguradora | Revisión humana obligatoria |

**Estado actual:** modelo de partes entrenado; detector y servicio HTTP
implementados y validados localmente. El despliegue, la distribución
reproducible del checkpoint, el flujo de fotos reales y la conexión con la API
principal/Flutter siguen pendientes.