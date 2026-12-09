# ClaimAR · Lo que falta (tareas pendientes)

Revisión del repositorio al **9 de diciembre de 2026**, comparada con
[`CLAIMAR_PROJECT_SPEC.md`](CLAIMAR_PROJECT_SPEC.md) y con el enfoque actual del proyecto:

> **Fase 1 (prioridad):** el asegurado llena el formulario del reclamo y sube las fotos antes de
> que llegue el inspector. La IA sugiere cobertura y severidad. El inspector revisa, confirma o
> corrige a la IA, y va al sitio solo si hace falta.
> **Fase 2 (después):** inspección en campo centrada en el inspector (AR móvil, panel, etc.).

Cada tarea tiene un identificador, un responsable sugerido y una condición de "hecho" para que
se pueda marcar sin discusión. Responsables según el reparto del equipo: **Yostin** (app,
tema, navegación), **Santiago** (backend y datos), **Derki** (IA y cámara/AR).

---

## 1. Estado actual en una mirada

| Parte | Qué hay | Qué falta |
|-------|---------|-----------|
| **App Flutter** (`frontend/`) | Pantallas navegables de las dos fases: login con roles, pólizas, formulario, 7 fotos guiadas con cámara real, control de calidad (luz y nitidez), GPS por foto, resultado IA, bandeja del inspector, confirmar/rectificar, visita presencial, AR con modelo 3D, informe, notificaciones y sincronización. | Todo funciona con **datos simulados** (`MockRepository`): no hay llamadas HTTP, ni base local, ni notificaciones reales. La IA es aleatoria con semilla. |
| **API** (`claimar-api/`) | Solo el contrato **OpenAPI 3.0** y el visor Swagger. | **No existe el backend** (FastAPI + PostgreSQL). |
| **IA** (`claimar-ml/`, solo en la rama `derky`) | Pipeline YOLOv8‑seg de partes, motor de reglas, microservicio FastAPI `/detectar-partes`, pruebas, notebooks. | No está en `main`; falta el clasificador de severidad de 4 clases, el endpoint `/ia/clasificar` del contrato y la sugerencia de cobertura real. |
| **Panel ajustador / web informe** | Nada. | Es Fase 2 / semanas 12‑13 de la spec. |
| **CI/CD, despliegue** | Nada (no hay `.github/workflows`). | Ver tareas de infraestructura. |

### Ramas y PR abiertos

| Rama | Estado respecto a `main` | Acción |
|------|--------------------------|--------|
| `auditoria-s6` (PR #7) | 7 commits por delante, **sin conflictos** con `main`. Corrige issues #1 y #5 y protege rutas privadas. | Revisar y fusionar (tarea G‑1). |
| `derky` | 5 commits propios y 6 de `main` que no tiene. **Choca con `main`** (tema, pantallas, README, spec). Trae ~80 MB de binarios (`best.pt`, `last.pt`, `yolov8n-seg.pt`, `mlflow.db`, `runs/`). | Limpiar y fusionar en partes (tarea G‑2). |
| `ia` | Subconjunto viejo de `derky` (1 commit). | Borrar cuando `derky` esté fusionada. |

### Issues abiertos

| # | Título | Cubierto por |
|---|--------|--------------|
| 1 | Ruta con id inexistente cierra la app | PR #7 |
| 2 | Migrar navegación a go_router con redirect y errorBuilder | Tarea A‑3 |
| 3 | Usar Provider para el repositorio y la sesión | Tarea A‑2 |
| 4 | Extraer view models de las pantallas de más de 250 líneas | Tarea A‑4 |
| 5 | Panel de lista con ancho fijo de 400 en tableta | PR #7 |
| 6 | Prueba de un view model con repositorio falso | Tarea A‑4 |

---

## 2. Tareas

Orden recomendado: **G → B → C → A → D → E**, y Fase 2 (F) solo cuando la Fase 1 funcione de
punta a punta con datos reales.

### G. Ordenar el repositorio (primero, es rápido)

- [ ] **G‑1 · Fusionar la auditoría S6** — *Yostin*
  Revisar y fusionar el PR #7 (`auditoria-s6`). Cierra los issues #1 y #5.
  *Hecho cuando:* `main` contiene los 7 commits y `flutter analyze` / `flutter test` pasan.
- [ ] **G‑2 · Traer el trabajo de IA de la rama `derky` sin romper `main`** — *Derki (con Yostin)*
  - Rebasar `derky` sobre `main` y resolver conflictos en `frontend/lib/` quedándose con la
    versión de `main` (tema y auditoría) salvo cambios de IA intencionales.
  - Sacar de Git los pesos y artefactos: `*.pt`, `mlflow.db`, `runs/`, `yolo_carparts_baseline/`
    (agregarlos a `.gitignore` y guardarlos en Drive, Git LFS o DVC remoto).
  - Borrar archivos sueltos: `cat` (vacío) y `ListaModular.java` (no es del proyecto).
  *Hecho cuando:* `claimar-ml/` está en `main`, el repo no tiene binarios de modelos y la app compila.
- [ ] **G‑3 · Limpiar la raíz** — *Yostin*
  `api_ficha_tmp/` y `Ficha_API_REST_LSEC_Yostin_Ruiz.docx` son de otra tarea; moverlos fuera del
  repo o a `docs/`. Borrar la rama `ia` después de G‑2.
- [ ] **G‑4 · Actualizar la tabla de módulos de la spec** — *Todos*
  La tabla 2.2 de la spec marca como "Pendiente" cosas que ya existen en la app (cámara real,
  7 ángulos, cola sin conexión). Ponerla al día y responder las preguntas Q1‑Q15 que sigan abiertas.

### B. Backend mínimo para la Fase 1 — *Santiago*

Implementar en FastAPI + PostgreSQL lo que el contrato `claimar-api/docs/openapi.yaml` ya define.

- [ ] **B‑1 · Proyecto base**: FastAPI, Docker Compose con PostgreSQL, migraciones (Alembic),
  `/health`. *Hecho cuando:* `docker compose up` levanta API + BD y `/health` responde 200.
- [ ] **B‑2 · Modelo de datos** de la spec §4.1: usuarios/roles, pólizas (con `covered_types` y
  exclusiones), vehículos, casos, fotos, daños, revisiones. Semilla con los mismos datos del
  `MockRepository` para que la demo no cambie.
- [ ] **B‑3 · Autenticación**: `/auth/login` y `/auth/refresh` con JWT y roles
  (asegurado, inspector, ajustador, supervisor, admin). Contraseñas con hash.
- [ ] **B‑4 · Pólizas del asegurado**: `GET /polizas/mias`.
- [ ] **B‑5 · Reclamos**: `POST /casos` (formulario + ubicación), `GET /casos`, `GET /casos/{id}`,
  subida de las 7 fotos con hora y GPS (almacenamiento local o MinIO, ver Q6).
- [ ] **B‑6 · Revisión del inspector**: `GET /revisiones/pendientes` ordenada por prioridad
  (severidad + alertas) y `POST /casos/{id}/revision` (confirmar o rectificar, notas, visita).
  Regla de negocio: **ningún caso queda aprobado sin una revisión humana**.
- [ ] **B‑7 · Sincronización**: `POST /sync/batch` idempotente (por `client_id`) para la cola offline.
- [ ] **B‑8 · Pruebas** de los endpoints anteriores (pytest) y validación del contrato con
  `npx @redocly/cli lint claimar-api/docs/openapi.yaml`.

### C. IA de la Fase 1 — *Derki*

- [ ] **C‑1 · Severidad en 4 clases** (Leve, Moderado, Grave, Pérdida total) con confianza, a partir
  de las fotos. Reportar matriz de confusión y F1 por clase (spec §5.2).
- [ ] **C‑2 · Detector de partes** (ya hay YOLOv8‑seg): mapear sus clases a las 8 partes genéricas
  del catálogo de la spec §4.2 y devolverlas por caso.
- [ ] **C‑3 · Sugerencia de cobertura**: motor de reglas (tipo de siniestro frente a coberturas y
  exclusiones de la póliza + coherencia relato‑fotos + alertas) que devuelva
  *Probablemente cubierto / Probablemente no cubierto / Requiere revisión* **con el motivo**.
  Hoy esa regla vive simulada en `MockRepository._suggestCoverage`; usarla como especificación.
- [ ] **C‑4 · Alertas para el inspector**: fotos repetidas (hash perceptual), GPS lejos del lugar
  declarado, fotos de galería sin metadatos.
- [ ] **C‑5 · Exponer `/ia/clasificar`** tal como está en el contrato (el servicio actual expone
  `/detectar-partes`) y conectarlo al backend para que al crear un caso se analice solo.
- [ ] **C‑6 · Datos**: pólizas sintéticas (50‑100) y un set pequeño de casos reales de 7 fotos para
  validar el flujo completo. Ojo: en el dataset de Kaggle `Max_coverage` y `Amount` filtran la
  respuesta (fuga de datos); no usarlos como variables.

### A. App Flutter conectada a datos reales — *Yostin*

- [ ] **A‑1 · Capa de datos real**: un `ApiRepository` con la misma interfaz que `MockRepository`
  (login, pólizas, crear caso, subir fotos, analizar, bandeja, revisión), con `http` o `dio`.
  Mantener el mock para pruebas y demos sin red.
- [ ] **A‑2 · Inyección del repositorio y la sesión** (issue #3), en lugar del singleton
  `MockRepository.instance`. Así se cambia mock ↔ API sin tocar pantallas.
- [ ] **A‑3 · Navegación con guardas** (issue #2): `go_router` con `redirect` por sesión y rol y
  `errorBuilder`, o justificar seguir con `Navigator` ahora que PR #7 ya protege las rutas.
- [ ] **A‑4 · View models** (issues #4 y #6) para las pantallas de más de 250 líneas
  (`guided_camera_screen`, `car_scan_screen`, `case_registro_screen`, `case_detail_screen`,
  `cases_list_screen`, `review_inbox_screen`) con una prueba usando repositorio falso.
- [ ] **A‑5 · Cola sin conexión persistente**: hoy la cola de fotos vive en memoria y se pierde al
  cerrar la app. Guardarla en SQLite (Drift, spec §7.4) y reintentar al volver la señal.
- [ ] **A‑6 · Estado del reclamo para el asegurado**: pantalla de seguimiento que lea el estado
  real (enviado → analizado → revisado / visita programada) y muestre la decisión del inspector.
- [ ] **A‑7 · Estados vacío / cargando / error** con datos reales en toda lista y formulario
  (regla 6 de `AGENTS.md`), incluidos errores de red y sesión vencida.

### D. Notificaciones — *Santiago + Yostin*

- [ ] **D‑1 · Push con FCM**: "reclamo recibido", "análisis IA listo", "inspector revisó tu
  reclamo", "visita programada", "nuevo reclamo en bandeja" (inspector).
- [ ] **D‑2 · Pantalla de notificaciones** leyendo del backend en vez del mock.

### E. Calidad, seguridad y entrega

- [ ] **E‑1 · CI en GitHub Actions**: `flutter analyze`, `flutter test`, lint del OpenAPI y pytest
  de backend e IA en cada PR (spec §13.2).
- [ ] **E‑2 · Seguridad básica (LOPDP)**: HTTPS, tokens con expiración, fotos solo visibles para el
  dueño y el personal asignado, consentimiento de datos en el primer uso (spec §12).
- [ ] **E‑3 · Prueba de punta a punta de la Fase 1** (demo de la spec, criterios 1‑5): el asegurado
  reporta con 7 fotos → la IA sugiere → el inspector confirma o corrige → el asegurado recibe el
  estado. Grabar video como respaldo de la defensa.
- [ ] **E‑4 · Build firmado** (AAB) en Play Console, prueba interna (semana 16).
- [ ] **E‑5 · Documentación final**: README con cómo levantar backend + IA + app, y el informe técnico.

### F. Fase 2 (después de la Fase 1)

- [ ] **F‑1 · Inspección en campo**: el inspector completa el caso en sitio con la cámara guiada
  (reusar la de la Fase 1) cuando la revisión pide visita.
- [ ] **F‑2 · AR móvil** con ARCore: máscaras por severidad sobre las partes (hoy es el modelo 3D
  con `model_viewer_plus`).
- [ ] **F‑3 · Web de informe público** (Flutter Web + `<model-viewer>`) con enlace con token.
- [ ] **F‑4 · Panel ajustador/supervisor** (Next.js): tabla, filtros, acciones en bloque, exportar.
- [ ] **F‑5 · Compartir** por WhatsApp/Telegram con enlace al informe.
- [ ] **F‑6 · Informe PDF** generado en el backend.

---

## 3. Fuera de alcance este semestre

Igual que en la spec: aprobar o rechazar reclamos automáticamente, calcular indemnizaciones o
costos de reparación, integrarse con aseguradoras reales, detectar fraude con certeza y
siniestros no vehiculares. **La IA sugiere; la decisión la toma una persona.**
