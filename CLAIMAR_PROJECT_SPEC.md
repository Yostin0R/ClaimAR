# ClaimAR — Especificación Completa del Proyecto

> **Proyecto Integrador UIDE** — Siniestros Vehiculares · Flutter + API + IA + AR
> **Equipo:** Yostin Ruiz (App), Santiago Ríos (Backend), Derky Sánchez (IA/Datos)
> **Docente:** Richard Armijos (Programación Móvil)
> **Periodo:** Oct 2026 – Feb 2027 | **Entrega final:** Semana 16
> **Repo:** `claimar`

---

## 📋 Índice

1. [Resumen Ejecutivo](#1-resumen-ejecutivo)
2. [Alcance Funcional](#2-alcance-funcional)
3. [Arquitectura Técnica](#3-arquitectura-técnica)
4. [Modelo de Datos](#4-modelo-de-datos)
5. [Inteligencia Artificial](#5-inteligencia-artificial)
6. [Realidad Aumentada](#6-realidad-aumentada)
7. [App Móvil (Asegurado + Inspector)](#7-app-móvil-asegurado--inspector)
8. [Web Dashboard (Informe Público)](#8-web-dashboard-informe-público)
9. [Panel Ajustador/Supervisor](#9-panel-ajustadorsupervisor)
10. [Compartir: WhatsApp / Telegram](#10-compartir-whatsapp--telegram)
11. [Offline & Sincronización](#11-offline--sincronización)
12. [Seguridad & Privacidad](#12-seguridad--privacidad)
13. [DevOps & Despliegue](#13-devops--despliegue)
14. [Riesgos & Mitigaciones](#14-riesgos--mitigaciones)
15. [Cronograma por Fases](#15-cronograma-por-fases)
16. [❓ Preguntas Pendientes (Checklist Interactivo)](#16-preguntas-pendientes-checklist-interactivo)

---

## 1. Resumen Ejecutivo

**ClaimAR** es una aplicación móvil para agilizar los reclamos de siniestros **vehiculares** (autos, motos, camiones ligeros). El enfoque principal es la **autoinspección del asegurado**: el propio asegurado llena el formulario y toma las fotos guiadas antes de que llegue el inspector; la **IA** estima la severidad y **sugiere** si el siniestro parece estar cubierto por su póliza; y el **inspector** revisa el reclamo, **confirma o rectifica** a la IA y va al lugar solo cuando es necesario.

**Fases del producto:**

| Fase | Enfoque | Actores |
|------|---------|---------|
| **Fase 1 (principal)** | Autoinspección del asegurado → análisis IA (severidad + sugerencia de cobertura) → revisión del inspector (confirma / rectifica / programa visita) | Asegurado, IA, Inspector |
| **Fase 2** | Inspección en campo: el inspector registra o completa el caso en el lugar (cámara guiada, AR, informe, compartir, offline) | Inspector, Ajustador |

> La IA **nunca aprueba ni rechaza** un reclamo: entrega una sugerencia explicada y la decisión es siempre del inspector/ajustador.

Reemplaza el flujo actual (el asegurado espera, el inspector hace todo con WhatsApp + papel + transcripción manual) por:

| Antes | Ahora (ClaimAR) |
|-------|-----------------|
| El asegurado espera al inspector | El **asegurado reporta** al momento: formulario + fotos + GPS |
| El inspector siempre se desplaza | El inspector **revisa remotamente** y visita solo si hace falta |
| Nadie sabe si aplica la póliza hasta la inspección | La IA **sugiere cobertura** con su motivo, el inspector valida |
| Fotos por WhatsApp sin metadatos | **7 ángulos guiados** con GPS + EXIF + timestamp verificado |
| Formulario papel + transcripción | **Formulario digital** offline-first (SQLite) |
| Ajustador revisa material disperso | **Informe visual** (fotos, mapa, severidad IA, AR partes) |
| Sin detección de fraude | **Alertas IA**: fotos repetidas, daños previos, GPS incompatible |
| Demoras 30+ días | **Registro < 5 min**, sync automática, informe inmediato |

**Entregable semana 16:** App firmada en prueba interna Google Play + API funcionando + demo en vivo.

---

## 2. Alcance Funcional

### 2.1 Tipos de Siniestros Cubiertos (Solo Vehicular)

- [x] Choque entre dos o más vehículos
- [x] Colisión contra objeto fijo (poste, muro, guardarraíl)
- [x] Vuelco / volcadura
- [x] Atropello a peatón/ciclista (daño al vehículo)
- [x] Caída de objetos (árbol, escombros) sobre vehículo
- [x] Incendio del vehículo
- [x] Robo / hurto del vehículo (daños por recuperación)
- [x] Daños por fenómenos naturales (granizo, inundación, caída de árboles)

### 2.2 Módulos Mínimos (Semana 16)

| Módulo | Descripción | Estado |
|--------|-------------|--------|
| **Auth** | Login JWT, roles (Asegurado, Inspector, Ajustador, Supervisor, Admin) | 📋 Pendiente |
| **Autoinspección Asegurado** *(Fase 1)* | El asegurado elige póliza/vehículo, llena el formulario y toma los 7 ángulos guiados + GPS; sigue el estado de su reclamo | 🟡 Pantallas (mock) |
| **Sugerencia de Cobertura IA** *(Fase 1)* | Probablemente cubierto / Probablemente no cubierto / Requiere revisión + motivo (tipo de siniestro vs coberturas y exclusiones de la póliza, coherencia relato–fotos, alertas) | 🟡 Pantallas (mock) |
| **Revisión del Inspector** *(Fase 1)* | Bandeja de reclamos por prioridad; confirmar o rectificar severidad y cobertura; programar visita presencial si hace falta | 🟡 Pantallas (mock) |
| **Lista Casos** | Casos asignados al inspector + notificaciones push | 📋 Pendiente |
| **Registro Siniestro** *(Fase 2, en campo)* | 7 ángulos fotográficos guiados + GPS + formulario | 📋 Pendiente |
| **Cámara + Galería** | Captura nativa + picker galería + validación ángulos | 📋 Pendiente |
| **Offline-First** | SQLite local + cola sync diferida + WorkManager | 📋 Pendiente |
| **IA Severidad** | Clasificación 4 clases (Leve/Moderado/Grave/Total) + confianza | 📋 Pendiente |
| **AR Móvil** | ARCore nativo: máscaras color sobre partes en tiempo real | 📋 Pendiente |
| **AR Web** | `<model-viewer>` WebXR (Android) + AR Quick Look (iOS) | 📋 Pendiente |
| **Web Informe** | Dashboard visual por caso (token JWT público) | 📋 Pendiente |
| **Panel Ajustador** | Tabla casos, filtros, bulk actions, comentarios, export | 📋 Pendiente |
| **Compartir** | WhatsApp Business API / Telegram Bot + enlace web | 📋 Pendiente |
| **Informe PDF** | Generación automática (backend + Flutter Web) | 📋 Pendiente |
| **Notificaciones** | FCM push: nuevo caso, cambio estado, sync completada | 📋 Pendiente |

### 2.3 Fuera de Alcance (Este Semestre)

- ❌ Aprobar/rechazar reclamos automáticamente (la IA solo **sugiere** cobertura; decide el inspector/ajustador)
- ❌ Calcular indemnización exacta ni costos de reparación
- ❌ Integración con sistemas reales de aseguradoras
- ❌ Detección de fraude con certeza absoluta (solo alertas)
- ❌ Reconstrucción 3D completa del vehículo
- ❌ Inspección de viviendas, locales, cultivos
- ❌ Datos personales reales sin autorización

---

## 3. Arquitectura Técnica

### 3.1 Diagrama General

```mermaid
flowchart LR
    subgraph MOVIL[📱 App Móvil - Flutter Android]
        M1[Login/Roles]
        M2[Lista Casos + Push]
        M3[Registro 7 Ángulos]
        M4[Cámara + GPS]
        M5[SQLite Offline]
        M6[ARCore Nativo]
        M7[Dashboard Visual]
        M8[Compartir WA/TG]
    end

    subgraph WEB[🌐 Web Dashboard - Flutter Web]
        W1[Informe Público /token]
        W2[Galería Zoom]
        W3[Mapa Accidente]
        W4[Gauge Severidad]
        W5[AR Partes WebXR]
        W6[Nav Otros Casos]
    end

    subgraph PANEL[🖥 Panel Ajustador - React/Next.js]
        P1[Login Roles]
        P2[Tabla + Filtros + Bulk]
        P3[Detalle + Comentarios]
        P4[Export Excel/PDF]
    end

    subgraph API[⚙️ API REST - Backend Propio]
        A1[Auth JWT RBAC]
        A2[CRUD Casos]
        A3[Evidencias Fotos]
        A4[IA Clasificación]
        A5[Modelos 3D .glb]
        A6[Notificaciones FCM]
        A7[Generar Informe]
        A8[Sync Offline]
        A9[Compartir Token]
    end

    subgraph DB[🗄️ PostgreSQL + Object Storage]
        D1[(Casos)]
        D2[(Vehículos)]
        D3[(Partes)]
        D4[(Daños)]
        D5[(Fotos + Metadatos)]
        D6[(Usuarios)]
        D7[(Auditoría)]
    end

    subgraph IA[🧠 IA/ML]
        I1[Detector Partes YOLO]
        I2[Clasificador Severidad]
        I3[Detección Anomalías]
    end

    subgraph AR[🥽 AR/3D]
        R1[Modelos .glb Genéricos]
        R2[Máscaras Color]
        R3[WebXR + Quick Look]
    end

    subgraph EXT[☁️ Servicios Externos]
        E1[Google Maps SDK]
        E2[Firebase FCM]
        E3[WhatsApp Business API]
        E4[Telegram Bot API]
        E5[Object Storage S3/MinIO]
    end

    MOVIL <--> API
    WEB <--> API
    PANEL <--> API
    API <--> DB
    API <--> IA
    API <--> AR
    API <--> EXT
```

### 3.2 Stack Tecnológico Decidido

| Capa | Tecnología | Versión | Justificación |
|------|------------|---------|---------------|
| **App Móvil** | Flutter | 3.24+ | Requisito materia, un codebase Android |
| **Estado** | Riverpod | 2.5+ | Reactivo, testable, compile-time safety |
| **Routing** | go_router | 14+ | Declarativo, deep links, web support |
| **Local DB** | SQLite (drift) | 2.18+ | Type-safe, offline-first, migraciones |
| **Backend** | Python FastAPI | 0.110+ | Rápido, async, OpenAPI automático, IA nativo |
| **ORM** | SQLAlchemy 2.0 + Alembic | 2.0+ | Async, migraciones, tipos PostgreSQL |
| **API Docs** | Swagger UI / Redoc | - | Auto-generado desde FastAPI |
| **DB** | PostgreSQL | 16+ | Relacional, JSONB, PostGIS para GPS |
| **Object Storage** | **❓ Q6** | - | Ver preguntas |
| **IA** | **❓ Q3** | - | Ver preguntas |
| **AR Móvil** | ARCore (scene_view) | 1.37+ | Nativo Android, máscaras tiempo real |
| **AR Web** | `<model-viewer>` + three_dart | - | WebXR + AR Quick Look automático |
| **Mapas** | google_maps_flutter + google_maps_flutter_web | - | Mismo API móvil/web |
| **Push** | Firebase Cloud Messaging | - | Gratis, multiplataforma |
| **Auth** | JWT (access + refresh) + RBAC | - | Stateless, roles granulares |
| **CI/CD** | GitHub Actions + Docker | - | Automatizado, reproducible |
| **Hosting** | VPS (Docker Compose) / Cloud Run | - | Control total, costo predecible |

### 3.3 Puertos y Endpoints Clave

| Servicio | Puerto | Health Check |
|----------|--------|--------------|
| API (FastAPI) | 8000 | `GET /health` |
| PostgreSQL | 5432 | `pg_isready` |
| MinIO/S3 | 9000 | `GET /minio/health/live` |
| Nginx (reverse proxy) | 80/443 | `GET /nginx-health` |
| Flutter Web (static) | 8080 (nginx) | - |

---

## 4. Modelo de Datos

### 4.1 Entidades Principales (PostgreSQL)

```sql
-- Usuarios y Roles
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(255),
    role VARCHAR(50) NOT NULL CHECK (role IN ('asegurado','inspector','ajustador','supervisor','admin')),
    phone VARCHAR(20),
    fcm_token VARCHAR(512),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- Vehículos
CREATE TABLE vehicles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    plate VARCHAR(20) UNIQUE NOT NULL,      -- Hash en producción (LOPDP)
    vin VARCHAR(50),                        -- Hash en producción
    brand VARCHAR(100),
    model VARCHAR(100),
    year INT,
    color VARCHAR(50),
    owner_name VARCHAR(255),                -- Hash/anónimo
    owner_phone VARCHAR(20),
    policy_number VARCHAR(100),
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Pólizas (coberturas para la sugerencia IA)
CREATE TABLE policies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    policy_number VARCHAR(100) UNIQUE NOT NULL,
    holder_id UUID REFERENCES users(id),        -- Asegurado
    vehicle_id UUID REFERENCES vehicles(id),
    plan VARCHAR(50),                           -- 'todo_riesgo', 'basico', ...
    covered_types JSONB DEFAULT '[]',           -- ["choque","robo",...] (accident_type)
    exclusions JSONB DEFAULT '[]',
    valid_from DATE,
    valid_to DATE
);

-- Casos / Siniestros
CREATE TABLE cases (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    case_number VARCHAR(50) UNIQUE NOT NULL, -- Ej: SIN-2026-001234
    vehicle_id UUID REFERENCES vehicles(id),
    policy_id UUID REFERENCES policies(id),
    origin VARCHAR(20) DEFAULT 'autoinspeccion' CHECK (origin IN ('autoinspeccion','campo')),
    reported_by UUID REFERENCES users(id),   -- Asegurado (Fase 1) o inspector (Fase 2)
    inspector_id UUID REFERENCES users(id),
    adjuster_id UUID REFERENCES users(id),
    status VARCHAR(30) DEFAULT 'pendiente_revision' CHECK (status IN ('asignado','en_progreso','pendiente_revision','visita_programada','revisado','cerrado','cancelado')),
    coverage_ia VARCHAR(30) CHECK (coverage_ia IN ('probablemente_cubierto','probablemente_no_cubierto','requiere_revision')),
    coverage_reason TEXT,                    -- Explicación de la sugerencia IA
    review_decision VARCHAR(20) CHECK (review_decision IN ('confirmado','rectificado')),
    severity_inspector VARCHAR(20),          -- Severidad tras revisión del inspector
    coverage_inspector VARCHAR(30),          -- Cobertura tras revisión del inspector
    review_notes TEXT,
    requires_visit BOOLEAN DEFAULT false,
    reviewed_at TIMESTAMPTZ,
    accident_type VARCHAR(50) CHECK (accident_type IN ('choque','colision_objeto','vuelco','atropello','caida_objetos','incendio','robo','fenomeno_natural')),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    address TEXT,
    accident_datetime TIMESTAMPTZ,
    description TEXT,
    severity_ia VARCHAR(20) CHECK (severity_ia IN ('leve','moderado','grave','perdida_total')),
    severity_confidence DOUBLE PRECISION,    -- 0.0 - 1.0
    severity_adjuster VARCHAR(20),           -- Decisión final ajustador
    fraud_flags JSONB DEFAULT '[]',          -- ["foto_repetida","gps_sospechoso","danio_previo"]
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now(),
    synced_at TIMESTAMPTZ
);

-- Partes del Vehículo (Catálogo fijo)
CREATE TABLE vehicle_parts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(30) UNIQUE NOT NULL,        -- 'paragolpes_delantero', 'capo', 'puerta_delantera_izq', etc.
    name VARCHAR(100) NOT NULL,
    category VARCHAR(30),                    -- 'carroceria', 'iluminacion', 'cristales', 'mecanica'
    model_3d_path VARCHAR(255),              -- Ruta al .glb genérico
    sort_order INT DEFAULT 0
);

-- Daños por Caso
CREATE TABLE damages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    case_id UUID REFERENCES cases(id) ON DELETE CASCADE,
    part_id UUID REFERENCES vehicle_parts(id),
    severity VARCHAR(20) CHECK (severity IN ('leve','moderado','grave','perdida_total')),
    confidence DOUBLE PRECISION,             -- IA confidence 0-1
    description TEXT,
    inspector_notes TEXT,
    adjuster_notes TEXT,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- Fotos / Evidencias
CREATE TABLE photos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    case_id UUID REFERENCES cases(id) ON DELETE CASCADE,
    part_id UUID REFERENCES vehicle_parts(id),  -- Nullable: foto general/contexto
    angle VARCHAR(30) CHECK (angle IN ('frontal','trasera','lateral_izq','lateral_der','detalle_1','detalle_2','vin_placa','contexto')),
    storage_path VARCHAR(500) NOT NULL,         -- Object storage path
    thumbnail_path VARCHAR(500),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    altitude DOUBLE PRECISION,
    accuracy DOUBLE PRECISION,
    heading DOUBLE PRECISION,
    timestamp TIMESTAMPTZ NOT NULL,             -- EXIF DateTimeOriginal
    file_size INT,
    mime_type VARCHAR(50),
    width INT,
    height INT,
    hash_sha256 VARCHAR(64),                    -- Para detectar duplicados
    is_synced BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Auditoría / Historial
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    case_id UUID REFERENCES cases(id),
    user_id UUID REFERENCES users(id),
    action VARCHAR(100) NOT NULL,
    old_value JSONB,
    new_value JSONB,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Índices clave
CREATE INDEX idx_cases_inspector ON cases(inspector_id);
CREATE INDEX idx_cases_status ON cases(status);
CREATE INDEX idx_cases_vehicle ON cases(vehicle_id);
CREATE INDEX idx_photos_case ON photos(case_id);
CREATE INDEX idx_damages_case ON damages(case_id);
CREATE INDEX idx_audit_case ON audit_logs(case_id);
```

### 4.2 Catálogo de Partes Vehículo (8 Genéricos)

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

> **❓ Q2**: ¿Modelos genéricos (8-10) o específicos por marca/modelo/año?

### 4.3 Ángulos Fotográficos Obligatorios (7 + 1 opcional)

| Angle Code | Nombre | Descripción | Validación |
|------------|--------|-------------|------------|
| `frontal` | Frontal | Paragolpes, capó, faros, parrilla | Requerido |
| `trasera` | Trasera | Paragolpes, maletero, luces traseras | Requerido |
| `lateral_izq` | Lateral Izquierdo | Puertas, guardabarros, estribera | Requerido |
| `lateral_der` | Lateral Derecho | Puertas, guardabarros, estribera | Requerido |
| `detalle_1` | Detalle Daño 1 | Abolladura, rayón, rotura principal | Requerido |
| `detalle_2` | Detalle Daño 2 | Segundo daño o ángulo distinto | Requerido |
| `vin_placa` | VIN / Placa | Identificación vehículo | Requerido |
| `contexto` | Contexto | Lugar accidente, señalización, otras partes | Opcional |

---

## 5. Inteligencia Artificial

### 5.1 Pipeline IA

```
Foto Vehículo (7 ángulos)
        │
        ▼
┌───────────────────────┐
│  DETECTOR PARTES      │  ← YOLOv8 / Detectron2 fine-tuned
│  (Bounding boxes +    │     Clases: 8 partes + "vehiculo_completo"
│   segmentación)       │
└───────────┬───────────┘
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

**Regla de oro:** la sugerencia de cobertura es orientativa. Siempre queda en estado `pendiente_revision` hasta que el inspector la **confirma** o la **rectifica**; si hay alertas de fraude o baja confianza, la sugerencia es `requiere_revision`.

### 5.2 Métricas Objetivo (Semana 16)

| Métrica | Target | Mínimo Aceptable |
|---------|--------|------------------|
| Accuracy partes (detector) | > 90% | > 80% |
| F1-score severidad (4 clases) | > 0.85 | > 0.75 |
| Precision anomalías (fraude) | > 80% | > 70% |
| Recall anomalías (fraude) | > 70% | > 60% |
| Latencia inferencia (móvil) | < 500ms | < 1s |
| Latencia inferencia (server) | < 200ms | < 500ms |

### 5.3 Datasets

| Fuente | Uso | Estado |
|--------|-----|--------|
| **Kaggle Car Damage Dataset** | Entrenamiento base | 📋 Descargar |
| **COCO + fine-tuning partes auto** | Detector partes | 📋 Preparar |
| **Renders 3D controlados (Blender)** | Validación + edge cases | ❓ Q12 |
| **Fotos reales (taller convenio)** | Test set real | 📋 Coordinar |
| **Datos sintéticos fraude** | Entrenar detector anomalías | 📋 Generar |

### 5.4 Modelo On-Device vs Server

| Enfoque | Pros | Contras | Decisión |
|---------|------|---------|----------|
| **ML Kit / TFLite (on-device)** | Offline, latencia 0, privacidad | Modelo pequeño, menos precisión | 📋 Detector partes |
| **Python Server (FastAPI + Torch)** | Modelo grande, mejor precisión, actualizable | Requiere conexión, latencia red | 📋 Clasificador severidad + anomalías |
| **Híbrido** | Lo mejor de ambos | Complejidad arquitectura | **❓ Q3** |

---

## 6. Realidad Aumentada

### 6.1 AR Móvil (App Nativa - ARCore)

```dart
// Flujo AR Móvil
ARSession → Detecta plano horizontal (suelo)
      → Coloca modelo 3D vehículo escalado (ancla en GPS + orientación brújula)
      → Overlay máscaras por parte:
          - Leve: Verde transparente (#4CAF50, 30% opacity)
          - Moderado: Amarillo (#FFEB3B, 40%)
          - Grave: Naranja (#FF9800, 50%)
          - Pérdida Total: Rojo (#F44336, 60%)
      → Touch parte → BottomSheet: fotos reales + severidad + notas
      → Botón "Capturar AR" → Guarda screenshot en caso
```

**Librerías:** `scene_view` / `arkit_plugin` (solo ARCore Android por ahora)

### 6.2 AR Web (Flutter Web - `<model-viewer>`)

```html
<!-- Modelo genérico vehículo con partes separadas (meshes nombradas) -->
<model-viewer
  src="/models/vehicle_generic.glb"
  ios-src="/models/vehicle_generic.usdz"
  ar
  ar-modes="webxr scene-viewer quick-look"
  camera-controls
  tone-mapping="aces"
  exposure="1.0"
  environment-image="neutral"
  poster="/models/vehicle_poster.webp"
  shadow-intensity="1"
  id="ar-viewer">
</model-viewer>

<script type="module">
  import { ModelViewerElement } from 'model-viewer-plus';
  const viewer = document.querySelector('#ar-viewer');
  
  // Aplicar máscaras por severidad (material color)
  const severidadColores = {
    'leve': { color: '#4CAF50', opacity: 0.3 },
    'moderado': { color: '#FFEB3B', opacity: 0.4 },
    'grave': { color: '#FF9800', opacity: 0.5 },
    'perdida_total': { color: '#F44336', opacity: 0.6 }
  };
  
  viewer.addEventListener('load', () => {
    damagesData.forEach(d => {
      const mesh = viewer.model.getObjectByName(d.partCode); // ej: 'paragolpes_delantero'
      if (mesh) {
        mesh.material = mesh.material.clone();
        mesh.material.color.set(severidadColores[d.severity].color);
        mesh.material.transparent = true;
        mesh.material.opacity = severidadColores[d.severity].opacity;
      }
    });
  });
</script>
```

### 6.3 Fallback Desktop (Sin WebXR)

- Visor 3D interactivo (OrbitControls: rotar, zoom, pan)
- Click en parte → Tooltip/Panel lateral: fotos reales, severidad, confianza IA, notas inspector
- Botón "Ver en AR" → QR code para abrir en móvil

### 6.4 Modelos 3D Requeridos

| Archivo | Formato | Uso |
|---------|---------|-----|
| `vehicle_generic.glb` | GLB (GLTF Binary) | Modelo completo vehículo con meshes nombradas por parte |
| `vehicle_generic.usdz` | USDZ | AR Quick Look iOS (convertir desde GLB) |
| `paragolpes_front.glb` | GLB | Parte individual (para AR móvil nativo) |
| `paragolpes_rear.glb` | GLB | ... |
| `hood.glb` | GLB | ... |
| `door_front_left.glb` | GLB | ... |
| `door_front_right.glb` | GLB | ... |
| `door_rear_left.glb` | GLB | ... |
| `door_rear_right.glb` | GLB | ... |
| `headlight_left.glb` | GLB | ... |
| `headlight_right.glb` | GLB | ... |

> **❓ Q2**: ¿Modelos genéricos (10-12 archivos) o por marca/modelo/año (cientos)?
> **❓ Q11**: ¿`<model-viewer>` + `model_viewer_plus` (Dart wrapper) o Three.js puro vía `dart:js_interop`?

---

## 7. App Móvil (Asegurado + Inspector) — Flutter Android

### 7.1 Estructura de Carpetas

```
lib/
├── core/
│   ├── theme/           # ThemeData, ColorScheme, tipografía (Material 3)
│   ├── constants/       # AppConstants, API endpoints, enums
│   ├── services/        # ApiService, AuthService, StorageService, NotificationService
│   ├── database/        # Drift database (SQLite), DAOs, migraciones
│   ├── network/         # Dio client, interceptors, offline queue
│   └── utils/           # Helpers, extensions, validators
├── features/
│   ├── auth/            # Login, register, biometric, token refresh
│   ├── cases_list/      # Lista casos asignados + pull-to-refresh
│   ├── case_registro/   # Wizard 7 pasos (ángulos) + GPS + formulario
│   ├── camera/          # Captura nativa + gallery picker + validación ángulo
│   ├── case_detalle/    # Dashboard visual caso (ver §8)
│   ├── ar_movil/        # ARCore nativo máscaras daño
│   ├── offline_sync/    # WorkManager + cola + conflict resolution
│   ├── notifications/   # FCM handling, local notifications
│   └── settings/        # Config inspector, logout, about
├── shared/
│   ├── widgets/         # Botones, cards, inputs, loaders, error states
│   ├── models/          # Freezed models (Case, Vehicle, Damage, Photo, User)
│   └── providers/       # Riverpod providers globales
├── app.dart             # MaterialApp.router + GoRouter + Theme
└── main.dart            # Entry point + Riverpod ProviderScope
```

### 7.2 Pantallas Clave (Inspector)

| Pantalla | Descripción | Widgets Clave |
|----------|-------------|---------------|
| **Login** | Email/password + biometric opcional | `Form`, `TextFormField`, `LocalAuth` |
| **Mis Reclamos** *(Asegurado)* | Reclamos propios con estado, severidad y sugerencia de cobertura | `ListView.builder`, badges |
| **Reportar Siniestro** *(Asegurado)* | Stepper: póliza/vehículo → siniestro + GPS + relato → 7 fotos → revisión | `Stepper`, `DropdownButtonFormField` |
| **Resultado Preliminar** *(Asegurado)* | Severidad IA + sugerencia de cobertura marcadas como preliminares | `SeverityGauge`, `CoverageCard` |
| **Bandeja de Revisión** *(Inspector)* | Reclamos de autoinspección pendientes, ordenados por severidad y alertas | `ListView`, filtros |
| **Revisar Reclamo** *(Inspector)* | Confirmar o rectificar severidad y cobertura, nota, requiere visita | `SegmentedButton`, `Form` |
| **Lista Casos** | Tarjetas: placa, tipo, fecha, estado, severidad IA badge | `ListView.builder`, `Dismissible` (sync), `Hero` |
| **Registro Siniestro** | Stepper 7 pasos (cámara guiada) + GPS auto + formulario | `Stepper`, `CameraPreview`, `GoogleMap`, `Form` |
| **Cámara Guiada** | Overlay silueta vehículo + ángulo actual + validación EXIF | `CustomPainter`, `CameraController`, `Exif` |
| **Detalle Caso** | **Dashboard visual** (ver §8) | `PageView`, `PhotoView`, `Gauge`, `ModelViewer` |
| **AR Móvil** | ARCore: máscaras tiempo real + touch info | `ArCoreView`, `CustomPainter` overlay |
| **Offline/Sync** | Indicador estado, botón "Sincronizar ahora", cola pendiente | `StreamBuilder`, `WorkManager` |

### 7.3 Validaciones Cámara (7 Ángulos)

```dart
// Cada ángulo tiene validaciones automáticas:
class AngleValidator {
  static bool validateFrontal(ExifData exif) {
    // 1. GPS presente + accuracy < 50m
    // 2. Timestamp dentro de ventana ±2h del accidente
    // 3. Orientación: cámara apuntando al frente del vehículo (brújula + IMU)
    // 4. Detección objeto: paragolpes/capó/faros visibles (ML Kit object detection)
  }
  // ... similares para cada ángulo
}
```

### 7.4 Offline-First (SQLite + Drift)

```dart
// Tablas locales (mirror de servidor + campos sync)
@Table()
class LocalCases extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get serverId => text().nullable()();      // UUID del servidor
  TextColumn get caseNumber => text()();
  TextColumn get status => text().withDefault('borrador')();
  TextColumn get jsonData => text().map(CaseData.fromJson)();  // JSON completo
  IntColumn get syncStatus => integer().withDefault(0)();      // 0=pendiente, 1=synced, 2=conflicto
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get syncedAt => dateTime().nullable()();
}

// WorkManager sync periódico (WiFi + cargando) + botón manual
```

---

## 8. Web Dashboard (Informe Público) — Flutter Web

### 8.1 URL y Acceso

```
https://claimar.app/informe/{tokenJWT}
```

- **Token JWT firmado** (RS256), expiración **7 días** (configurable)
- **Público**: cualquiera con enlace ve informe solo lectura
- **Sin login** para cliente/ajustador externo
- **Parámetros opcionales**: `?cases=uuid1,uuid2,uuid3` para navegación "Otros casos"

### 8.2 Vista Individual (Dashboard Visual por Caso)

```
┌─────────────────────────────────────────────────────────────┐
│  ← Otros casos                    ClaimAR          Compartir │  ← Header fijo
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────────┐ │
│  │  SIN-2026-001234                    ● En Progreso       │ │  ← Badge estado
│  │  Toyota Corolla 2022  •  PCB-1234  •  15/11/2026 14:30  │ │
│  │  Choque entre vehículos  •  Av. Universitaria, Loja      │ │
│  └─────────────────────────────────────────────────────────┘ │
├─────────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────────────────────────────┐ │
│  │   SEVERIDAD  │  │           GALERÍA FOTOS              │ │
│  │   GRAVE      │  │  ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐    │ │
│  │   ●●●○○ 87%  │  │  │ 📷  │ │ 📷  │ │ 📷  │ │ 📷  │    │ │  ← Grid 4 cols
│  │   (Gauge    │  │  │Front│ │Back │ │L-Izq│ │L-Der│    │ │     click →
│  │  animado)   │  │  └─────┘ └─────┘ └─────┘ └─────┘    │ │     fullscreen
│  └──────────────┘  │  ┌─────┐ ┌─────┐ ┌─────┐            │ │
│                    │  │Det 1│ │Det 2│ │VIN  │            │ │
│                    │  └─────┘ └─────┘ └─────┘            │ │
│                    └──────────────────────────────────────┘ │
├─────────────────────────────────────────────────────────────┤
│  ┌──────────────────────────┐  ┌──────────────────────────┐  │
│  │      MAPA ACCIDENTE      │  │      AR PARTES 3D        │  │
│  │  [Google Maps Interactive]│  │  <model-viewer>          │  │
│  │  Marker: 📍 Lugar        │  │  [Vehículo 3D interactivo]│  │
│  │  Click → Direcciones     │  │  Partes coloreadas       │  │
│  └──────────────────────────┘  │  Click parte → Info      │  │
│                                └──────────────────────────┘  │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────────┐  │
│  │  OBSERVACIONES DEL INSPECTOR                            │  │
│  │  "Choque lateral izquierdo. Paragolpes y puerta        │  │
│  │  delantera con abolladura profunda. Faros intactos."   │  │
│  └─────────────────────────────────────────────────────────┘  │
├─────────────────────────────────────────────────────────────┤
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐        │  │
│  │  WhatsApp    │ │  Telegram    │ │  Copiar Link │        │  │
│  └──────────────┘ └──────────────┘ └──────────────┘        │  │
└─────────────────────────────────────────────────────────────┘
```

### 8.3 Widgets Reutilizables (App + Web)

| Widget | Descripción | Responsive |
|--------|-------------|------------|
| `CaseHeader` | Placa, caso, estado badge, fecha, tipo | Row → Column en móvil |
| `SeverityGauge` | Gauge circular animado (syncfusion_flutter_gauges) | Escala automática |
| `PhotoGallery` | Grid 4/2/1 cols + PhotoView fullscreen zoom | `LayoutBuilder` |
| `AccidentMap` | Google Maps + marker + directions button | `google_maps_flutter_web` |
| `ARPartsViewer` | `<model-viewer>` wrapper + máscaras color | WebXR / Quick Look / Fallback |
| `ObservationsCard` | Texto rico + timestamp + autor | `SelectableText` |
| `ShareButtons` | WhatsApp / Telegram / Copy Link / Email | `url_launcher` |
| `OtherCasesNav` | Chips horizontales / Dropdown otros casos | `localStorage` / URL params |

### 8.4 Responsive Breakpoints

| Breakpoint | Layout |
|------------|--------|
| `< 600px` (móvil) | Stack vertical, galería 2 cols, gauge arriba |
| `600-900px` (tablet) | 2 cols: gauge+mapa / galería+AR |
| `> 900px` (desktop) | 3 cols: gauge | galería | mapa+AR side-by-side |

---

## 9. Panel Ajustador/Supervisor — React/Next.js

### 9.1 Justificación React (no Flutter Web)

| Factor | React/Next.js | Flutter Web |
|--------|---------------|-------------|
| Tablas complejas (sort, filter, paginate, select rows) | ✅ TanStack Table / AG Grid | ⚠️ DataTable2 limitado |
| Bulk actions (aprobar 50 casos) | ✅ Nativo | ⚠️ Complejo |
| Export Excel/PDF avanzado | ✅ SheetJS + pdfmake | ⚠️ Limitado |
| Role-based UI (ajustador vs supervisor vs admin) | ✅ Fácil con hooks | ⚠️ Más boilerplate |
| SEO / Meta tags / Open Graph | ✅ Next.js nativo | ❌ Canvas no indexable |
| Ecosistema admin panels | ✅ Refine, AdminJS, React-Admin | ❌ Escaso |

> **❓ Q4**: ¿Confirmas panel en React/Next.js o prefieres todo Flutter Web?

### 9.2 Funcionalidades Panel

| Módulo | Ajustador | Supervisor | Admin |
|--------|-----------|------------|-------|
| **Lista Casos** | ✅ Ver asignados | ✅ Ver todos | ✅ Ver todos |
| **Filtros** | ✅ Estado, fecha, severidad, inspector | ✅ + inspector, región | ✅ + todo |
| **Detalle Caso** | ✅ Completo + fotos + AR + IA | ✅ Solo lectura | ✅ Solo lectura |
| **Comentarios** | ✅ Escribir/leer internos | ✅ Leer | ✅ Leer |
| **Cambiar Estado** | ✅ Su flujo | ✅ Cualquiera | ✅ Cualquiera |
| **Asignar Inspector** | ❌ | ✅ | ✅ |
| **Bulk Actions** | ❌ | ✅ Aprobar/Rechazar masivo | ✅ |
| **Exportar** | ✅ PDF caso | ✅ Excel/PDF lista | ✅ Todo |
| **Reportes** | ❌ | ✅ KPIs, tiempos, fraude | ✅ Dashboard BI |
| **Usuarios** | ❌ | ❌ | ✅ CRUD + Roles |
| **Config IA** | ❌ | ❌ | ✅ Umbrales, reentrenar |

### 9.3 Stack Panel

| Capa | Tech |
|------|------|
| Framework | Next.js 14 (App Router) + TypeScript |
| UI | Tailwind CSS + shadcn/ui + TanStack Table |
| State | TanStack Query (React Query) + Zustand |
| Auth | NextAuth.js (JWT + refresh) |
| Charts | Recharts / Tremor |
| Export | SheetJS (Excel) + pdfmake (PDF) |
| Maps | Google Maps JS API |
| Deploy | Docker + GitHub Actions → VPS/Cloud Run |

---

## 10. Compartir: WhatsApp / Telegram

### 10.1 Flujo Compartir

```
Usuario (Inspector/Ajustador) → Botón "Compartir" en Caso
        │
        ▼
┌───────────────────────┐
│  Backend: POST        │
│  /casos/{id}/compartir│
│  → Genera JWT token   │
│  → Expiración 7 días  │
│  → URL: claimar.app/informe/{token}  │
└───────────┬───────────┘
            │
            ▼
┌───────────────────────┐
│  Devuelve: { url,     │
│  whatsapp_url,        │
│  telegram_url }       │
└───────────┬───────────┘
            │
            ▼
App/Web muestra botones:
  • WhatsApp → wa.me/?text=...
  • Telegram → t.me/share/url?url=...
  • Copiar enlace
  • Email (mailto:)
```

### 10.2 WhatsApp Business API vs Personal

| Aspecto | WhatsApp Business API | WhatsApp Personal / Link wa.me |
|---------|----------------------|--------------------------------|
| **Verificación Meta** | Requerida (2-4 semanas) | No |
| **Plantillas** | Pre-aprobadas obligatorias | Texto libre |
| **Límite mensajes** | Según tier (1K-100K+/día) | Ilimitado (usuario) |
| **Automatización** | Webhooks, plantillas, sesiones | Manual only |
| **Costo** | Por conversación (varía país) | Gratis |
| **Branding** | Nombre verificado, logo | Número personal |

### 10.3 Telegram Bot API

| Aspecto | Detalle |
|---------|---------|
| **Costo** | 100% Gratis |
| **Verificación** | Ninguna (crear bot con @BotFather en 1 min) |
| **Límites** | 30 msg/seg (más que suficiente) |
| **Funciones** | sendMessage, sendPhoto, sendDocument, inline keyboards, deep linking |
| **Deep link** | `https://t.me/ClaimARBot?start=caso_{token}` |

### 10.4 Decisión MVP (Semana 16)

> **❓ Q1**: ¿Empezamos con **Telegram Bot** (inmediato, gratis) y añadimos **WhatsApp Business API** post-semestre? ¿O necesitas WhatsApp desde el día 1?

### 10.5 Plantilla Mensaje (Ejemplo)

```
🚗 *ClaimAR - Informe Siniestro*

📋 Caso: SIN-2026-001234
🚙 Vehículo: Toyota Corolla 2022 (PCB-1234)
📍 Ubicación: Av. Universitaria, Loja
📅 Fecha: 15/11/2026 14:30
⚠️ Tipo: Choque entre vehículos
🎯 Severidad IA: GRAVE (87% confianza)

📄 Ver informe completo:
https://claimar.app/informe/eyJhbGciOiJIUzI1NiIs...

🤖 ClaimAR - Universidad Internacional del Ecuador
```

---

## 11. Offline & Sincronización

### 11.1 Estrategia Offline-First

```
┌────────────────────────────────────────────────────────────┐
│                     APP MÓVIL (SQLite)                     │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐        │
│  │ Casos Locales│  │ Fotos Locales│  │ Cola Sync   │        │
│  │ (Drift)     │  │ (File System)│  │ (WorkManager)│       │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘        │
│         │                │                │                │
│         ▼                ▼                ▼                │
│  ┌─────────────────────────────────────────────────────┐  │
│  │              SYNC ENGINE (Background)                │  │
│  │  1. Detecta conectividad (Connectivity + Network)   │  │
│  │  2. Si WiFi + batería > 20% → Sync automático       │  │
│  │  3. Si datos móviles → Solo cola, botón manual      │  │
│  │  4. Reintento exponencial (1m, 5m, 15m, 1h, 6h)     │  │
│  │  5. Resolución conflictos: server-wins + merge      │  │
│  └────────────────────────┬────────────────────────────┘  │
│                           │                                │
└───────────────────────────│────────────────────────────────┘
                            ▼
                 ┌─────────────────────┐
                 │   BACKEND API       │
                 │  /sync/batch        │
                 │  (upsert + diffs)   │
                 └─────────────────────┘
```

### 11.2 Cola de Sincronización (Local)

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `id` | INT PK | Autoincrement |
| `operation` | TEXT | 'CREATE' \| 'UPDATE' \| 'DELETE' \| 'UPLOAD_PHOTO' |
| `entity_type` | TEXT | 'case' \| 'photo' \| 'damage' |
| `entity_id` | TEXT | UUID local |
| `server_id` | TEXT | UUID servidor (null si CREATE) |
| `payload` | TEXT | JSON completo |
| `retry_count` | INT | Default 0 |
| `last_error` | TEXT | Nullable |
| `status` | TEXT | 'pending' \| 'syncing' \| 'synced' \| 'conflict' \| 'failed' |
| `created_at` | DATETIME | |
| `updated_at` | DATETIME | |

### 11.3 Resolución de Conflictos

| Conflicto | Regla |
|-----------|-------|
| Caso editado en móvil y web | **Server-wins** + notificar al inspector |
| Foto subida duplicada (mismo hash) | **Ignorar** (idempotente) |
| Estado caso cambiado por ajustador | **Server-wins** (autoridad) |
| Severidad IA recalculada | **Server-wins** (más datos) |

> **❓ Q10**: ¿Sync automática en background (WorkManager) + botón manual "Sincronizar ahora" visible siempre? ¿O solo manual?

---

## 12. Seguridad & Privacidad (LOPDP Ecuador)

### 12.1 Protección de Datos

| Dato | Tratamiento |
|------|-------------|
| Placa / VIN | **Hash SHA-256 + salt** en BD (no reversible) |
| Nombre/ Teléfono propietario | **Hash** o anonimizado; acceso solo ajustador/supervisor |
| Ubicación GPS | Precisión reducida en logs (redondeo 0.001° ≈ 100m) |
| Fotos | **Watermark invisible** (steganografía) + hash perceptual para fraude |
| Token JWT informe | Firma RS256, expiración 7 días, revocable |

### 12.2 Autenticación y Autorización

| Rol | Permisos (API) |
|-----|----------------|
| **Inspector** | CRUD propios casos, subir fotos, ver propio dashboard, AR móvil |
| **Ajustador** | READ todos casos, WRITE comentarios, cambiar estado, ver AR web, exportar PDF |
| **Supervisor** | READ todos, WRITE asignar inspector, bulk actions, reportes KPI |
| **Admin** | CRUD usuarios/roles, config IA, config sistema, auditoría completa |

### 12.3 Seguridad Técnica

- **HTTPS obligatorio** (TLS 1.3, certificado Let's Encrypt / Cloudflare)
- **JWT RS256** (clave rota cada 90 días) + Refresh tokens rotativos
- **Rate limiting**: 100 req/min/IP (API), 10 login/min/IP
- **CORS**: Solo dominios permitidos (`claimar.app`, `app.claimar.app`, `panel.claimar.app`)
- **Headers**: `Content-Security-Policy`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin`
- **Auditoría**: Todos los accesos a casos sensibles logrados en `audit_logs`
- **Backup**: PostgreSQL daily + Point-in-time recovery (WAL-G)

---

## 13. DevOps & Despliegue

### 13.1 Repositorios

```
claimar/
├── claimar-mobile/      # Flutter App (Android + Web)
├── claimar-api/         # FastAPI Backend
├── claimar-panel/       # Next.js Panel Ajustador
├── claimar-infra/       # Docker Compose, K8s, Terraform
├── claimar-ml/          # Modelos IA, entrenamientos, datasets
└── claimar-docs/        # Documentación, OpenAPI specs, diagramas
```

### 13.2 CI/CD Pipeline (GitHub Actions)

```yaml
# .github/workflows/ci.yml
on: [push, pull_request]
jobs:
  test-mobile:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter test --coverage
      - run: flutter analyze
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v4
        with: { name: apk, path: build/app/outputs/flutter-apk/*.apk }

  test-api:
    runs-on: ubuntu-latest
    services:
      postgres: { image: postgres:16, ports: [5432] }
      minio: { image: minio/minio, ports: [9000] }
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
      - run: pip install -r requirements.txt
      - run: pytest --cov=app --cov-fail-under=80
      - run: ruff check .
      - run: mypy app/

  test-panel:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
      - run: npm ci
      - run: npm run lint
      - run: npm run test -- --coverage
      - run: npm run build

  docker:
    needs: [test-mobile, test-api, test-panel]
    if: github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: docker/build-push-action@v5
        with: { context: ./claimar-api, push: true, tags: ghcr.io/claimar/api:${{ github.sha }} }
      - uses: docker/build-push-action@v5
        with: { context: ./claimar-panel, push: true, tags: ghcr.io/claimar/panel:${{ github.sha }} }
      - uses: docker/build-push-action@v5
        with: { context: ./claimar-mobile, push: true, tags: ghcr.io/claimar/web:${{ github.sha }} }

  deploy-staging:
    needs: docker
    runs-on: ubuntu-latest
    environment: staging
    steps:
      - run: ssh deploy@staging.claimar.app "docker compose pull && docker compose up -d"

  deploy-prod:
    needs: deploy-staging
    runs-on: ubuntu-latest
    environment: production
    steps:
      - run: ssh deploy@claimar.app "docker compose pull && docker compose up -d"
```

### 13.3 Entornos

| Entorno | URL API | URL Web | URL Panel | BD | Props |
|---------|---------|---------|-----------|-----|-------|
| **Local** | `http://localhost:8000` | `http://localhost:8080` | `http://localhost:3000` | Docker Postgres | `docker compose up` |
| **Staging** | `https://api-staging.claimar.app` | `https://staging.claimar.app` | `https://panel-staging.claimar.app` | VPS Postgres | Auto-deploy main |
| **Producción** | `https://api.claimar.app` | `https://claimar.app` | `https://panel.claimar.app` | VPS Postgres + Replica | Tag `v*` + approval |

### 13.4 Monitoreo

| Métrica | Herramienta | Alerta |
|---------|-------------|--------|
| API Health / Latencia | Prometheus + Grafana | > 500ms p95 |
| Error Rate | Sentry (API + Flutter) | > 1% 5min |
| DB Conexiones / Slow Queries | pg_stat_statements | > 80% pool |
| Sync Queue Length | Custom metric | > 100 pending |
| IA Inference Time | Custom metric | > 1s |
| Disk / Memory / CPU | Node Exporter | > 85% |

---

## 14. Riesgos & Mitigaciones

| # | Riesgo | Prob. | Impacto | Mitigación |
|---|--------|-------|---------|------------|
| R1 | Cliente aseguradora no responde | Alta | Alta | **Empresa ficticia validada** con entrevistas a peritos reales documentadas |
| R2 | API no lista / falla | Media | Alta | **Mock API desde Fase I** (Prism/MSW); app guarda local y sincroniza después |
| R3 | Sin datos reales daños etiquetados | Alta | Alta | **Datos sintéticos** (renders Blender) + Kaggle Car Damage + fotos controladas (taller convenio) |
| R4 | IA clasifica mal severidad | Alta | Media | **Solo apoyo**: mostrar siempre confianza; umbral bajo → "Requiere revisión humana" |
| R5 | AR falla en teléfonos sin ARCore | Media | Media | **Fallback**: editor táctil máscaras sobre foto (sin AR) |
| R6 | Sin conectividad en campo | Alta | Alta | **SQLite offline-first** + sync posterior automática + cola persistente |
| R7 | Exposición datos personales (LOPDP) | Media | Alta | **Datos ficticios** en prototipo, hash placa/VIN, roles estrictos, cifrado, consentimiento |
| R8 | Tiempo insuficiente | Alta | Alta | **Priorizar MVP**: 1) Registro 7 ángulos+GPS+offline, 2) IA 4 clases, 3) Sync+Panel, 4) Informe PDF. AR y fraude avanzado = **extensión post-semestre** |
| R9 | Integrante se retira | Baja | Alta | **Bus factor 2**: código en repo compartido, docs al día, pair programming módulos críticos |
| R10 | WhatsApp Business API no aprobada a tiempo | Media | Media | **Telegram Bot como primaria MVP**; WhatsApp post-semestre |
| R11 | Modelos 3D no listos para AR | Media | Media | **Placeholders genéricos** (cubos coloreados) para demo; modelos reales post-semestre |
| R12 | Flutter Web performance en móviles bajos | Media | Media | **WasmGC** + lazy loading + code splitting; probar en gama media/baja |

---

## 15. Cronograma por Fases

### Fase I — Semanas 1-5 (Entrega Semana 5)

| Semana | Entregable | Responsable | Materias |
|--------|------------|-------------|----------|
| 1 | Kickoff, cliente ficticio definido, entrevistas peritos documentadas | Todos | Prog. Móvil, Ing. Soft |
| 2 | Requisitos detallados, Historias de Usuario (Jira/GitHub Projects), Arquitectura v1 | Santiago + Derky | Ing. Soft, Est. Datos |
| 3 | Prototipo Figma: Login, Lista Casos, Registro 7 pasos, Detalle, AR | Yostin | Prog. Móvil |
| 4 | **App Flutter**: Login + Navegación + Lista Casos (mock) + Primer endpoint API `/health` | Yostin + Santiago | Prog. Móvil, Ing. Soft |
| 5 | **Entrega**: Demo app navegable + API mock + SRS v1 + Diagramas UML + Backlog priorizado | Todos | Prog. Móvil, Ing. Soft, Est. Datos |

**Criterios aceptación Fase I:** App compila, navega, login mock funciona, API responde `/health` y `/casos` (mock), docs en repo.

### Fase II — Semanas 6-10 (Entrega Semana 10)

| Semana | Entregable | Responsable | Materias |
|--------|------------|-------------|----------|
| 6 | Registro siniestro completo: Cámara guiada 7 ángulos + GPS auto + Formulario | Yostin | Prog. Móvil |
| 7 | SQLite Offline (Drift) + Cola Sync + WorkManager background | Yostin + Santiago | Prog. Móvil, Ing. Soft |
| 8 | **IA v1**: Detector partes (YOLO) + Clasificador severidad 4 clases + API `/ia/clasificar` | Derky | IA, Minería Datos |
| 9 | Notificaciones FCM (nuevo caso, cambio estado) + Sync automática WiFi | Santiago + Yostin | Prog. Móvil, Redes |
| 10 | **Entrega**: Flujo completo offline→online, IA clasifica fotos reales, notificaciones llegan, API documentada | Todos | Prog. Móvil, IA, Minería, Ing. Soft, Redes |

**Criterios aceptación Fase II:** Inspector registra caso offline, reconecta → sync → ajustador ve caso en panel, IA devuelve severidad + confianza.

### Fase III — Semanas 11-15 (Avance Interno)

| Semana | Entregable | Responsable | Materias |
|--------|------------|-------------|----------|
| 11 | **AR Móvil**: ARCore máscaras tiempo real + captura screenshot | Yostin + Derky | Prog. Móvil, IA |
| 12 | **Web Dashboard**: Flutter Web informe público + `<model-viewer>` AR partes + Gauge | Yostin | Prog. Móvil |
| 13 | **Panel Ajustador**: Next.js tabla + filtros + bulk + comentarios + export | Santiago | Ing. Soft, Redes |
| 14 | Fraude IA: hash perceptual duplicados + GPS sospechoso + daños previos + alertas | Derky | IA, Minería, Est. Datos |
| 15 | Informe PDF (backend + web), pruebas integradas, seguridad, optimización, docs finales | Todos | Todas |

### Semana 16 — Entrega Final

| Actividad | Responsable |
|-----------|-------------|
| App firmada (AAB) subida a Play Console **Prueba Interna** | Yostin |
| API en producción (staging → prod) | Santiago |
| Panel en producción | Santiago |
| Demo en vivo: Notificación → GPS → 7 fotos → AR → IA → Offline → Sync → Panel → PDF | Todos |
| Informe técnico (50+ páginas) + Defensa | Todos |

**Criterios éxito (demo vivo):**

*Fase 1 — autoinspección:*
1. ✅ Asegurado inicia sesión y reporta el siniestro (póliza, GPS, relato, 7 fotos)
2. ✅ IA muestra resultado preliminar: severidad + sugerencia de cobertura con motivo
3. ✅ Inspector recibe el reclamo en su bandeja y confirma o rectifica a la IA
4. ✅ Si hace falta, programa visita presencial (pasa a Fase 2)
5. ✅ Asegurado recibe notificación con el estado

*Fase 2 — inspección en campo:*
1. ✅ Inspector inicia sesión
2. ✅ Recibe push "Caso asignado"
3. ✅ Llega a ubicación → GPS automático
4. ✅ Captura 7 fotos guiadas < 5 min
5. ✅ Modo avión → app funciona, guarda local
6. ✅ IA muestra "GRAVE - 87% confianza"
7. ✅ AR móvil muestra máscaras en tiempo real
8. ✅ Reconecta → sync automática
9. ✅ Ajustador abre panel → ve informe completo
10. ✅ Cliente abre enlace → ve dashboard web + AR partes
11. ✅ Botón compartir → WhatsApp/Telegram funciona

---

## 16. ❓ Preguntas Pendientes (Checklist Interactivo)

> **Instrucciones:** Responde cada pregunta marcando `[x]` y añadiendo tu decisión. Las preguntas numeradas corresponden a los nodos amarillos ❓ en el [diagrama interactivo](claimar-diagrama.html).

### Q1: Canal Compartir Principal (MVP Semana 16)
- [ ] **Telegram Bot** (gratis, inmediato, sin verificación) — *Recomendado para MVP*
- [ ] **WhatsApp Business API** (requiere verificación Meta 2-4 sem, plantillas, costo)
- [ ] **Ambos desde día 1** (más esfuerzo)
- [ ] **Solo enlace copiar/pegar** (sin botones WA/TG)

**Decisión:** _________________________________________________

---

### Q2: Modelos 3D para AR (Partes Vehículo)
- [ ] **Genéricos (8-12 modelos .glb/.usdz)** — *Viable semana 16, reutilizables*
- [ ] **Específicos por marca/modelo/año** (cientos de modelos) — *Post-semestre*
- [ ] **Híbrido**: Genéricos para MVP, específicos para versiones futuras
- [ ] **Fotogrametría desde fotos inspector** (experimental, no viable MVP)

**Decisión:** _________________________________________________

---

### Q3: IA On-Device vs Server-Side
- [ ] **Híbrido (Recomendado)**: Detector partes on-device (ML Kit/TFLite) + Clasificador severidad + Anomalías server-side (Python)
- [ ] **Todo On-Device** (TFLite completo) — Offline total, pero modelo grande >50MB, menos precisión
- [ ] **Todo Server-Side** (FastAPI + PyTorch) — Mejor precisión, requiere conexión siempre
- [ ] **ML Kit solo** (clasificación imagen genérica) — No detecta partes específicas

**Decisión:** _________________________________________________

---

### Q4: Panel Ajustador/Supervisor Tecnología
- [ ] **React/Next.js + TypeScript** (Recomendado: tablas, bulk, exports, SEO)
- [ ] **Flutter Web** (Un codebase, pero tablas/exports limitados)
- [ ] **Híbrido**: Flutter Web para informe público + React para panel interno

**Decisión:** _________________________________________________

---

### Q5: Autenticación Web Informe Público
- [ ] **JWT en URL (Token firmado, exp 7 días)** — Público solo lectura, sin login — *Recomendado*
- [ ] **Login obligatorio** (cliente/ajustador externo con credenciales)
- [ ] **Mixto**: Público con token (solo lectura), Acciones requieren login
- [ ] **Magic Link email** (envía enlace temporal al email del cliente)

**Decisión:** _________________________________________________

---

### Q6: Object Storage (Fotos + Modelos 3D)
- [ ] **MinIO (Self-hosted, compatible S3, gratis)** — *Recomendado para MVP en VPS*
- [ ] **AWS S3** (Estándar, costo por GB/request)
- [ ] **Google Cloud Storage** (Integrado si usas Cloud Run)
- [ ] **Firebase Storage** (Fácil, caro a escala)
- [ ] **Local filesystem + Nginx** (Solo dev, no producción)

**Decisión:** _________________________________________________

---

### Q7: Color Semilla Tema Material 3
- [ ] **Azul Aseguradora** `#1565C0` / `#1E3A8A` (Confianza, profesional) — *Recomendado*
- [ ] **Verde** `#2E7D32` (Crecimiento, seguridad)
- [ ] **Naranja** `#E65100` (Urgencia, atención)
- [ ] **Otro:** `#_________` (Código hex)

**Decisión:** _________________________________________________

---

### Q8: Canales Notificación (Más allá de Push)
- [ ] **Solo Push (FCM)** — Gratis, inmediato, móvil — *MVP*
- [ ] **Push + Email** (SendGrid/Mailgun) — Para informes completados, reportes semanales
- [ ] **Push + Email + SMS** (Twilio) — Alto alcance, costo significativo
- [ ] **Webhook personalizado** (para integrar con sistemas cliente)

**Decisión:** _________________________________________________

---

### Q9: Generación Informe PDF
- [ ] **Híbrido (Recomendado)**: Backend (WeasyPrint/ReportLab) para PDF oficial + Flutter Web `printing` para "Descargar como PDF" simple
- [ ] **Solo Backend** (Python) — Control total, fuentes, layout complejo
- [ ] **Solo Flutter Web** — Reusa widgets visuales exactos, pero rendering canvas→PDF limitado
- [ ] **LaTeX + Pandoc** — Calidad editorial, curva aprendizaje

**Decisión:** _________________________________________________

---

### Q10: Estrategia Sincronización Offline
- [ ] **Híbrido (Recomendado)**: Auto en WiFi + batería >20% (WorkManager) + Botón manual "Sincronizar ahora" siempre visible
- [ ] **Solo Automática** (WorkManager periodic) — Menos control usuario
- [ ] **Solo Manual** (Botón) — Usuario decide cuándo gasta datos
- [ ] **Solo al abrir app** (Foreground sync) — Simple, puede retrasar

**Decisión:** _________________________________________________

---

### Q11: Librería AR Web
- [ ] **`<model-viewer>` + `model_viewer_plus` (Dart wrapper)** — Declarativo, WebXR + AR Quick Look automático, fácil — *Recomendado MVP*
- [ ] **Three.js vía `dart:js_interop`** — Control total, ecosistema maduro, más código bridge
- [ ] **`three_dart` (Dart puro)** — Sin bridge JS, pero menos features que Three.js
- [ ] **8th Wall (Pago)** — Robusto, multiplataforma, pero licencia costosa

**Decisión:** _________________________________________________

---

### Q12: Datasets Entrenamiento IA
- [ ] **Mixto (Recomendado)**: Kaggle Car Damage + COCO adaptado (entrenar) + Renders 3D Blender controlados (validar edge cases)
- [ ] **Solo Datasets Públicos** (Kaggle, COCO, Roboflow) — Gratis, real, pero ruido y gaps
- [ ] **Solo Renders 3D** (Blender) — Control total daños/iluminación/ángulos, requiere artista 3D
- [ ] **Solo Fotos Reales** (Taller convenio) — Más realista, pero lento recolectar/etiquetar

**Decisión:** _________________________________________________

---

### Q13: Backend Language/Framework (Confirmación)
- [ ] **Python FastAPI** (Async, OpenAPI auto, IA nativo, SQLAlchemy 2.0) — *Definido*
- [ ] **Node.js NestJS/Express** (TypeScript end-to-end con panel)
- [ ] **Go Gin/Fiber** (Performance, single binary)
- [ ] **Dart DartFrog/Shelf** (Mismo lenguaje Flutter)

**Decisión:** _________________________________________________

---

### Q14: Base de Datos (Confirmación)
- [ ] **PostgreSQL 16+** (Relacional, JSONB, PostGIS para GPS, maduro) — *Definido*
- [ ] **PostgreSQL + TimescaleDB** (Si hay series temporales masivas)
- [ ] **MongoDB** (Documentos, flexible schema)
- [ ] **SQLite (solo dev) + Postgres (prod)**

**Decisión:** _________________________________________________

---

### Q15: Hosting Producción
- [ ] **VPS (DigitalOcean/Hetzner/Contabo) + Docker Compose** — Control total, costo fijo ~$20-50/mes — *Recomendado MVP*
- [ ] **Google Cloud Run** (Serverless, escala a 0, pay-per-use)
- [ ] **AWS ECS/Fargate** (Enterprise, más complejo)
- [ ] **Kubernetes (GKE/EKS/DOKS)** — Overkill para MVP

**Decisión:** _________________________________________________

---

## 📎 Anexos

### A. Diagramas Mermaid (en `claimar-diagrama.html`)
- Arquitectura general (app ↔ API ↔ DB ↔ IA ↔ AR ↔ Web ↔ Panel)
- Flujo registro siniestro (7 pasos)
- Flujo sincronización offline
- Flujo compartir WhatsApp/Telegram
- Pipeline IA (Detector → Clasificador → Agregador → Anomalías)
- AR Móvil vs AR Web

### B. Historias de Usuario (Ejemplos)

| ID | Como... | Quiero... | Para... | Criterios Aceptación |
|----|---------|-----------|---------|---------------------|
| HU-00a | Asegurado | Reportar mi siniestro con formulario y 7 fotos guiadas | No esperar al inspector para iniciar el reclamo | Póliza elegida + tipo + GPS + relato + 7 ángulos válidos → reclamo en `pendiente_revision` |
| HU-00b | Asegurado | Ver un resultado preliminar y el estado de mi reclamo | Saber qué esperar | Muestra severidad IA + sugerencia de cobertura marcada como preliminar → notificación al revisarse |
| HU-00c | Inspector | Revisar reclamos de autoinspección y confirmar o rectificar a la IA | Resolver sin desplazarme cuando no hace falta | Bandeja ordenada por prioridad → confirmar / rectificar severidad y cobertura + nota → estado `revisado` o `visita_programada` |
| HU-01 | Inspector | Iniciar sesión con email/password | Acceder a mis casos asignados | Login exitoso → token JWT guardado → redirige a lista casos |
| HU-02 | Inspector | Recibir notificación push caso nuevo | Saber cuándo tengo trabajo | Push llega < 10s → abre app → caso en lista |
| HU-03 | Inspector | Capturar 7 fotos guiadas con GPS | Registrar evidencia completa | 7 ángulos válidos + GPS < 50m accuracy + timestamp ±2h |
| HU-04 | Inspector | Trabajar sin internet | Operar en talleres/zonas rurales | App funcional offline → datos en SQLite → sync al reconectar |
| HU-05 | Inspector | Ver AR daño en tiempo real | Ubicar daños visualmente | ARCore detecta plano → máscaras color por severidad → touch info |
| HU-06 | Ajustador | Ver informe web sin login | Revisar caso desde enlace | Token JWT válido → dashboard completo → AR partes funciona |
| HU-07 | Ajustador | Cambiar estado caso | Gestionar flujo trabajo | Estados válidos → auditoría registra → notifica inspector |
| HU-08 | Supervisor | Ver KPIs equipo | Gestionar productividad | Dashboard: casos/día, tiempo medio, % fraude alertas |
| HU-09 | Cliente | Recibir informe por WhatsApp | Ver estado su siniestro | Botón compartir → wa.me con enlace → abre dashboard web |
| HU-10 | Sistema | Detectar foto duplicada | Alertar posible fraude | pHash match > 90% → flag `foto_repetida` en caso |

### C. API Endpoints Principales (OpenAPI 3.0 en `claimar-api/docs/openapi.yaml`)

| Método | Endpoint | Descripción | Auth | Roles |
|--------|----------|-------------|------|-------|
| `POST` | `/auth/login` | Login email/password → access+refresh | No | - |
| `POST` | `/auth/refresh` | Refresh access token | Refresh | - |
| `GET` | `/casos` | Lista casos (paginado, filtros) | JWT | Inspector (own), Ajustador/Supervisor (all) |
| `POST` | `/casos` | Crear caso + fotos (multipart) | JWT | Asegurado (autoinspección), Inspector (campo) |
| `GET` | `/polizas/mias` | Pólizas y vehículos del asegurado | JWT | Asegurado |
| `GET` | `/revisiones/pendientes` | Bandeja de reclamos por revisar (prioridad) | JWT | Inspector |
| `POST` | `/casos/{id}/revision` | Confirmar / rectificar IA + nota + requiere visita | JWT | Inspector |
| `GET` | `/casos/{id}` | Detalle caso completo | JWT | Según rol |
| `PATCH` | `/casos/{id}` | Actualizar caso (estado, notas) | JWT | Ajustador/Supervisor |
| `GET` | `/casos/{id}/informe-web` | Datos para dashboard web (público) | Token URL | Público |
| `POST` | `/casos/{id}/compartir` | Genera token + URLs WA/TG | JWT | Inspector/Ajustador |
| `POST` | `/ia/clasificar` | Clasifica fotos → severidad + partes | JWT | Interno |
| `GET` | `/modelos/partes/{code}.glb` | Descarga modelo 3D parte | JWT / Público | Público |
| `POST` | `/sync/batch` | Sincronización batch offline | JWT | Inspector |
| `GET` | `/reportes/casos` | Export Excel/PDF | JWT | Supervisor/Admin |

---

## ✅ Próximos Pasos Inmediatos

1. **Responder checklist Q1-Q15** en este documento
2. **Confirmar stack** (Q3, Q4, Q13, Q14, Q15)
3. **Crear repositorios** GitHub (`claimar-mobile`, `claimar-api`, `claimar-panel`, `claimar-infra`)
4. **Configurar CI/CD base** (GitHub Actions + Docker)
5. **Levantar infra local** (`docker compose up` en `claimar-infra`)
6. **Sprint 1**: Login + Navegación + Lista Casos + API `/health` + `/casos` mock

---

**¿Listo para responder las preguntas y arrancar el Sprint 1?**