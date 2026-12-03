# ESPECIFICACIÓN DE REQUISITOS DE SOFTWARE (SRS)
## ClaimAR — Inspección de Siniestros Vehiculares con IA y Realidad Aumentada
### Versión 1.0 | Grupo: ClaimAR (Yostin Ruiz, Santiago Ríos, Derky Sánchez)
### Norma: IEEE Std 830-1998 / ISO/IEC/IEEE 29148:2018

---

## 1. INTRODUCCIÓN

### 1.1 Propósito
Este documento describe los requisitos de software del sistema **ClaimAR**, una aplicación móvil para inspectores de siniestros vehiculares que reemplaza el flujo actual (WhatsApp + papel + transcripción manual) por un proceso digital guiado: captura de 7 ángulos fotográficos obligatorios con GPS y EXIF verificado, formulario digital offline-first, clasificación preliminar de severidad del daño con IA (4 clases: Leve/Moderado/Grave/Pérdida Total), visualización en realidad aumentada de zonas dañadas, y generación de informe digital para el ajustador. El documento sirve como base contractual entre el equipo de desarrollo, el cliente (aseguradora de autos) y el docente para decidir qué se construye y cómo se comprueba en el primer incremento (Semana 16).

### 1.2 Alcance
**ClaimAR** cubre el ciclo completo de inspección de siniestros vehiculares (autos, motos, camiones ligeros): choque entre vehículos, colisión contra objeto fijo, vuelco, atropello (daño al vehículo), caída de objetos, incendio, robo/hurto y fenómenos naturales. El sistema incluye: (1) App móvil Flutter Android para inspector (login, lista casos, registro 7 ángulos guiados + GPS, cámara con validación, SQLite offline, ARCore nativo, notificaciones push); (2) API REST FastAPI propia (autenticación JWT RBAC, CRUD casos, evidencias, IA clasificación, sincronización offline, informes); (3) Panel web React/Next.js para ajustador/supervisor (tabla casos, filtros, bulk actions, comentarios, export Excel/PDF); (4) Web Dashboard Flutter Web público (informe solo lectura vía token JWT, galería, mapa, AR partes WebXR/Quick Look); (5) Compartir vía Telegram Bot / WhatsApp Business API. **Fuera de alcance este semestre**: aprobación/rechazo automático de reclamos, cálculo de indemnización exacta, integración con sistemas reales de aseguradoras, detección de fraude con certeza absoluta, reconstrucción 3D completa, inspección de ramos no automotrices, uso de datos personales reales sin autorización.

### 1.3 Definiciones
| Término | Definición |
|---------|------------|
| **Siniestro vehicular** | Evento de daño a un vehículo automotor (choque, colisión, vuelco, atropello, incendio, robo, fenómenos naturales) que genera un reclamo de seguro. |
| **Inspector** | Usuario de campo que visita el lugar/taller, captura evidencias fotográficas guiadas (7 ángulos) y registra el caso en la app móvil. |
| **Ajustador** | Usuario que revisa el expediente digital, valida la severidad IA, añade observaciones, cambia el estado del caso y genera el informe final. |
| **Severidad IA** | Clasificación preliminar en 4 clases: **Leve** (rayones/abolladuras menores), **Moderado** (daño estructural reparable), **Grave** (daño mayor, posible pérdida total), **Pérdida Total** (costo reparación > valor vehículo). |
| **Ángulo fotográfico** | Cada una de las 7 vistas obligatorias: frontal, trasera, lateral izquierdo, lateral derecho, detalle daño 1, detalle daño 2, VIN/placa; más 1 opcional (contexto). |
| **Offline-first** | Arquitectura donde la app funciona sin conexión (SQLite local + cola de sincronización) y sincroniza automáticamente al recuperar conectividad (WiFi + batería >20%). |
| **AR Móvil** | Realidad aumentada nativa Android (ARCore) que superpone máscaras de color sobre partes del vehículo en tiempo real según severidad detectada. |
| **AR Web** | Visualización 3D/AR en navegador mediante `<model-viewer>` (WebXR en Android, AR Quick Look en iOS, fallback OrbitControls en desktop). |
| **Token JWT informe** | Token firmado RS256 con expiración 7 días que permite acceso público de solo lectura al dashboard web de un caso. |
| **Hash perceptual (pHash)** | Huella digital de imagen para detectar fotografías duplicadas o reutilizadas entre casos (umbral >90% similitud). |
| **LOPDP** | Ley Orgánica de Protección de Datos Personales (Ecuador); exige hash/anónimización de placa, VIN, datos del propietario. |

### 1.4 Referencias
- IEEE Std 830-1998: Práctica recomendada para especificaciones de requisitos de software.
- ISO/IEC/IEEE 29148:2018: Ingeniería de sistemas y software — Procesos de ciclo de vida — Requisitos.
- CLAIMAR_PROJECT_SPEC.md: Especificación completa del proyecto (este repositorio).
- PERFIL_CLAIMAR_VEHICULOS.md: Perfil del proyecto integrador UIDE (documento base).
- Entrevistas documentadas a peritos/inspectores de autos del sector (cliente ficticio validado).
- Kaggle Car Damage Dataset, COCO, datasets públicos de daño vehicular.
- Documentación Flutter 3.24+, FastAPI 0.110+, ARCore 1.37+, `<model-viewer>` WebXR.
- LOPDP Ecuador (Ley Orgánica de Protección de Datos Personales, 2021) y Reglamento (Decreto 904, 2023).
- Primicias (2026): Sector asegurador ecuatoriano — ramo vehículos 17.9% primas, USD 1.261M emitidos.
- ANT (2025): Choques entre vehículos = 46.3% siniestros viales Q1 2025.

---

## 2. DESCRIPCIÓN GENERAL

| Apartado | ClaimAR (Proyecto integrador UIDE) |
|----------|-------------------------------------|
| **2.1 Perspectiva** | Sistema nuevo e independiente. 3 frontends (Flutter Android, Flutter Web, React/Next.js) → API REST propia (FastAPI + PostgreSQL) → IA (YOLO + ResNet/EfficientNet + XGBoost + pHash/FAISS), MinIO, servicios externos (Google Maps, FCM, Telegram Bot, WhatsApp Business API opcional). SQLite/Drift offline-first + WorkManager. RBAC 4 roles. |
| **2.2 Funciones** | Auth JWT/roles; Lista casos + push; Registro wizard 7 pasos (7 ángulos + GPS + validación EXIF/GPS/brújula/ML Kit); Cámara nativa + overlay/validación; Offline-first (SQLite + cola sync + reintento exponencial + server-wins); IA severidad 4 clases + confianza + alertas anomalías; AR Móvil ARCore (máscaras color tiempo real); Web Dashboard público (token JWT 7 días, gauge, galería, mapa, AR `<model-viewer>`, compartir); Panel Ajustador React (tabla TanStack, bulk, export, KPIs); Compartir Telegram/WhatsApp; PDF híbrido; Auditoría/seguridad (hash placa/VIN, HTTPS, JWT RS256). |
| **2.3 Usuarios** | Inspector (bajo-media, Android, offline <5 min); Ajustador (medio, desktop, validar IA + exportar); Supervisor (medio, desktop, KPIs + asignar); Cliente asegurado (bajo, móvil, solo lectura sin login); Administrador (alto, desktop, CRUD + config IA); Analista antifraude (medio-alta, patrones + métricas). |
| **2.4 Restricciones** | Solo Android (materia), Flutter 3.24+/minSdk 26, 4G + offline obligatorio, stack dominado (Flutter/Dart, Python/FastAPI, React/Next.js/TS), PostgreSQL 16+/SQLite, MinIO S3, IA híbrida (on-device detector + server clasificador), ARCore + `<model-viewer>` + fallback, LOPDP (hash, anonimización, RBAC, HTTPS, JWT), datos ficticios, VPS Docker (~$20-50/mes), MVP priorizado (4 pilares), AR/antifraude post-semestre. |
| **2.5 Suposiciones** | Cliente ficticio validado (entrevistas peritos reales); API mock Fase I; datos IA mixto (Kaggle + COCO + Blender renders + taller convenio); modelos 3D genéricos 8-12 MVP; Telegram Bot inmediato/gratis; WhatsApp post-MVP (verificación Meta 2-4 sem); Google Maps API Key en env; FCM configurado; ARCore certificado + fallback táctil; VPS Docker Compose; Bus factor 2 (repo compartido, docs, pair programming). |

---

## 3. REQUISITOS ESPECÍFICOS

### 3.1 Requisitos Funcionales

| Identificador | Requisito | Prioridad | Prueba con la que se verifica |
|---------------|-----------|-----------|-------------------------------|
| **RF-01** | El sistema deberá permitir al inspector registrar un siniestro vehicular capturando las 7 fotografías guiadas obligatorias (frontal, trasera, lateral izquierdo, lateral derecho, detalle daño 1, detalle daño 2, VIN/placa) más 1 opcional (contexto), con validación automática de GPS (accuracy < 50m), timestamp EXIF (±2h del accidente), orientación brújula/IMU y detección de objeto (ML Kit) por ángulo, almacenando todo en SQLite local si no hay conexión. | Obligatorio | 1. Iniciar app en modo avión. 2. Crear caso nuevo. 3. Capturar 7 ángulos guiados siguiendo overlay. 4. Verificar que cada ángulo muestra "válido" (check verde) solo si GPS <50m, timestamp ±2h, brújula apunta al vehículo y ML Kit detecta parte esperada. 5. Completar formulario y guardar. 6. Confirmar que caso aparece en lista local con estado "borrador" y 7 fotos en galería local. 7. Reactivar conexión → sincronización automática → caso aparece en panel ajustador con estado "en_progreso". |
| **RF-02** | El sistema deberá clasificar preliminarmente la severidad del daño vehicular en 4 clases (Leve, Moderado, Grave, Pérdida Total) con un nivel de confianza (0.0–1.0) mediante un pipeline de IA (Detector partes YOLO → Clasificador severidad por parte ResNet50/EfficientNet-B0 → Agregador caso XGBoost), y mostrar el resultado al inspector en la app y al ajustador en el panel web, junto con alertas de anomalías (foto repetida, GPS sospechoso, daño previo). | Obligatorio | 1. Registrar caso con 7 fotos de daño visible (dataset controlado o renders Blender). 2. Sincronizar caso. 3. En app inspector: abrir detalle → verificar badge "GRAVE - 87% confianza". 4. En panel ajustador: gauge severidad animado muestra misma clase/confianza. 5. API GET `/ia/clasificar` → JSON con `severidad_global`, `confianza_global`, `severidad_por_parte[]`, `fraud_flags[]`. 6. Probar anomalías: foto duplicada → `foto_repetida`; GPS incompatible → `gps_sospechoso`; vehículo con daño previo → `danio_previo`. |
| **RF-03** | El sistema deberá generar un informe digital público accesible vía URL `claimar.app/informe/{tokenJWT}` (token firmado RS256, expiración 7 días, sin login) que muestre: header fijo con navegación otros casos, badge estado, gauge severidad animado, galería fotos grid responsive con zoom fullscreen, mapa Google Maps interactivo con marcador accidente y botón direcciones, visor AR partes `<model-viewer>` con máscaras color por severidad (WebXR/Quick Look/fallback), observaciones del inspector, y botones compartir (WhatsApp, Telegram, copiar enlace, email). | Obligatorio | 1. Panel ajustador: botón "Compartir" → copiar URL token. 2. Abrir en incógnito → carga <3s en 4G. 3. Verificar: header fijo, badge estado, gauge animado, galería 7 fotos → fullscreen zoom, mapa con marcador + "Direcciones", AR partes modelo 3D máscaras coloreadas (click → tooltip), observaciones, 4 botones compartir (WA, TG, copiar, email). 4. Responsive: <600px (stack vertical, 2 cols), 600-900px (2 cols), >900px (3 cols). 5. Token >7 días → 401/403. |

### 3.2 Requisitos No Funcionales

| Identificador | Tipo y propiedad | Requisito con cifra | Prueba |
|---------------|------------------|---------------------|--------|
| **RNF-01** | **Del producto; Rapidez (Performance)** | La lista de casos asignados del inspector deberá cargar en **menos de 2 segundos** en el 95% de las mediciones con conexión 4G (latencia API p95 < 500ms, render Flutter < 1.5s). | 1. BD con 500 casos asignados. 2. Medir 100 aperturas "Lista Casos" en Android gama media (Snapdragon 6xx / 4GB RAM) con 4G. 3. Tiempo tap ícono → lista visible y scrollable. 4. Contar ≤ 2s. 5. Aprobar si ≥ 95/100 pasan. |
| **RNF-02** | **Del producto; Disponibilidad / Fiabilidad (Offline)** | La app deberá permitir registrar un caso completo (7 fotos + formulario) **sin conexión a Internet** y sincronizarlo automáticamente al recuperar conectividad WiFi (batería >20%) con **tasa de éxito ≥ 99%** (sin pérdida de datos ni duplicados). | 1. Modo avión. 2. Registrar 10 casos completos consecutivos. 3. Verificar lista local estado "borrador". 4. WiFi + batería >20%. 5. Sync automática WorkManager. 6. Panel: 10 casos "en_progreso", 70 fotos, 0 duplicados (hash SHA-256 único), 0 errores `audit_logs`. 7. Repetir 10 veces → ≥ 99% sincronizados. |
| **RNF-03** | **Externo; Seguridad / Privacidad (LOPDP)** | Los datos sensibles vehiculares (placa, VIN) deberán almacenarse en PostgreSQL como **hash SHA-256 con salt único por registro** (no reversibles), y el token JWT del informe público deberá ser **firmado RS256 con expiración ≤ 7 días y revocable** por el ajustador. | 1. Consultar `vehicles.plate` y `vehicles.vin` → strings 64 chars hex (SHA-256), no texto plano. 2. Salt único por fila. 3. Token JWT → header `alg: "RS256"`. 4. Claim `exp` = `iat` + 7 días. 5. Panel: "Revocar acceso" → 401/403. 6. Inspector no ve casos de otros (RBAC). |

### 3.3 Un Requisito en la Plantilla Estructurada

| Campo | Contenido |
|-------|-----------|
| **Identificador** | RF-02 |
| **Requisito** | El sistema deberá clasificar preliminarmente la severidad del daño vehicular en 4 clases (Leve, Moderado, Grave, Pérdida Total) con un nivel de confianza (0.0–1.0) mediante un pipeline de IA (Detector partes YOLO → Clasificador severidad por parte ResNet50/EfficientNet-B0 → Agregador caso XGBoost), y mostrar el resultado al inspector en la app y al ajustador en el panel web, junto con alertas de anomalías (foto repetida, GPS sospechoso, daño previo). |
| **Razón** | El ajustador necesita una valoración preliminar objetiva y rápida para priorizar casos y detectar inconsistencias tempranas; hoy revisa fotos dispersas manualmente, lo que genera demoras (30+ días) y subjetividad. La IA reduce el tiempo de triaje y aporta evidencia cuantificable (confianza + alertas). |
| **Fuente** | Entrevistas a peritos/inspectores de autos del sector (cliente ficticio validado); PERFIL_CLAIMAR_VEHICULOS.md §4 Objetivo específico 3; CLAIMAR_PROJECT_SPEC.md §5 Inteligencia Artificial. |
| **Entradas** | 7 fotografías del vehículo dañado (ángulos: frontal, trasera, lateral_izq, lateral_der, detalle_1, detalle_2, vin_placa) con metadatos EXIF (GPS, timestamp, orientación); `vehicle_id` opcional para historial daños previos. |
| **Salidas** | `severidad_global` (enum: leve/moderado/grave/perdida_total), `confianza_global` (float 0.0–1.0), `severidad_por_parte[]` (array: `part_code`, `severidad`, `confianza`, `bbox`), `fraud_flags[]` (array: "foto_repetida", "gps_sospechoso", "danio_previo"). |
| **Condición previa** | Caso registrado y sincronizado (estado "en_progreso"); 7 fotos subidas a MinIO con hash SHA-256; API IA disponible (FastAPI + modelos cargados). |
| **Efecto posterior** | Caso actualizado en BD: `cases.severity_ia`, `cases.severity_confidence`, `cases.fraud_flags`; push al inspector "IA completada: GRAVE - 87%"; caso visible en panel con gauge y flags; log en `audit_logs` (acción: "ia_clasificacion"). |
| **Prioridad** | Obligatorio |

---

## HISTORIAL DE VERSIONES

| Versión | Fecha | Autor | Descripción |
|---------|-------|-------|-------------|
| 1.0 | 30 Nov 2026 | Derky Sánchez (IA/Datos) | Versión inicial completa basada en CLAIMAR_PROJECT_SPEC.md y PERFIL_CLAIMAR_VEHICULOS.md |

---

**Firmas de aprobación:**

| Rol | Nombre | Firma | Fecha |
|-----|--------|-------|-------|
| Inspector (App) | Yostin Ruiz | _______________ | __________ |
| Backend / API | Santiago Ríos | _______________ | __________ |
| IA / Datos / AR | Derky Sánchez | _______________ | __________ |
| Docente (Programación Móvil) | Richard Armijos | _______________ | __________ |

---

*Documento generado para el Proyecto Integrador UIDE — ClaimAR — Norma IEEE 830 / ISO/IEC/IEEE 29148:2018*