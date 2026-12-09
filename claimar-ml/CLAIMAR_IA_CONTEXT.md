# ClaimAR — Contexto Completo para Entrenamiento de Modelo IA

> **Documento base para definir y entrenar el modelo de IA que estime costos y tiempos de siniestros vehiculares**
> **Proyecto Integrador UIDE** — Equipo: Yostin Ruiz (App), Santiago Ríos (Backend), Derky Sánchez (IA/Datos)
> **Periodo:** Oct 2026 – Feb 2027 | **Entrega final:** Semana 16
> **Última actualización:** 02 Dic 2026

---

## 1. Resumen del Proyecto

**ClaimAR** es una aplicación móvil para agilizar los reclamos de siniestros **vehiculares** (autos, motos, camiones ligeros). El enfoque principal es la **autoinspección del asegurado** (Fase 1) y la **inspección en campo del inspector** (Fase 2).

### Flujo Principal (Fase 1 - MVP Semana 16)
```
Asegurado reporta → IA analiza (severidad + cobertura) → Inspector revisa (confirma/rectifica) → Asegurado notificado
```

### Flujo Secundario (Fase 2 - Extensión)
```
Inspector en campo → 7 fotos guiadas + GPS + AR → IA severidad → Sync offline → Panel ajustador → Informe PDF
```

---

## 2. Datasets Disponibles

### 2.1 VehicleMex — Clasificación de Tipo de Vehículo
**Fuente:** `dataset_limpio_vehiclemex (2).csv` (2.1 MB, ~7,712 registros)  
**Ubicación:** `/home/derky/Descargas/dataset_limpio_vehiclemex (2).csv`

| Columna | Tipo | Descripción |
|---------|------|-------------|
| `image_path` | string | Ruta relativa a la imagen |
| `sha256` | string | Hash SHA-256 (deduplicación) |
| `vehicle_class` | string | AUTOBUS(B), CAMION UNITARIO (C), TRACTOCAMON ARTICULADO (T-S) |
| `subclass` | string | Subclase detallada (B2, B3, B4, C2, C3, T2-S2, T2-S3, T3-S2, T3-S3, etc.) |
| `class_id` | int | 0, 1, 2 |
| `split` | string | train / validation / test |

**Limitaciones:** NO tiene etiquetas de daño, partes, costos, tiempos, ángulos específicos, ni metadatos de siniestro.

---

### 2.2 Car Parts Segmentation v2 (Roboflow) — Detección de Partes
**Fuente:** Roboflow Universe — `person-detector/car-parts-segmentation` v2  
**Formato:** YOLOv8-seg (polígonos) exportado como ZIP con `data.yaml` + splits train/val/test  
**~1,500 imágenes** con aumento de datos  

**18 clases fuente → 9 clases ClaimAR (mapeo acordado):**

| Roboflow (18) | ClaimAR (9) | Uso |
|---------------|-------------|-----|
| `front_bumper` | `paragolpes_delantero` | ✅ |
| `rear_bumper` | `paragolpes_trasero` | ✅ |
| `hood` | `capo` | ✅ |
| `front_left_door` | `puerta_delantera_izq` | ✅ |
| `front_right_door` | `puerta_delantera_der` | ✅ |
| `back_left_door` | `puerta_trasera_izq` | ✅ |
| `back_right_door` | `puerta_trasera_der` | ✅ |
| `front_left_light` | `faro_delantero_izq` | ✅ |
| `front_right_light` | `faro_delantero_der` | ✅ |
| `front_glass`, `back_glass` | — | ❌ Ignorar |
| `left_mirror`, `right_mirror` | — | ❌ Ignorar |
| `tailgate`, `trunk` | — | ❌ Ignorar |
| `wheel` | — | ❌ Ignorar |
| `object` | — | ❌ Ignorar |

> **Nota:** El catálogo API ClaimAR define 9 `VehiclePart` codes. Este dataset cubre esas 9; las 9 restantes no se mapean.

---

### 2.3 Datasets Costos/Tiempos Reales (Descubiertos 30 Nov 2026)
| Dataset | Archivo | Tamaño | Contenido Clave |
|---------|---------|--------|-----------------|
| **Parts Prices** | `prices_dataset.csv` | ~632 rows | 5 modelos × 7 años × 3 talleres × ~20 partes (USD reales) |
| **Repair Orders** | `repair_orders.csv` | 18.6 MB | Órdenes reales: process_hours, fault_type (9), fault_level (3), costos, tiempos |
| **MechanicDB** | (HuggingFace/Kaggle) | 90 DTCs, 326 fixes | OBD-II codes → procedimientos estandarizados (difficulty, parts_cost, labor_hours) |

Estos 3 datasets alimentan el **Rules Engine Stage 1** (costos/tiempos base por parte×operación).

### Fuente
- **Archivo:** `dataset_limpio_vehiclemex (2).csv` (2.1 MB, ~7,712 registros)
- **Ubicación:** `/home/derky/Descargas/dataset_limpio_vehiclemex (2).csv`

### Estructura del Dataset
| Columna | Tipo | Descripción |
|---------|------|-------------|
| `image_path` | string | Ruta relativa a la imagen |
| `sha256` | string | Hash SHA-256 de la imagen (deduplicación) |
| `vehicle_class` | string | Clase principal: AUTOBUS(B), CAMION UNITARIO (C), TRACTOCAMON ARTICULADO (T-S) |
| `subclass` | string | Subclase detallada (B2, B3, B4, C2, C3, T2-S2, T2-S3, T3-S2, T3-S3, etc.) |
| `class_id` | int | ID numérico de clase (0, 1, 2) |
| `split` | string | train / validation / test |
| `extension` | string | .jpg / .png |
| `image_format` | string | JPEG / PNG |
| `color_mode` | string | RGB (principal) |
| `file_size_bytes` | int | Tamaño del archivo |
| `width` | int | Ancho en píxeles |
| `height` | int | Alto en píxeles |
| `aspect_ratio` | float | Ratio ancho/alto |
| `size_iqr_high` | int | Flag outlier tamaño (IQR) |
| `width_eda_z` | float | Z-score ancho |
| `height_eda_z` | float | Z-score alto |
| `log_file_size_eda_z` | float | Z-score log tamaño |
| `aspect_ratio_eda_z` | float | Z-score aspect ratio |
| `color_mode_CMYK/L/P/RGB/RGBA` | int | One-hot encoding del modo de color |

### Distribución de Clases
| Vehicle Class | Subclass | Count | Class ID |
|---------------|----------|-------|----------|
| AUTOBUS(B) | B2 | 4,101 | 0 |
| CAMION UNITARIO (C) | C2 | 1,435 | 1 |
| CAMION UNITARIO (C) | C3 | 560 | 1 |
| TRACTOCAMON ARTICULADO (T-S) | T2-S3 | 368 | 2 |
| AUTOBUS(B) | B3 | 366 | 0 |
| TRACTOCAMON ARTICULADO (T-S) | T3-S3 | 335 | 2 |
| TRACTOCAMON ARTICULADO (T-S) | T3-S2 | 277 | 2 |
| TRACTOCAMON ARTICULADO (T-S) | T2-S2 | 94 | 2 |
| AUTOBUS(B) | B4 | 65 | 0 |
| TRACTOCAMON ARTICULADO (T-S) | T2-S1 | 49 | 2 |
| CAMION UNITARIO (C) | C3-R2 | 21 | 1 |
| TRACTOCAMON ARTICULADO (T-S) | T3-S1 | 18 | 2 |
| CAMION UNITARIO (C) | C2-R2 | 12 | 1 |
| CAMION UNITARIO (C) | C3-R3 | 8 | 1 |
| CAMION UNITARIO (C) | C2-R3 | 3 | 1 |

### Splits
- **Train:** 5,398
- **Validation:** 1,542
- **Test:** 772
- **Total:** 7,712

### Limitaciones del Dataset Actual
⚠️ **Este dataset NO contiene:**
- Etiquetas de **daño** (leve/moderado/grave/pérdida total)
- Etiquetas de **partes del vehículo** (paragolpes, capó, puertas, faros)
- **Costos de reparación** ni **tiempos estimados**
- Fotos de **ángulos específicos** (frontal, trasera, laterales, detalles, VIN)
- Metadatos de **siniestro** (tipo de accidente, GPS, timestamp, relato)

---

## 3. Objetivos del Modelo IA (Según Especificación)

### 3.1 Pipeline IA Completo (CLAIMAR_PROJECT_SPEC.md §5)

```
Foto Vehículo (7 ángulos)
        │
        ▼
┌───────────────────────┐
│  DETECTOR PARTES      │  ← YOLOv8n-seg fine-tuned (Roboflow Car Parts v2)
│  (Bounding boxes +    │     Clases: 9 partes ClaimAR (mapeo 18→9)
│   segmentación)       │     Entrenado en Colab GPU T4 (50 épocas)
└───────────┬───────────┘

> **Estado actual (2 Dic 2026):** ✅ Entrenamiento completado (mAP@0.5 seg=0.878) + ✅ Servicio HTTP interno `POST /ia/detectar-partes` implementado (FastAPI) + tests unitarios + contrato OpenAPI actualizado. Próximo: revisión visual + export TFLite + validación en fotos reales autorizadas.

> **Alcance de la validación local:** la implementación requiere un bearer token
> interno, valida JPEG/PNG y límites de carga, y tiene 31 pruebas enfocadas
> aprobadas. Esto no acredita despliegue, distribución reproducible del
> checkpoint ni integración con la API principal/Flutter. La detección sigue
> limitada a partes visibles; no predice daño, severidad ni cobertura.

            │
            ▼
┌───────────────────────┐
│  CLASIFICADOR         │  ← ResNet50 / EfficientNet-B0 / ViT small
│  SEVERIDAD POR PARTE  │     4 clases: leve, moderado, grave, perdida_total
│  + Confianza (0-1)    │     Multi-label: una foto → múltiples partes
└───────────┬───────────┘
            │
            ▼
┌───────────────────────┐
│  AGREGADOR CASO       │  ← Reglas + ML ligero (XGBoost)
│  Severidad global     │     Input: severidades por parte, ángulos, metadatos
│  Confianza global     │     Output: severidad_caso + confianza_caso
└───────────┬───────────┘
            │
            ▼
┌───────────────────────┐
│  DETECTOR ANOMALÍAS   │
│  - Hash duplicados    │  ← Perceptual hash (pHash) + FAISS index
│  - GPS vs parte       │  ← Geocoding inverso + validación lógica
│  - Daños previos BD   │  ← Historial vehicle_id + partes
└───────────┬───────────┘
            │
            ▼
┌───────────────────────┐
│  SUGERENCIA COBERTURA │  ← Reglas de póliza + modelo de texto (relato)
│  (Fase 1)             │     Input: accident_type, covered_types, exclusions,
│                       │            relato vs partes detectadas, alertas
│                       │     Output: probablemente_cubierto |
│                       │             probablemente_no_cubierto |
│                       │             requiere_revision + motivo
└───────────────────────┘
```

### 3.2 Métricas Objetivo (Semana 16)

| Métrica | Target | Mínimo Aceptable |
|---------|--------|------------------|
| Accuracy partes (detector) | > 90% | > 80% |
| F1-score severidad (4 clases) | > 0.85 | > 0.75 |
| Precision anomalías (fraude) | > 80% | > 70% |
| Recall anomalías (fraude) | > 70% | > 60% |
| Latencia inferencia (móvil) | < 500ms | < 1s |
| Latencia inferencia (server) | < 200ms | < 500ms |

### 3.3 Modelo On-Device vs Server (Decisión: **Híbrido**)

| Componente | Enfoque | Justificación |
|------------|---------|---------------|
| **Detector partes** | On-device (ML Kit / TFLite) | Offline, latencia ~0, privacidad |
| **Clasificador severidad** | Server-side (FastAPI + PyTorch) | Modelo grande, mejor precisión, actualizable |
| **Detector anomalías** | Server-side | Requiere BD histórica, FAISS index |
| **Sugerencia cobertura** | Server-side | Reglas de póliza + modelo texto |

---

## 4. Catálogo de Partes Vehículo (9 Genéricos - MVP)

| Code | Nombre | Categoría | Modelo 3D |
|------|--------|-----------|-----------|
| `paragolpes_delantero` | Paragolpes Delantero | carroceria | `paragolpes_front.glb` |
| `paragolpes_trasero` | Paragolpes Trasero | carroceria | `paragolpes_rear.glb` |
| `capo` | Capó / Capot | carroceria | `hood.glb` |
| `puerta_delantera_izq` | Puerta Delantera Izquierda | carroceria | `door_front_left.glb` |
| `puerta_delantera_der` | Puerta Delantera Derecha | carroceria | `door_front_right.glb` |
| `puerta_trasera_izq` | Puerta Trasera Izquierda | carroceria | `door_rear_left.glb` |
| `puerta_trasera_der` | Puerta Trasera Derecha | carroceria | `door_rear_right.glb` |
| `faro_delantero_izq` | Faro Delantero Izquierdo | iluminacion | `headlight_left.glb` |
| `faro_delantero_der` | Faro Delantero Derecho | iluminacion | `headlight_right.glb` |

---

## Datasets Pendientes (Requisitos Futuros)

| Dataset | Propósito | Estado | Acción Requerida |
|---------|-----------|--------|------------------|
| **Kaggle Car Damage Dataset** | Fine-tuning detector + variedad daños/ángulos | 📋 Pendiente | Descargar + convertir a YOLO-seg + merge con Roboflow |
| **COCO (clases vehicle)** | Pre-training / Transfer learning backbone | 📋 Pendiente | Filtrar clases vehicle/car/truck + entrenar backbone |
| **Renders 3D Blender controlados** | Validación edge cases (iluminación extrema, oclusiones, ángulos raros) | 📋 Pendiente | Generar en Blender (modelos 3D genéricos + HDRI) |
| **Fotos reales (taller convenio)** | Test set real + domain adaptation (sim2real) | 📋 Pendiente | Coordinar acceso + etiquetar 200-500 imgs |
| **VehicleMex (etiquetado partes + severidad)** | Dataset propio ClaimAR para fine-tune + validación real | 📋 Pendiente | Desplegar CVAT/LabelStudio + etiquetar 500-1000 imgs |
| **Datos sintéticos fraude** | Entrenar detector anomalías (pHash, GPS, daños previos) | 📋 Pendiente | Generar scripts de augmentación + pHash |

> **Estrategia:** Baseline Roboflow (✅ entrenando Colab) → Fine-tune Kaggle/Blender → Validar en fotos reales → Dataset propio VehicleMex → Iterar

---

## 5. Ángulos Fotográficos Obligatorios (7 + 1)

| Angle Code | Nombre | Descripción | Validación |
|------------|--------|-------------|------------|
| `frontal` | Frontal | Paragolpes, capó, faros, parrilla | Requerido |
| `trasera` | Trasera | Paragolpes, maletero, luces traseras | Requerido |
| `lateral_izq` | Lateral Izquierdo | Puertas, guardabarros, estribera | Requerido |
| `lateral_der` | Lateral Derecho | Puertas, guardabarros, estribera | Requerido |
| `detalle_1` | Detalle Daño 1 | Abolladura, rayón, rotura principal | Requerido |
| `detalle_2` | Detalle Daño 2 | Segundo daño o ángulo distinto | Requerido |
| `vin_placa` | VIN / Placa | Identificación vehículo | Requerido |
| `contexto` | Contexto | Lugar accidente, señalización | Opcional |

---

## 6. Tipos de Siniestros Cubiertos

- Choque entre dos o más vehículos
- Colisión contra objeto fijo (poste, muro, guardarraíl)
- Vuelco / volcadura
- Atropello a peatón/ciclista (daño al vehículo)
- Caída de objetos (árbol, escombros) sobre vehículo
- Incendio del vehículo
- Robo / hurto del vehículo (daños por recuperación)
- Daños por fenómenos naturales (granizo, inundación, caída de árboles)

---

## 7. Variables Objetivo para Estimación de Costos y Tiempos

### 7.1 Variables de Entrada (Features)
**Desde la app (registro del siniestro):**
- `accident_type` (8 categorías)
- `vehicle_class` (auto, moto, camión ligero, bus, tractocamión)
- `vehicle_brand`, `vehicle_model`, `vehicle_year`
- `parts_damaged[]` (array de 9 partes posibles con severidad cada una)
- `severidad_global` (leve/moderado/grave/perdida_total)
- `confianza_ia` (0.0 - 1.0)
- `fraud_flags[]` (foto_repetida, gps_sospechoso, danio_previo)
- `policy_type` (todo_riesgo, basico, etc.)
- `covered_types[]` (coberturas de la póliza)
- `exclusions[]` (exclusiones de la póliza)

**Desde fuentes externas:**
- Precios de repuestos (catálogo aseguradora / talleres)
- Mano de obra por hora (por región/taller)
- Tiempos estándar de reparación por parte (libros de tiempos)

### 7.2 Variables Objetivo (Targets)
| Target | Tipo | Descripción |
|--------|------|-------------|
| `estimated_repair_cost` | Float (USD) | Costo total estimado de reparación (repuestos + mano de obra + pintura) |
| `estimated_repair_time` | Float (horas/días) | Tiempo estimado de reparación en taller |
| `total_loss_threshold` | Boolean | Si costo_reparación > valor_vehículo → pérdida total |
| `coverage_suggestion` | Enum | probablemente_cubierto / probablemente_no_cubierto / requiere_revision |
| `coverage_reason` | Text | Explicación en lenguaje natural |

---

## 8. Arquitectura Técnica Relevante para IA

### Stack IA
| Capa | Tecnología |
|------|------------|
| **Framework** | PyTorch / TensorFlow |
| **Detector** | YOLOv8 / Detectron2 |
| **Clasificador** | ResNet50 / EfficientNet-B0 / ViT-small |
| **Agregador** | XGBoost / LightGBM |
| **Anomalías** | pHash + FAISS / Isolation Forest |
| **Serving** | FastAPI (Python 3.11+) |
| **On-device** | TensorFlow Lite / ML Kit |
| **Object Storage** | MinIO (S3-compatible) |

### Endpoints IA Clave (API)
```
POST /ia/clasificar          # Clasifica fotos → severidad + partes + confianza
POST /ia/detectar-partes     # YOLO detector (bbox + segmentación)
POST /ia/anomalias           # pHash duplicados, GPS, daños previos
POST /ia/sugerir-cobertura   # Reglas póliza + relato → sugerencia
GET  /modelos/partes/{code}.glb  # Descarga modelo 3D parte
```

---

## 9. Datasets Adicionales Requeridos (Gap Analysis)

### 9.1 Datasets YA DISPONIBLES (Descubiertos 30 Nov 2026) ✅

| Dataset | Archivo / Fuente | Tamaño | Contenido Clave | Mapeo ClaimAR Pendiente |
|---------|------------------|--------|-----------------|------------------------|
| **Parts Prices** | `prices_dataset.csv` (local) | 632 rows | 5 modelos × 7 años × 3 talleres × ~20 partes | Partes dataset (boot, hood, door, fender, bumper, headlight, light) → 9 partes ClaimAR |
| **Repair Orders** | `repair_orders.csv` (local, 18.6MB) | ~1000+ rows | process_hours, fault_type (9), fault_level (3), car_brand/model/age, technician_level, labor_fee, parts_fee, total_fee, parts_wait_hours, is_rework, satisfaction | fault_type → partes ClaimAR + severidad; process_hours → tiempo por reparación |
| **MechanicDB** | HuggingFace `Ichlibitiche/mechanicdb-obd2-repair-sample` | 90 DTCs, 326 fixes, 449 parts | OBD-II codes → repair procedures (difficulty, parts_cost_range, labor_hours, steps), replacement_parts con URLs | DTC/fault_type → partes + operaciones + costos/tiempos referencia |

### 9.2 Datasets AÚN REQUERIDOS (Gap Residual)

| Dataset | Propósito | Estado | Fuente Sugerida |
|---------|-----------|--------|-----------------|
| **Daños etiquetados** (partes + severidad) | Entrenar clasificador severidad | 📋 Pendiente | Kaggle Car Damage + COCO adaptado + Renders Blender |
| **Pólizas + coberturas + exclusiones** | Sugerencia cobertura | 📋 Pendiente | Datos sintéticos basados en pólizas reales ecuatorianas |
| **Historial siniestros por vehículo** | Detector daños previos | 📋 Pendiente | Datos sintéticos / taller convenio |
| **Fotos 7 ángulos reales** | Validación pipeline completo | 📋 Pendiente | Taller convenio / chatarrería (fotos controladas) |

---

## 10. Cronograma IA (Extracto CLAIMAR_PROJECT_SPEC.md §15)

| Semana | Entregable IA | Responsable |
|--------|---------------|-------------|
| 6-7 | Dataset preparación + augmentación | Derky |
| 8 | **IA v1**: Detector partes (YOLO) + Clasificador severidad 4 clases + API `/ia/clasificar` | Derky |
| 9 | Integración IA ↔ App + Notificaciones | Derky + Yostin + Santiago |
| 10 | **Entrega Fase II**: IA clasifica fotos reales, notificaciones llegan | Todos |
| 11 | AR Móvil: máscaras tiempo real (usa salida IA) | Yostin + Derky |
| 14 | Fraude IA: pHash duplicados + GPS sospechoso + daños previos + alertas | Derky |
| 15 | Pruebas integradas, optimización, docs finales | Todos |

---

## 11. Restricciones y Consideraciones Críticas

### 11.1 Técnicas
- **Solo Android** (materia Programación Móvil) → ARCore nativo, no ARKit
- **Offline-first obligatorio** → Modelo detector partes debe correr on-device (TFLite)
- **Latencia móvil < 500ms** → Modelos cuantizados (INT8), poda, distilación
- **Tamaño modelo on-device < 50MB** → EfficientNet-B0 / MobileNetV3 / YOLOv8n
- **Datos ficticios en prototipo** → LOPDP Ecuador (hash placa/VIN, anonimización)

### 11.2 Académicas
- **Materia IA** (Milton Palacios): Clasificación daño vehicular 4 clases, métricas, ética
- **Materia Minería de Datos** (Byron Acaro): Análisis histórico reclamos, patrones fraude, Random Forest/SVM
- **Materia Estructura de Datos** (Charlie Cardenas): Cola prioridad severidad, hash fotos duplicadas
- **Entregables calificables:** Modelo entrenado, matriz confusión, código ético IA, notebook documentado

### 11.3 Riesgos Principales (Mitigación)
| Riesgo | Prob. | Impacto | Mitigación |
|--------|-------|---------|------------|
| Sin datos reales daños etiquetados | Alta | Alta | Datos sintéticos (Blender) + Kaggle + fotos controladas |
| IA clasifica mal severidad | Alta | Media | Solo apoyo + mostrar confianza + umbral bajo → "requiere revisión" |
| Tiempo insuficiente | Alta | Alta | Priorizar MVP: 1) Registro 7 ángulos, 2) IA 4 clases, 3) Sync+Panel, 4) PDF. AR/fraude = post-semestre |

---

## 12. Decisiones Pendientes (Checklist Interactivo - Q1-Q15)

> **Extraídas de CLAIMAR_PROJECT_SPEC.md §16** — Requieren confirmación antes de entrenar

| ID | Pregunta | Opciones | Recomendación |
|----|----------|----------|---------------|
| **Q1** | Canal Compartir MVP | Telegram Bot / WhatsApp Business API / Ambos / Solo enlace | **Telegram Bot** (gratis, inmediato) |
| **Q2** | Modelos 3D AR | Genéricos (8-12) / Específicos marca/modelo/año / Híbrido / Fotogrametría | **✅ Escalable: Genéricos 8-12 MVP + arquitectura preparada para específicos marca/modelo/año** |
| **Q3** | IA On-Device vs Server | **Híbrido** (detector on-device + clasificador server) / Todo on-device / Todo server / Solo ML Kit | **✅ Híbrido CONFIRMADO** (Detector on-device TFLite + Clasificador/Anomalías/Cobertura server-side) |
| **Q4** | Panel Ajustador Tech | React/Next.js / Flutter Web / Híbrido | **React/Next.js** (tablas, bulk, export) |
| **Q5** | Auth Web Informe | JWT en URL (7 días, sin login) / Login obligatorio / Mixto / Magic Link | **JWT en URL** (público solo lectura) |
| **Q6** | Object Storage | **MinIO** (self-hosted, gratis) / AWS S3 / GCS / Firebase / Local | **MinIO** (MVP en VPS) |
| **Q7** | Color Tema Material 3 | Azul `#1565C0` / Verde `#2E7D32` / Naranja `#E65100` / Otro | **Azul Aseguradora** (confianza) |
| **Q8** | Canales Notificación | Solo Push FCM / Push + Email / Push + Email + SMS / Webhook | **Solo Push** (MVP) |
| **Q9** | Generación PDF | **Híbrido** (Backend WeasyPrint + Flutter Web printing) / Solo Backend / Solo Flutter / LaTeX | **Híbrido** |
| **Q10** | Estrategia Sync | **Híbrido** (Auto WiFi+batería + Botón manual) / Solo Auto / Solo Manual / Solo al abrir | **Híbrido** |
| **Q11** | Librería AR Web | `<model-viewer>` + model_viewer_plus / Three.js dart:js_interop / three_dart / 8th Wall | **model-viewer** (declarativo, WebXR+Quick Look) |
| **Q12** | Datasets IA | **Mixto** (Kaggle + COCO + Blender renders) / Solo públicos / Solo renders / Solo reales | **✅ Mixto CONFIRMADO** (Kaggle Car Damage + COCO adaptado + Renders Blender controlados) |
| **Q13** | Backend Framework | **Python FastAPI** / Node.js NestJS / Go Gin / Dart DartFrog | **FastAPI** (definido) |
| **Q14** | Base de Datos | **PostgreSQL 16+** / +TimescaleDB / MongoDB / SQLite+Postgres | **PostgreSQL** (definido) |
| **Q15** | Hosting Prod | **VPS + Docker Compose** ($20-50/mes) / Cloud Run / AWS ECS / Kubernetes | **VPS** (control total, costo fijo) |

---

## 13. Próximos Pasos Inmediatos (Para Entrenamiento IA)

1. ✅ **Decisiones Q2, Q3, Q12, NEW-1 a NEW-4 CONFIRMADAS** (ver §12)
2. **Procesar datasets reales** → `repair_costs_reference.csv` + `repair_times_reference.csv` + mapeos JSON
3. **Configurar infraestructura ML**: repo `claimar-ml`, MLflow, DVC, GPU (Colab Pro/RunPod escalable a nube)
4. **Etiquetar piloto VehicleMex** (100 imgs balanceadas) para baseline YOLOv8n-seg + EfficientNet-B0
5. **Implementar Rules Engine Stage 1** con datos reales (costos base + factores severidad/vehículo/región)
6. **Generar dataset residuals mezclado** (repair_orders reales + sintético) → Entrenar Stage 2 XGBoost
7. **Pipeline validación**: Cross-validation + test set controlado + métricas objetivo (§5.2)

---

## 14. Referencias de Archivos del Proyecto

| Archivo | Ubicación | Descripción |
|---------|-----------|-------------|
| `CLAIMAR_PROJECT_SPEC.md` | `/home/derky/Descargas/` | Especificación completa (1300+ líneas) |
| `PERFIL_CLAIMAR_VEHICULOS.md` | `/home/derky/escritorio/proyecto/` | Perfil proyecto integrador UIDE |
| `GA-2.1_GrupoN_Requisitos.md` | `/home/derky/escritorio/proyecto/` | SRS IEEE 830 / ISO 29148 |
| `README.md` | `/home/derky/Descargas/` | README público del proyecto |
| `dataset_limpio_vehiclemex (2).csv` | `/home/derky/Descargas/` | Dataset VehicleMex (7,712 imágenes) |
| `claimar-diagrama.html` | `/home/derky/escritorio/proyecto/` | Diagramas Mermaid interactivos |

---

## 15. Contacto y Roles

| Rol | Nombre | Responsabilidad IA |
|-----|--------|-------------------|
| **Líder IA/Datos** | Derky Sánchez | Modelos, datasets, pipeline, AR máscaras, fraude, docs |
| **Líder App** | Yostin Ruiz | Flutter, cámara, offline, AR móvil, notificaciones, Play Console |
| **Líder Backend** | Santiago Ríos | FastAPI, PostgreSQL, auth, sync, panel, deploy, cliente |
| **Docente** | Richard Armijos | Programación Móvil (valida app Flutter) |
| **Docente IA** | Milton Palacios | Inteligencia Artificial (valida modelo, métricas, ética) |
| **Docente Minería** | Byron Acaro | Minería de Datos (valida fraude, análisis histórico) |

---

**Última actualización:** 30 Nov 2026  
**Versión:** 1.1  
**Estado:** ✅ Decisiones críticas confirmadas | 🚀 Listo para Sprint 1 (procesar datasets + infra + etiquetado piloto)