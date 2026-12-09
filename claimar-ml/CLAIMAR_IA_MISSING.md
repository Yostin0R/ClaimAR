# ClaimAR — Análisis de Brechas (Qué Falta para Entrenar el Modelo IA)

> **Documento vivo** — Se actualiza conforme se consiguen datos, toman decisiones y avanzan los hitos
> **Última actualización:** 02 Dic 2026 | **Versión:** 1.1

---

## 1. Resumen de Decisiones Tomadas (30 Nov 2026)

| Decisión | Valor | Estado |
|----------|-------|--------|
| **Variable objetivo** | **D: Completa** — Severidad + Costo Estimado + Tiempo Estimado + Sugerencia Cobertura | ✅ Confirmada |
| **Granularidad** | **Por Parte + Operación** — Desglose: repuesto, mano de obra, pintura, alineación por cada una de las 9 partes | ✅ Confirmada |
| **Enfoque modelado** | **Híbrido Rules + ML (Two-Stage Ligero)** — Rules base determinista + XGBoost residual | ✅ **CONFIRMADO** |
| **Datos costos/tiempos** | **3 datasets reales disponibles** — `prices_dataset.csv`, `repair_orders.csv`, MechanicDB | ✅ **DESCUBIERTOS** |
| **Almacenamiento datasets** | Disponible, escalable | ✅ Confirmado |
| **GPU entrenamiento** | Colab Pro / RunPod (escalable a nube: GCP/AWS/RunPod/Vast) | ✅ **CONFIRMADO** |
| **Q2 Modelos 3D** | **Escalable** — Genéricos 8-12 MVP + arquitectura para específicos marca/modelo/año | ✅ **CONFIRMADO** |
| **Q3 IA Hybrid** | **Híbrido** — Detector on-device (TFLite) + Clasificador/Anomalías/Cobertura server | ✅ **CONFIRMADO** |
| **Q12 Datasets** | **Mixto** — Kaggle + COCO + Blender Renders | ✅ **CONFIRMADO** |
| **NEW-3 Cobertura** | **Reglas + LLM** — Motor reglas determinista + LLM explicación natural | ✅ **CONFIRMADO** |

---

## 2. Datasets que FALTAN (Gap Analysis Crítico)

### 2.1 Prioridad ALTA — Bloquean el Entrenamiento

| Dataset | Descripción | Uso en Pipeline | Estado | Acción Requerida |
|---------|-------------|-----------------|--------|------------------|
| **Daños etiquetados por parte + severidad** | Imágenes con bounding boxes/segmentación de las 9 partes + etiqueta severidad (leve/moderado/grave/total) por parte | **Detector Partes (YOLO)** + **Clasificador Severidad** | ❌ No existe | 1. Etiquetar subset VehicleMex (7,712 imgs) con CVAT/LabelStudio<br>2. Complementar con Kaggle Car Damage + COCO adaptado<br>3. Generar renders Blender controlados (ver §2.3) |
| **Costos de reparación por parte + operación** | Tabla: `parte × operación (repuesto/mano_obra/pintura/alineación) → costo USD` | **Regressor Costos** (target: `estimated_repair_cost`) | 🟡 **Parcialmente cubierto** | **✅ DISPONIBLE:** `prices_dataset.csv` (precios repuestos 5 modelos × 7 años × 3 talleres × ~20 partes)<br>**✅ DISPONIBLE:** `repair_orders.csv` (parts_fee, labor_fee, total_fee por orden real)<br>**✅ DISPONIBLE:** MechanicDB (replacement_parts con costos USD, cost_metadata.json)<br>**Pendiente:** Mapear partes ClaimAR (9 genéricas) ↔ partes datasets + completar operaciones (pintura, alineación) |
| **Tiempos de reparación por parte + operación** | Tabla: `parte × operación → horas/hombre` | **Regressor Tiempos** (target: `estimated_repair_time`) | 🟡 **Parcialmente cubierto** | **✅ DISPONIBLE:** `repair_orders.csv` (process_hours por orden real, fault_type, fault_level)<br>**✅ DISPONIBLE:** MechanicDB (diagnostic_fixes con labor_hours, difficulty_level)<br>**Pendiente:** Desagregar process_hours por parte/operación + mapear fault_type → partes ClaimAR |
| **Pólizas + Coberturas + Exclusiones** | JSON por póliza: `covered_types[]`, `exclusions[]`, `plan` (todo_riesgo/basico), `deducible`, `limite_cobertura` | **Sugerencia Cobertura** (reglas + modelo texto) | ❌ No existe | 1. Generar datos sintéticos realistas basados en pólizas ecuatorianas típicas<br>2. 50-100 pólizas variadas para entrenar/validar |

### 2.2 Prioridad MEDIA — Mejoran Calidad / Validación

| Dataset | Descripción | Uso | Estado | Acción |
|---------|-------------|-----|--------|--------|
| **Historial siniestros por vehículo** | `vehicle_id → [{parte, severidad, fecha, costo, taller}]` | **Detector Anomalías: daños previos** | ❌ No existe | Generar sintético (10k-50k vehículos con historial aleatorio realista) |
| **Fotos 7 ángulos reales (casos completos)** | 7 fotos por caso con ángulos correctos + metadatos EXIF/GPS/timestamp | **Validación pipeline completo** + **Test set real** | ❌ No existe | Coordinar con taller convenio / chatarrería para sesión fotos controladas (target: 100-200 casos) |
| **Relatos de siniestro (texto) + partes dañadas reales** | Texto libre del asegurado/inspector + partes reales dañadas | **Modelo texto → sugerencia cobertura** (coherencia relato-fotos) | ❌ No existe | Generar sintético con plantillas + variaciones (LLM para diversidad) |
| **Casos de fraude etiquetados** | Casos con flags: `foto_repetida`, `gps_sospechoso`, `danio_previo` (ground truth) | **Entrenar/validar detector anomalías** | ❌ No existe | Generar sintético: inyectar duplicados (pHash), GPS aleatorios, historial previo |

### 2.3 Prioridad BAJA — Extensión Post-Semestre

| Dataset | Descripción | Uso | Nota |
|---------|-------------|-----|------|
| Modelos 3D específicos marca/modelo/año | Cientos de `.glb` con partes nombradas | AR Web/Móvil realista | Q2 pendiente: MVP usa 9-10 genéricos |
| Datos telemática / telemetría | Acelerómetro, GPS continuo, CAN bus | Reconstrucción accidente | Fuera de alcance |
| Imágenes daño interno / motor / chasis | Partes no visibles en 7 ángulos | Severidad oculta | Solo si hay acceso a talleres especializados |

---

## 3. Documentos / Archivos que FALTAN

### 3.1 Especificaciones Técnicas (Para Desarrollo)

| Documento | Qué Define | Estado | Responsable | Deadline |
|-----------|------------|--------|-------------|----------|
| **Esquema BD: Tabla `repair_costs`** | Estructura costos por parte/operación/año/marca | ❌ No existe | Derky + Santiago | Sem 6 |
| **Esquema BD: Tabla `repair_times`** | Estructura tiempos por parte/operación | ❌ No existe | Derky + Santiago | Sem 6 |
| **Esquema BD: Tabla `policies_detail`** | Coberturas, exclusiones, deducibles, límites | ❌ No existe | Santiago | Sem 6 |
| **API Spec: `/ia/estimar-costos-tiempos`** | Request/Response para predicción costos/tiempos | ❌ No existe | Derky + Santiago | Sem 8 |
| **API Spec: `/ia/sugerir-cobertura`** | Request/Response sugerencia cobertura | ❌ No existe | Derky + Santiago | Sem 8 |
| **Formato exportación modelo (ONNX/TFLite)** | Para deployment on-device (detector partes) | ❌ No existe | Derky | Sem 8 |
| **Configuración MLflow/DVC** | Tracking experimentos, versionado datos/modelos | ❌ No existe | Derky | Sem 6 |

### 3.2 Documentos Académicos (Entregables Calificables)

| Documento | Materia | Estado | Deadline |
|-----------|---------|--------|----------|
| **Código Ético IA Vehicular** | Inteligencia Artificial (Milton Palacios) | ❌ No existe | Sem 10 |
| **Matriz de Confusión + Métricas (F1, Precision, Recall por clase)** | Inteligencia Artificial | ❌ No existe | Sem 10 |
| **Notebook Documentado: Análisis Fraude Vehicular** | Minería de Datos (Byron Acaro) | ❌ No existe | Sem 10 |
| **Reporte Resultados: Clustering / Random Forest / SVM fraude** | Minería de Datos | ❌ No existe | Sem 10 |
| **Implementación Cola Prioridad Severidad + Hash Fotos** | Estructura de Datos (Charlie Cardenas) | ❌ No existe | Sem 10 |
| **Topología Segura Red + Configuración AAA/ACL/VPN** | Gestión y Seguridad en Redes (Juan Sanmartin) | ❌ No existe | Sem 10 |

### 3.3 Archivos de Datos (Para Generar/Recolectar)

| Archivo | Formato | Tamaño Estimado | Generador | Deadline |
|---------|---------|-----------------|-----------|----------|
| `damage_labels_partes.csv` | CSV (image_path, part_code, bbox, severity, confidence) | ~50k rows | Derky (etiquetado + sintético) | Sem 7 |
| `repair_costs_reference.csv` | CSV (part_code, operation, brand, model, year, cost_usd) | ~5k rows | Derky (sintético + referencias) | Sem 7 |
| `repair_times_reference.csv` | CSV (part_code, operation, hours) | ~5k rows | Derky (sintético + referencias) | Sem 7 |
| `policies_synthetic.json` | JSON (100 pólizas con coberturas/exclusiones) | 100 objs | Derky (sintético) | Sem 7 |
| `vehicle_history_synthetic.parquet` | Parquet (vehicle_id, parte, severity, date, cost) | ~500k rows | Derky (sintético) | Sem 8 |
| `fraude_test_set.csv` | CSV (case_id, fraud_type, ground_truth) | ~1k rows | Derky (sintético inyectado) | Sem 9 |

---

## 4. Decisiones — **TODAS CONFIRMADAS (30 Nov 2026)**

| ID | Decisión | Impacto | Opciones | **DECIDIDO** | Deadline |
|----|----------|---------|----------|--------------|----------|
| **Q2** | Modelos 3D AR: Escalables (Genérico → Específico) | Define assets AR, storage, pipeline 3D, versionado | Genéricos (8-12) / Específicos / Híbrido | **✅ Escalable: empezar genéricos 8-12, arquitectura preparada para específicos por marca/modelo/año** | Sem 5 |
| **Q3** | IA On-Device vs Server | Define arquitectura, latencia, modelo detector | Híbrido / Todo On-Device / Todo Server | **✅ Híbrido CONFIRMADO** (Detector on-device TFLite + Clasificador/Anomalías/Cobertura server) | Sem 5 |
| **Q12** | Datasets IA | Define estrategia datos entrenamiento | Mixto / Solo Públicos / Solo Renders / Solo Reales | **✅ Mixto CONFIRMADO** (Kaggle + COCO + Blender Renders) | Sem 5 |
| **NEW-1** | **Enfoque Modelado Costos/Tiempos** | Define arquitectura ML, features, validación | Regresión directa / Two-stage / Multi-task / Híbrido Rules+ML | **✅ Híbrido Rules+ML CONFIRMADO** (ver §5) | Sem 5 |
| **NEW-2** | **Granularidad Parte × Operación: 4 ops fijas** | Define schema BD, features, target | Fijas (repuesto, MO, pintura, alineación) / Variables por parte | **✅ 4 ops fijas CONFIRMADO** | Sem 5 |
| **NEW-3** | **Target Sugerencia Cobertura: Reglas + LLM** | Define complejidad, datos necesarios | Clasificador (3 clases) / Motor reglas + LLM explicación | **✅ Reglas + LLM CONFIRMADO** | Sem 6 |
| **NEW-4** | **GPU Entrenamiento: Escalable a nube** | Define timeline, presupuesto, reproducibilidad | Local (RTX 3090/4090) / Colab Pro / Cloud GPU | **✅ Colab Pro/RunPod → Cloud escalable CONFIRMADO** | Sem 5 |

---

## 5. Análisis: Enfoque Recomendado para Modelado Costos/Tiempos (NEW-1)

### Contexto (Actualizado 30 Nov 2026)
- **Granularidad:** Parte × 4 Operaciones (repuesto, mano_obra, pintura, alineación) = 36 targets por caso
- **Datos reales:** **✅ DISPONIBLES** — `prices_dataset.csv` (precios repuestos), `repair_orders.csv` (costos/tiempos reales), MechanicDB (procedimientos estandarizados)
- **Datos sintéticos:** Generables con reglas + ruido para complementar gaps
- **Restricción:** Semana 8-10 para modelo funcional

### Comparativa de Enfoques

| Criterio | **Regresión Directa (XGBoost/LGBM)** | **Two-Stage (Clasif Severidad → Regressor)** | **Multi-Task NN** | **Híbrido Rules + ML (Recomendado)** |
|----------|--------------------------------------|---------------------------------------------|-------------------|--------------------------------------|
| **Datos necesarios** | Medio (features + targets) | Alto (etiquetas severidad + targets) | Muy Alto | Bajo (rules base + ML residual) |
| **Interpretabilidad** | Alta (SHAP, feature importance) | Media | Baja | **Muy Alta** (rules transparentes) |
| **Manejo datos sintéticos** | Bueno | Bueno (si severidad correcta) | Requiere mucho dato | **Excelente** (rules = prior fuerte) |
| **Extensibilidad** | Buena | Media | Buena | **Muy Buena** (actualizar rules) |
| **Tiempo implementación** | **Rápido (1-2 sem)** | Medio (2-3 sem) | Lento (3-4 sem) | **Rápido (1-2 sem)** |
| **Riesgo cascada error** | No | Sí (error severidad → error costo) | No | No |
| **Auditoría aseguradora** | Media | Media | Baja | **Alta** (rules = lógica negocio) |

### Recomendación: **Híbrido Rules + ML (Two-Stage Ligero)**

```
┌─────────────────────────────────────────────────────────────────┐
│                    PIPELINE COSTOS / TIEMPOS                    │
├─────────────────────────────────────────────────────────────────┤
│  INPUT: partes_dañadas[], severidad_por_parte[], vehicle_info  │
│                            │                                    │
│                            ▼                                    │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  STAGE 1: REGLAS BASE (Motor Determinista)              │   │
│  │  • Tabla referencia: parte × operación → costo_base     │   │
│  │  • Factor severidad: leve×0.3, mod×0.6, grave×1.0, total×1.5│   │
│  │  • Factor vehículo: marca/modelo/año → multiplicador    │   │
│  │  • Factor región: taller → ajuste mano de obra          │   │
│  │  Output: costo_base_parte_op, tiempo_base_parte_op      │   │
│  └─────────────────────────────────────────────────────────┘   │
│                            │                                    │
│                            ▼                                    │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  STAGE 2: ML RESIDUAL (XGBoost/LightGBM)                │   │
│  │  Features: salida Stage 1 + features contextuales       │   │
│  │  Target: residual = costo_real - costo_base             │   │
│  │  Aprende: interacciones complejas, outliers, patrones   │   │
│  └─────────────────────────────────────────────────────────┘   │
│                            │                                    │
│                            ▼                                    │
│  OUTPUT: costo_final = costo_base + residual_ML               │
│          tiempo_final = tiempo_base + residual_ML             │
└─────────────────────────────────────────────────────────────────┘
```

**Ventajas clave para ClaimAR:**
1. **Funciona desde día 1** con solo tablas de referencia (rules)
2. **Explicable al ajustador**: "Costo base = $X por regla Y, ajuste ML = $Z por factor W"
3. **Mejora progresivamente** a medida que llegan datos reales (re-entrenar solo Stage 2)
4. **Cumple regulación**: Reglas deterministas = auditoría trazable
5. **Bajo riesgo**: Si ML falla, rules siguen funcionando

### Implementación Práctica (Semanas 6-10)

| Semana | Actividad | Entregable |
|--------|-----------|------------|
| 6 | Definir tablas referencia (costos_base, tiempos_base) + factors | `repair_costs_reference.csv`, `repair_times_reference.csv` |
| 7 | Implementar Stage 1 (Rules Engine) + tests unitarios | `cost_engine.py` (determinista, 100% testeable) |
| 8 | Generar dataset sintético residuals (rules + ruido realista) | `residuals_train.parquet` (10k-50k samples) |
| 9 | Entrenar Stage 2 (XGBoost residual) + validación cruzada | Modelo `residual_model.pkl` + métricas |
| 10 | Integrar en API `/ia/estimar-costos-tiempos` + deploy staging | Endpoint funcional + docs OpenAPI |

---

## 6. Próximas Acciones Inmediatas (Esta Semana)

| Acción | Responsable | Dependencia | Estado |
|--------|-------------|-------------|--------|
| **Confirmar Q2, Q3, Q12** | Equipo (Derky lead) | Ninguna | ⏳ Pendiente |
| **Decidir NEW-1 (Enfoque modelado)** | Derky + Santiago | Q3 confirmado | ⏳ Pendiente |
| **Definir NEW-2, NEW-3, NEW-4** | Derky | NEW-1 decidido | ⏳ Pendiente |
| **Configurar GPU/entorno ML** | Derky | NEW-4 | ⏳ Pendiente |
| **Crear `repair_costs_reference.csv` v0.1** | Derky | NEW-2 | ⏳ Pendiente |
| **Crear `repair_times_reference.csv` v0.1** | Derky | NEW-2 | ⏳ Pendiente |
| **Setup MLflow + DVC en repo `claimar-ml`** | Derky | GPU lista | ⏳ Pendiente |
| **Etiquetar subset VehicleMex (500-1000 imgs)** | Derky + ayudantes | Herramienta etiquetado (CVAT) | ⏳ Pendiente |

---

## 7. Métricas de Éxito para Validar Brechas

| Brecha | Métrica Cierre | Target Semana 10 |
|--------|----------------|------------------|
| Daños etiquetados | Imágenes con labels parte+severidad | ≥ 5,000 (train) + 1,000 (val) + 500 (test) |
| Costos referencia | Cobertura 9 partes × 4 ops × 10 marcas | ≥ 360 entradas base |
| Tiempos referencia | Cobertura 9 partes × 4 ops | ≥ 36 entradas base |
| Pólizas sintéticas | Pólizas variadas con coberturas/exclusiones | ≥ 50 pólizas |
| Modelo costos (Stage 1) | MAE vs datos sintéticos test | < 15% error relativo |
| Modelo costos (Stage 2) | MAE residual vs test | < 10% error residual |
| Detector partes (YOLO) | mAP@0.5 partes | > 0.80 |
| Clasificador severidad | F1-score 4 clases | > 0.75 |
| Detector anomalías | Precision/Recall fraud_flags | > 0.70 / > 0.60 |

---

### Estado de implementación del detector de partes

`POST /ia/detectar-partes` ya tiene una implementación FastAPI interna en
`claimar-ml`, contrato OpenAPI y 31 pruebas enfocadas aprobadas localmente.
Esto cierra la brecha de implementación del endpoint, pero no las brechas de
datos ni de validación operacional: el checkpoint sigue sin distribución
reproducible, faltan fotos reales autorizadas y mediciones de latencia en el
hardware objetivo. El detector no predice daño, severidad ni cobertura.

**Nota:** Este documento se actualiza semanalmente en las reuniones de equipo. Cada brecha cerrada se mueve a `CLAIMAR_IA_PROGRESS.md`.