# ClaimAR — Seguimiento de Progreso IA / Datos

> **Documento vivo** — Actualizado en cada hito / reunión semanal
> **Última actualización:** 30 Nov 2026 | **Versión:** 1.0
> **Semana actual:** 0 (Pre-Sprint / Planificación)

---

## 1. Resumen Ejecutivo de Progreso

| Área | Estado General | % Completado | Próximo Hito |
|------|----------------|--------------|--------------|
| **Definición Problema + Objetivos** | ✅ Completo | 100% | — |
| **Análisis Dataset Existente (VehicleMex)** | ✅ Completo | 100% | — |
| **Análisis Datasets Costos/Tiempos NUEVOS** | ✅ Completo | 100% | — |
| **Documento Contexto (`CLAIMAR_IA_CONTEXT.md`)** | ✅ Completo | 100% | — |
| **Análisis Brechas (`CLAIMAR_IA_MISSING.md`)** | ✅ Completo | 100% | — |
| **Decisiones Críticas (Q2, Q3, Q12, NEW-1 a NEW-4)** | ✅ Completado | 100% | — |
| **Setup Infraestructura ML (GPU, MLflow, DVC)** | ⏳ Pendiente | 0% | **Sem 5** |
| **Generación Datos Sintéticos Base** | 🟡 Parcial (datos reales disponibles) | 40% | **Sem 6-7** |
| **Etiquetado Datos Reales (VehicleMex subset)** | ⏳ Pendiente | 0% | **Sem 6-7** |
| **Entrenamiento Baseline Modelos** | 🟡 En progreso (Colab) | 60% | **Sem 1** (adelantado) |
| **API IA Funcional (`/ia/detectar-partes`)** | ✅ Completado | 100% | — |
| **API IA Funcional (`/ia/clasificar`, `/ia/estimar-costos-tiempos`)** | ⏳ Pendiente | 0% | **Sem 8-9** |
| **Integración App + Panel + Pruebas** | ⏳ Pendiente | 0% | **Sem 14-15** |

---

## 2. Hitos Completados (Done)

| Fecha | Hito | Entregable | Responsable | Evidencia |
|-------|------|------------|-------------|-----------|
| 30 Nov 2026 | Análisis especificación completa | `CLAIMAR_PROJECT_SPEC.md` leído y comprendido | Derky | Contexto cargado |
| 30 Nov 2026 | Análisis perfil proyecto UIDE | `PERFIL_CLAIMAR_VEHICULOS.md` leído | Derky | Contexto cargado |
| 30 Nov 2026 | Análisis SRS IEEE 830 | `GA-2.1_GrupoN_Requisitos.md` leído | Derky | Contexto cargado |
| 30 Nov 2026 | Análisis dataset VehicleMex | 7,712 registros, 3 clases, 14 subclases, splits | Derky | `CLAIMAR_IA_CONTEXT.md` §2 |
| 30 Nov 2026 | **Análisis datasets costos/tiempos NUEVOS** | **3 datasets clave identificados y analizados** | Derky | Ver abajo |
| 30 Nov 2026 | Definición variables objetivo | Severidad + Costo + Tiempo + Cobertura (Granularidad Parte×Operación) | Derky + Equipo | `CLAIMAR_IA_CONTEXT.md` §7, `CLAIMAR_IA_MISSING.md` §1 |
| 30 Nov 2026 | Documento contexto general | `CLAIMAR_IA_CONTEXT.md` (15 secciones) | Derky | Archivo creado |
| 30 Nov 2026 | Documento brechas/faltantes | `CLAIMAR_IA_MISSING.md` (7 secciones + análisis modelado) | Derky | Archivo creado |
| 30 Nov 2026 | Recomendación enfoque modelado | Híbrido Rules + ML (Two-Stage Ligero) documentado | Derky | `CLAIMAR_IA_MISSING.md` §5 |
| 02 Dic 2026 | **Implementar servicio backend `/ia/detectar-partes`** | FastAPI endpoint + tests + OpenAPI contract | Derky | `claimar_ml/api.py`, `tests/test_api.py`, `claimar-api/docs/openapi.yaml` |

**Estado de entrega del detector:** implementación FastAPI y contrato alineados
localmente; 31 pruebas enfocadas pasan y Redocly valida el OpenAPI con dos
advertencias preexistentes. No se registra como desplegado ni integrado con la
API principal/Flutter. Siguen pendientes el versionado reproducible del
checkpoint, fotos reales autorizadas y medición de latencia en hardware objetivo.

### 📊 Datasets Costos/Tiempos Descubiertos (30 Nov 2026)

| Dataset | Archivo | Tamaño | Contenido Clave | Valor para ClaimAR |
|---------|---------|--------|-----------------|-------------------|
| **Parts Prices** | `prices_dataset.csv` | ~632 rows | 5 modelos (Camry, Elantra, Sonata, Accent, Tahoe) × 7 años (2018-2024) × 3 talleres × ~20 partes (boot, hood, doors, fenders, bumpers, headlights, lights) | **Precios repuestos reales USD** — Base para Rules Engine Stage 1 |
| **Repair Orders** | `repair_orders.csv` | 18.6 MB (~1000+ rows) | Órdenes reales: process_hours, fault_type (9 tipos), fault_level (3), car_brand/model/age, technician_level, labor_fee, parts_fee, total_fee, parts_wait_hours, is_rework, satisfaction | **Costos/tiempos reales por reparación** — Target directo para regresión + features ricas |
| **MechanicDB** | (HuggingFace/Kaggle) | 90 DTCs, 326 fixes, 449 parts | OBD-II codes → repair procedures (difficulty, parts_cost_range, labor_hours, step-by-step), replacement_parts con URLs catálogo | **Procedimientos estandarizados** — Mapear fault_type → partes + operaciones + tiempos/costos de referencia |

---

## 3. En Progreso (In Progress) — Semana Actual

| Tarea | Responsable | Inicio | Avance | Bloqueadores | Próximo Paso |
|-------|-------------|--------|--------|--------------|--------------|
| **Entrenar YOLOv8n-seg baseline (Colab) — detector 9 partes ClaimAR** | Derky | 2 Dic | 60% | — | Completar evaluación test + revisión visual + exportar TFLite |
| **Confirmar decisiones pendientes (Q2, Q3, Q12, NEW-1 a NEW-4)** | Derky (lead) + Equipo | 30 Nov | 0% | Reunión equipo | Programar reunión 15 min esta semana |
| **Definir enfoque modelado costos/tiempos (NEW-1)** | Derky | 30 Nov | 80% (recomendación escrita) | Decisión equipo | Presentar recomendación en reunión |
| **Setup entorno ML local / cloud** | Derky | — | 0% | GPU no confirmada | Verificar disponibilidad RTX / Colab / RunPod |
| **Instalar/Configurar CVAT o LabelStudio para etiquetado** | Derky | — | 0% | Docker / Server | Desplegar local o usar CVAT.ai gratuito |

---

## 4. Pendientes Priorizados (Backlog Ordenado)

### 4.1 Sprint 1 (Semanas 1-5) — Fundación

| Prioridad | Tarea | Responsable | Dependencia | Estimación | Sprint Target |
|-----------|-------|-------------|-------------|------------|---------------|
| **P0** | Reunión equipo: confirmar Q2, Q3, Q12, NEW-1, NEW-2, NEW-3, NEW-4 | Todos | — | 1 h | Sem 1 |
| **P0** | Definir GPU/entorno: Local (RTX) vs Colab Pro vs RunPod vs Vast.ai | Derky | NEW-4 | 2 h | Sem 1 |
| **P0** | Crear repo `claimar-ml` + setup MLflow + DVC + .gitignore | Derky | GPU lista | 4 h | Sem 1 |
| **P0** | Desplegar CVAT/LabelStudio (Docker local o cloud) | Derky | Repo listo | 2 h | Sem 1 |
| **P0** | **Procesar `prices_dataset.csv` → `repair_costs_reference.csv` v0.1** | Derky | NEW-2 | 4 h | Sem 1 |
| **P0** | **Procesar `repair_orders.csv` + MechanicDB → `repair_times_reference.csv` v0.1** | Derky | NEW-2 | 6 h | Sem 1 |
| **P0** | **Mapeo partes ClaimAR (9 genéricas) ↔ partes Roboflow (18 clases) + VehicleMex** | Derky | Datasets listos | 4 h | Sem 1 |
| **P0** | **Mapeo fault_type (9 tipos) ↔ partes ClaimAR + severidad (leve/moderado/grave)** | Derky | repair_orders.csv | 4 h | Sem 1 |
| **P1** | Generar `policies_synthetic.json` v0.1 (50 pólizas) | Derky | Q12 | 4 h | Sem 2 |
| **P1** | **Descargar + preparar Kaggle Car Damage Dataset** (YOLO-seg) | Derky | Q12 | 4 h | Sem 2 |
| **P1** | **Generar Renders 3D Blender** (edge cases: iluminación, oclusiones, ángulos) | Derky | Q12, Modelos 3D | 8 h | Sem 2-3 |
| **P1** | Etiquetar 500-1000 imgs VehicleMex (partes + severidad) | Derky + ayudantes | CVAT listo | 16-24 h | Sem 3-4 |
| **P1** | **Coordinar fotos reales taller convenio** (test set + domain adaptation) | Derky | Taller | 4 h + coordinación | Sem 3 |
| **P1** | **✅ Entrenar YOLOv8n-seg baseline (detector 9 partes) — Roboflow Car Parts Seg** | Derky | Labels listos | 8 h + GPU | **Sem 1 (completado en Colab)** |
| **P1** | Entrenar EfficientNet-B0 baseline (clasificador severidad) | Derky | Labels listos | 8 h + GPU | Sem 4 |
| **P1** | **Fine-tune detector: Roboflow + Kaggle + Blender** (freeze=10) | Derky | Datasets listos | 8 h + GPU | Sem 4-5 |
| **P1** | **Exportar TFLite + validar latencia móvil (<150ms)** | Derky | best.pt + mAP>0.80 | 2 h | Sem 2 |
| **P1** | **Generar datos sintéticos fraude** (pHash, GPS, daños previos) | Derky | — | 8 h | Sem 3 |
| **P2** | **Pre-training COCO vehicle backbone** | Derky | COCO descargado | 4 h + GPU | Sem 3 |

### 4.2 Sprint 2 (Semanas 6-10) — Modelo Funcional + API

| Prioridad | Tarea | Responsable | Dependencia | Estimación | Sprint Target |
|-----------|-------|-------------|-------------|------------|---------------|
| **P0** | **✅ API `/ia/detectar-partes` (detector partes YOLOv8-seg)** | **Derky** | **Modelo partes entrenado** | **16 h** | **Sem 1 (completado)** |
| **P0** | Implementar Stage 1 Rules Engine (costos/tiempos base) **con datos reales** | Derky | Tablas referencia (ya procesadas Sprint 1) | 12 h | Sem 6 |
| **P0** | Generar dataset residuals **mezclado** (datos reales repair_orders + sintético) | Derky | Stage 1 listo | 6 h | Sem 7 |
| **P0** | Entrenar Stage 2 XGBoost (residual costos + tiempos) | Derky | Dataset residuals | 8 h + GPU | Sem 8 |
| **P0** | API `/ia/clasificar` (detector + clasificador + agregador) | Derky + Santiago | Modelos baseline | 16 h | Sem 8 |
| **P0** | API `/ia/estimar-costos-tiempos` (Rules + ML) | Derky + Santiago | Stage 1+2 listos | 12 h | Sem 9 |
| **P0** | API `/ia/sugerir-cobertura` (Reglas + LLM explicación) | Derky + Santiago | Policies sintéticas | 12 h | Sem 9 |
| **P1** | Detector anomalías: pHash duplicados (FAISS index) | Derky | Fotos subidas | 8 h | Sem 9 |
| **P1** | Detector anomalías: GPS sospechoso + daños previos | Derky | Historial sintético | 8 h | Sem 10 |
| **P1** | Validación integrada: App → API → Panel (casos reales) | Todos | APIs listas | 16 h | Sem 10 |

### 4.3 Sprint 3 (Semanas 11-15) — AR + Panel + Fraude + Pruebas

| Prioridad | Tarea | Responsable | Dependencia | Estimación | Sprint Target |
|-----------|-------|-------------|-------------|------------|---------------|
| **P0** | AR Móvil: máscaras tiempo real (usa salida IA partes+severidad) | Yostin + Derky | API `/ia/clasificar` | 24 h | Sem 11-12 |
| **P0** | Panel Ajustador: tabla casos + gauge severidad + flags fraude | Santiago | APIs listas | 24 h | Sem 13 |
| **P0** | Web Dashboard: `<model-viewer>` AR partes + gauge + galería | Yostin | Modelos 3D (Q2) | 16 h | Sem 12 |
| **P1** | Fraude IA: alertas integradas en panel + notificaciones | Derky | Detector anomalías | 12 h | Sem 14 |
| **P1** | Informe PDF (Backend WeasyPrint + Flutter printing) | Santiago + Yostin | Datos caso completos | 12 h | Sem 15 |
| **P1** | Pruebas integradas E2E + optimización + seguridad | Todos | Todo funcional | 24 h | Sem 15 |
| **P1** | Documentación técnica + defensa (50+ páginas) | Todos | — | 24 h | Sem 15 |

### 4.4 Semana 16 — Entrega Final

| Prioridad | Tarea | Responsable | Estado |
|-----------|-------|-------------|--------|
| **P0** | App firmada (AAB) → Play Console Prueba Interna | Yostin | ⏳ |
| **P0** | API + Panel → Producción (VPS Docker) | Santiago | ⏳ |
| **P0** | Demo en vivo completa (notif → GPS → 7 fotos → AR → IA → offline → sync → panel → PDF) | Todos | ⏳ |
| **P0** | Informe técnico + Defensa | Todos | ⏳ |

---

## 5. Métricas de Seguimiento (KPIs Semanales)

| Semana | Imgs Etiquetadas | Modelos Entrenados | APIs Funcionales | Casos Test E2E | Bugs Críticos | Notas |
|--------|------------------|--------------------|------------------|----------------|---------------|-------|
| 1 | 0 | 1 (YOLOv8n-seg) | 1 (`/ia/detectar-partes`) | 0 | — | Setup + Decisiones + API partes |
| 2 | 0 | 0 | 0 | 0 | — | Datos sintéticos v0.1 |
| 3 | 200 | 0 | 0 | 0 | — | Etiquetado inicia |
| 4 | 800 | 2 (YOLO, EffNet) | 0 | 0 | — | Baseline models |
| 5 | 1000 | 2 | 0 | 0 | — | Validación baseline |
| 6 | 1000 | 2 | 0 | 0 | — | Rules Engine |
| 7 | 1000 | 2 | 0 | 0 | — | Dataset residuals |
| 8 | 1000 | 3 (+XGBoost) | 1 (`/ia/clasificar`) | 5 | — | API clasificar |
| 9 | 1000 | 3 | 2 (`+estimar-costos`) | 10 | — | API costos |
| 10 | 1000 | 3 | 3 (`+cobertura`) | 20 | — | **Entrega Fase II** |
| 11 | 1000 | 3 | 3 | 30 | — | AR Móvil |
| 12 | 1000 | 3 | 3 | 40 | — | Web Dashboard |
| 13 | 1000 | 3 | 3 | 50 | — | Panel Ajustador |
| 14 | 1000 | 3 | 3 | 60 | — | Fraude + Alertas |
| 15 | 1000 | 3 | 3 | 70 | — | PDF + Pruebas |
| 16 | 1000 | 3 | 3 | 100 | 0 | **Entrega Final** |

---

## 6. Riesgos Actuales y Mitigación

| Riesgo | Probabilidad | Impacto | Estado | Mitigación Activa |
|--------|--------------|---------|--------|-------------------|
| **Sin GPU dedicada** | Media | Alto | ⚠️ Abierto | Evaluar Colab Pro ($10/mes) / RunPod ($0.2-0.5/h) / Vast.ai; fallback: modelos más pequeños (YOLOv8n, MobileNetV3) |
| **Etiquetado manual lento** | Alta | Medio | ⚠️ Abierto | 1) Priorizar 500 imgs clave (balanceadas) 2) Usar pseudo-labeling: YOLOv8 preentrenado → inferencia → corrección humana 3) Reclutar 1-2 ayudantes |
| **Datos costos/tiempos no llegan** | **Baja** | Alto | ✅ **Mitigado** | **✅ RESUELTO:** 3 datasets reales disponibles (`prices_dataset.csv`, `repair_orders.csv`, MechanicDB) cubren precios repuestos, costos/tiempos reparación real, procedimientos estandarizados |
| **Decisiones Q2/Q3/Q12 tardías** | Media | Alto | ⚠️ Abierto | **Reunión fija esta semana** (30 min); si no hay consenso, Derky decide con criterio MVP |
| **Integración App-API falla** | Media | Alto | 🟢 Bajo control | Contrato OpenAPI definido temprano; mock server (Prism) desde Semana 1 |
| **AR falla en teléfonos sin ARCore** | Media | Medio | 🟢 Planificado | Fallback: editor táctil máscaras sobre foto (ya en spec) |
| **Tiempo insuficiente (Sem 16)** | Alta | Alto | 🟢 Priorización | **MVP estricto**: 1) Registro 7 ángulos+GPS+offline 2) IA 4 clases 3) Sync+Panel 4) PDF. AR/Fraude avanzado = post-semestre |
| **Mapeo partes ClaimAR ↔ datasets incompleto** | Media | Medio | ⚠️ Abierto | Sprint 1: mapeo explícito 9 partes genéricas ↔ ~20 partes datasets + fault_type 9 tipos ↔ partes + severidad |

---

## 7. Decisiones Registradas (Log)

| Fecha | Decisión | Contexto | Alternativas Consideradas | Decidido Por |
|-------|----------|----------|---------------------------|--------------|
| 30 Nov 2026 | Variable objetivo = D (Completa: Severidad + Costo + Tiempo + Cobertura) | Req. especificación + entrevista equipo | A (Solo severidad), B (Severidad+Costo), C (Severidad+Tiempo) | Equipo (Derky lead) |
| 30 Nov 2026 | Granularidad = Parte × Operación (4 ops: repuesto, MO, pintura, alineación) | Necesidad ajustador de desglose detallado | Por Caso global, Por Parte sola | Equipo (Derky lead) |
| 30 Nov 2026 | Enfoque modelado = Híbrido Rules + ML (Two-Stage Ligero) — **CONFIRMADO** | Sin datos reales, necesidad explicabilidad, auditoría | Regresión directa, Two-Stage puro, Multi-task NN | Equipo |
| 30 Nov 2026 | Datos costos/tiempos = Sintéticos v0.1 + referencias públicas | No hay acceso a catálogos aseguradora/talleres aún | Esperar datos reales, Solo reglas, Solo ML | Equipo (Derky lead) |
| **30 Nov 2026** | **¡DESCUBIERTO: 3 datasets reales costos/tiempos!** | Búsqueda archivos locales | — | Derky |
| **30 Nov 2026** | **Cambio estrategia: Datos reales → Rules Engine v0.1 con datos reales** | `prices_dataset.csv` + `repair_orders.csv` + MechanicDB disponibles | Solo sintético, Solo reglas, Solo ML | Derky (ejecutivo) |
| **30 Nov 2026** | **Q2: Modelos 3D Escalables** | Iniciar genéricos (8-12), arquitectura preparada para específicos marca/modelo/año | Solo genéricos / Solo específicos | Equipo |
| **30 Nov 2026** | **Q3: IA Híbrido CONFIRMADO** | Detector partes on-device (TFLite) + Clasificador/Anomalías/Cobertura server-side | Todo on-device / Todo server | Equipo |
| **30 Nov 2026** | **Q12: Datasets Mixto CONFIRMADO** | Kaggle Car Damage + COCO adaptado + Renders Blender controlados | Solo públicos / Solo renders / Solo reales | Equipo |
| **30 Nov 2026** | **NEW-2: 4 Operaciones Fijas CONFIRMADO** | repuesto, mano_obra, pintura, alineación (por cada parte) | Variables por parte | Equipo |
| **30 Nov 2026** | **NEW-3: Cobertura = Reglas + LLM CONFIRMADO** | Motor reglas determinista + LLM para explicación en lenguaje natural | Clasificador puro | Equipo |
| **30 Nov 2026** | **NEW-4: GPU Escalable a Nube CONFIRMADO** | Iniciar Colab Pro/RunPod local, migración transparente a GCP/AWS/RunPod/Vast | Solo local / Solo cloud fijo | Equipo |

---

## 8. Próximas Reuniones / Checkpoints

| Fecha | Tipo | Participantes | Objetivo |
|-------|------|---------------|----------|
| **Esta semana** | Reunión decisiones (30 min) | Yostin, Santiago, Derky | Confirmar Q2, Q3, Q12, NEW-1, NEW-2, NEW-3, NEW-4 |
| **Sem 1 Viernes** | Sprint Planning IA | Derky + Santiago | Definir tareas Sprint 1, asignar, estimar |
| **Sem 2 Viernes** | Review Sprint 1 | Todos | Ver datos sintéticos, CVAT listo, etiquetado iniciado |
| **Sem 4 Viernes** | Review Sprint 1 completo | Todos | Baseline models entrenados, métricas baseline |
| **Sem 6 Viernes** | Sprint Planning 2 | Derky + Santiago | Rules Engine, API specs |
| **Sem 8 Viernes** | Review Sprint 2 parcial | Todos | API `/ia/clasificar` funcionando |
| **Sem 10 Viernes** | **Entrega Fase II** | Todos + Docentes | Demo: App offline → Sync → Panel + IA |
| **Sem 13 Viernes** | Review Sprint 3 | Todos | AR + Panel + Web Dashboard |
| **Sem 15 Viernes** | Pre-entrega final | Todos | Pruebas E2E, PDF, docs, defensa lista |
| **Sem 16** | **Entrega Final + Defensa** | Todos + Jurado | Demo en vivo + Informe técnico |

---

## 9. Notas y Decisiones Pendientes de Documentar

- [ ] **NEW-1 confirmado**: Equipo aprueba Híbrido Rules+ML o elige otra opción
- [ ] **NEW-2 confirmado**: 4 operaciones fijas vs variables por parte
- [ ] **NEW-3 confirmado**: Sugerencia cobertura = Reglas + LLM vs Clasificador puro
- [ ] **NEW-4 confirmado**: GPU Local vs Colab vs RunPod vs Vast.ai
- [ ] **Q2 confirmado**: Modelos 3D genéricos (8-12) para MVP
- [ ] **Q3 confirmado**: Híbrido On-Device (detector) + Server (clasificador/anomalias)
- [ ] **Q12 confirmado**: Mixto (Kaggle + COCO + Blender Renders)
- [ ] Definir convención naming: `part_code` (snake_case) vs `PartCode` (PascalCase) en código/BD
- [ ] Definir versionado modelos: `v{major}.{minor}.{patch}` + git tag + MLflow run_id
- [ ] Definir umbral confianza IA para "requiere_revision" (spec dice: umbral bajo → requiere revisión)

---

**Última actualización:** 30 Nov 2026  
**Próxima actualización:** Tras reunión decisiones (esta semana)  
**Responsable actualización:** Derky Sánchez (IA/Datos)