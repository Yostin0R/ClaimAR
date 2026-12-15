# ClaimAR 2.0 — Arquitectura maestra

Estado: propuesta de arquitectura objetivo, pendiente de aprobación y auditoría del repositorio.
Fecha: 2026-12-15.
Alcance: aplicación móvil de gestión y evaluación asistida de siniestros vehiculares.

## 1. Producto y principios

ClaimAR permite al asegurado registrar un siniestro, consultar pólizas, capturar evidencias guiadas y consultar su estado. El perito revisa las sugerencias de IA, corrige resultados y determina si requiere inspección presencial. La IA no aprueba ni rechaza indemnizaciones, no determina fraude ni pérdida total definitiva y no calcula pagos o reparaciones definitivas.

Principios: mobile-first, offline-first, seguridad y privacidad desde el diseño, supervisión humana, accesibilidad, modularidad, interoperabilidad, observabilidad, viabilidad económica, KISS, YAGNI y Ponytail. Priorizar funcionalidades completas sobre cantidad de tecnologías.

## 2. Stack objetivo

| Área | Tecnología | Condición |
| --- | --- | --- |
| Móvil | Flutter, Dart, Material 3 | Conservar implementación existente |
| Android | Kotlin, CameraX, Keystore, WorkManager | Código nativo solo ante necesidad comprobada |
| Estado y navegación | Riverpod o Provider, GoRouter | Auditar antes de migrar; no duplicar gestores |
| Red | Dio, REST, OpenAPI | Contratos versionados |
| Persistencia móvil | Drift, SQLite cifrado (SQLCipher o equivalente compatible) | Probar integración y recuperación |
| Archivos móviles | Directorio privado, cifrado autenticado, secure storage | Claves protegidas por plataforma |
| Backend | C#, ASP.NET Core LTS, EF Core, Npgsql | Propuesta; confirmar capacidad del equipo frente a FastAPI |
| Datos | PostgreSQL | Fuente de verdad empresarial |
| Evidencias | Object Storage privado compatible con S3 | Proveedor y región pendientes |
| Identidad | OIDC/OAuth 2.0, Authorization Code + PKCE, JWT | Proveedor mantenido, no protocolo casero |
| Trabajos | .NET Worker, cola durable PostgreSQL | Sin broker adicional inicialmente |
| ML | Python, FastAPI, YOLO, PyTorch, OpenCV, DVC | Reutilizar trabajo existente y revisar licencias |
| IA local | ML Kit, LiteRT u ONNX Runtime | Opcional tras mediciones |
| Notificaciones | Firebase Cloud Messaging | Mensajes sin datos sensibles |
| Infraestructura | Linux, Docker Compose, Caddy | Piloto; producción según riesgo |
| Observabilidad | OpenTelemetry, logs estructurados | Redacción de datos personales |
| CI/CD | GitHub Actions | Pruebas y seguridad obligatorias |
| Futuro | ARCore, Swift/ARKit, React + TypeScript | Fase 2, no dependencia del MVP |

## 3. Arquitectura y límites

```mermaid
flowchart TD
 M[Flutter: asegurado y perito] -->|HTTPS REST| A[API ASP.NET Core]
 M --> L[SQLite y archivos cifrados]
 A --> P[(PostgreSQL)]
 A -->|Autoriza carga| M
 M -->|URL firmada| S[Object Storage privado / cuarentena]
 W[Worker durable] --> P
 W --> S
 W --> I[FastAPI ML privado]
 W --> F[FCM]
```

Monolito modular para negocio, worker separado y servicio ML privado. Solo la API y los puntos de acceso autorizados al almacenamiento/identidad se exponen según necesidad. ML no accede directamente a la base empresarial; recibe evidencias autorizadas y devuelve resultados técnicos. El backend aplica reglas de cobertura, autorización y estados. No incorporar microservicios por dominio, Kubernetes, Kafka, Redis, GraphQL, blockchain o WebSockets sin evidencia de necesidad.

## 4. Estructura objetivo del monorepositorio

```
claimar/
├── AGENTS.md
├── .cerebro
├── CLAIMAR_ARCHITECTURE.md
├── README.md
├── CONTRIBUTING.md
├── SECURITY.md
├── CHANGELOG.md
├── .gitignore
├── .editorconfig
├── .env.example
├── compose.yaml
├── Makefile
├── skills-lock.json
├── apps/
│   ├── mobile/
│   │   ├── android/
│   │   ├── assets/{fonts,images,icons,models}/
│   │   ├── lib/
│   │   │   ├── main.dart
│   │   │   ├── app/{router,bootstrap.dart,app.dart}
│   │   │   ├── core/{config,network,database,security,storage,platform,services,errors,utils}/
│   │   │   ├── design_system/{theme,tokens,components,layouts,accessibility}/
│   │   │   ├── features/{auth,home,policies,claims,camera,evidence,assessment,inspection,offline_sync,notifications,settings,augmented_reality}/
│   │   │   ├── shared/{models,widgets}/
│   │   │   └── l10n/
│   │   ├── test/{unit,widget,golden,security}/
│   │   ├── integration_test/
│   │   ├── tool/
│   │   ├── pubspec.yaml
│   │   ├── pubspec.lock
│   │   ├── analysis_options.yaml
│   │   └── l10n.yaml
│   └── dashboard/ (futuro)
├── services/
│   ├── backend/
│   │   ├── ClaimAR.sln
│   │   ├── global.json
│   │   ├── Directory.Build.props
│   │   ├── Directory.Packages.props
│   │   ├── src/
│   │   │   ├── ClaimAR.Api/{Endpoints,Middleware,Authorization,Configuration}/
│   │   │   ├── ClaimAR.Core/{Auth,Organizations,Users,Policies,Vehicles,Claims,Evidence,Assessments,Reviews,Notifications,Synchronization,Privacy,Audit}/
│   │   │   ├── ClaimAR.Infrastructure/{Persistence,Identity,Storage,Encryption,Messaging,MachineLearning}/
│   │   │   └── ClaimAR.Worker/Jobs/
│   │   ├── tests/{ClaimAR.UnitTests,ClaimAR.IntegrationTests,ClaimAR.SecurityTests}/
│   │   └── Dockerfile
│   └── ml/
│       ├── src/claimar_ml/
│       ├── configs/
│       ├── data/
│       ├── notebooks/
│       ├── scripts/
│       ├── tests/
│       ├── dvc.yaml
│       ├── params.yaml
│       ├── pyproject.toml
│       └── Dockerfile
├── contracts/openapi/{public-api.yaml,ml-internal-api.yaml}
├── infra/{compose,proxy,storage,security,monitoring,scripts}/
├── docs/{product,architecture,security,privacy,operations,ml,academic}/
├── tools/telegram_bot/
├── .github/workflows/
├── .agents/skills/
├── .codex/
└── .vscode/
```

Las llaves agrupan rutas, no son nombres literales. Crear carpetas únicamente cuando exista código útil. Migrar `frontend/`, `claimar-api/docs/` y `claimar-ml/` incrementalmente; preservar historial, pruebas, traducciones y activos. Revisar duplicados GLB y archivos académicos ajenos antes de moverlos. No borrar trabajo sin autorización. No versionar secretos, fotos reales, bases de datos, pesos pesados ni artefactos generados.

## 5. Frontend móvil

Feature-first + MVVM + Repository. Cada funcionalidad compleja separa `presentation/` (pantallas, estado), `domain/` (modelos y reglas) y `data/` (repositorio, DTO y fuentes local/remota). No forzar capas en pantallas simples. Mantener mocks exclusivamente para pruebas y demos explícitas. Repositorios inyectables, estados loading/empty/error/success y cancelación de solicitudes.

Dependencias candidatas: `flutter_riverpod`, `go_router`, `dio`, `drift`, integración SQLCipher, `json_serializable`, `freezed` cuando aporte valor, `flutter_secure_storage`, `cryptography`, `camera`, `geolocator`, `workmanager`, `local_auth`, `firebase_messaging`, `path_provider`, `uuid` y `pigeon`. Verificar mantenimiento, licencia, compatibilidad, vulnerabilidades y tamaño antes de adoptar. Kotlin para necesidades de hardware no cubiertas por plugins; Swift solo al habilitar iOS.

Diseño: conservar Inter, semilla #0F2C59, Material 3, tema claro/oscuro, tokens centralizados, español/inglés ARB, SafeArea, escalado de texto, orientación horizontal y tabletas. Conservar breakpoints existentes hasta validación. Objetivos táctiles preferentemente 48 dp, TalkBack, contraste WCAG 2.2 AA como referencia, reducción de movimiento y mensajes accionables. No codificar colores ni textos traducibles directamente en pantallas. Diseñar para usuarios bajo estrés y dispositivos económicos.

## 6. Backend

API: HTTP, validación y autorización. Core: casos de uso y reglas. Infrastructure: EF Core, identidad, almacenamiento e integraciones. Worker: tareas persistentes. Dependencias hacia Core, sin referencias circulares. Usar consultas parametrizadas, transacciones, restricciones, paginación, control de concurrencia y errores centralizados. HttpClientFactory, SDK S3, validación nativa o FluentValidation, xUnit y Testcontainers.

Identidad: OIDC PKCE con navegador del sistema, tokens de acceso breves, rotación de refresh tokens y revocación. Validar firma, issuer, audience y expiración. MFA para personal privilegiado antes del piloto. Autorización por rol, organización, propietario, asignación y estado; nunca confiar en permisos del cliente. No construir OAuth propio.

## 7. PostgreSQL

Tablas candidatas: users, organizations, organization_memberships, vehicles, policies, policy_coverages, claims, claim_status_history, claim_photos, photo_derivatives, assessments, detected_damages, model_versions, reviews, inspection_assignments, notifications, device_tokens, jobs, idempotency_keys, audit_events. Sesiones según proveedor de identidad; solicitudes de privacidad según necesidad.

UUID, TIMESTAMPTZ UTC, claves foráneas, índices medidos, restricciones de unicidad, migraciones reproducibles. RLS como defensa adicional con roles no propietarios sin BYPASSRLS y contexto de tenant transaccional; probar aislamiento y pooling. Cifrado selectivo de PII con claves externas y rotación. Evitar almacenar datos duplicados sin necesidad. No almacenar imágenes Base64 ni binarios grandes en la BD.

## 8. Evidencias digitales

Siete fotos: frontal, posterior, lateral izquierdo, lateral derecho, dos detalles de daño y VIN o placa; contexto adicional opcional. Registrar hora, precisión GPS cuando disponible, tipo de evidencia y UUID. GPS y metadatos del cliente son señales no verificadas. No exigir capturas en situaciones inseguras.

Buckets privados separados por entorno y finalidad: cuarentena, originales, derivados, backups y artefactos ML. Claves opacas `organizations/<uuid>/claims/<uuid>/originals/<uuid>.jpg`; nunca cédulas, placas o nombres. No asumir que un prefijo es una barrera de autorización.

Flujo:
1. Capturar, evaluar nitidez e iluminación y guardar en almacenamiento privado cifrado; minimizar archivos temporales en claro.
2. Persistir metadatos y cola local; reconciliar archivos huérfanos tras cierres inesperados.
3. API autoriza una carga específica con límites, identificador y URL firmada de corta duración.
4. Subir a cuarentena; validar tamaño, firma real del formato, dimensiones, decodificación segura y límites contra imágenes maliciosas.
5. Calcular SHA-256 en servidor, fijar versión exacta del objeto validado y promover sin permitir sobrescritura del original. Evitar carreras entre validación y promoción.
6. Confirmar metadatos y estado durable; reconciliar fallos entre almacenamiento y BD. No simular atomicidad distribuida.
7. Generar miniaturas y derivados con EXIF minimizado; preservar original recibido según política aprobada.
8. Limpiar copia local solo tras confirmación remota verificable y política de retención.

Cifrado en tránsito y reposo, acceso de mínimo privilegio, URLs de lectura temporales emitidas tras autorización, auditoría, límites de carga y cuota, backups independientes, retención y eliminación controlada. URLs firmadas son credenciales portadoras: no registrar ni compartir. Hash demuestra integridad desde su cálculo, no autenticidad de la escena. No prometer cadena de custodia legal sin validación especializada.

## 9. Offline-first

SQLite cifrado es fuente inmediata para UI; servidor es autoridad del negocio. Borradores y cola durable por cuenta, UUID `client_id`, dependencias entre operaciones, estados pendiente/en curso/confirmado/error recuperable/error permanente. Reintentos exponenciales con jitter y límites; respetar Retry-After. No reintentar indiscriminadamente errores 4xx. Idempotencia por organización, actor y operación, con huella de solicitud y respuesta persistida; rechazar reutilización con contenido distinto. Control de versiones para conflictos; nunca sobrescribir revisión humana silenciosamente.

WorkManager es oportunista, no garantiza ejecución inmediata; ofrecer sincronización manual y visible. Recuperar tras reinicio, cierre, falta de espacio, pérdida de red y expiración de sesión. Aislar cuentas; al cerrar sesión bloquear borradores pendientes y aplicar política explícita de conservación/eliminación. No permitir login offline inicial sin credenciales verificadas. Definir ventana de acceso offline y riesgo de revocación diferida.

## 10. ML y cámara

Conservar detector de partes existente y auditarlo. Completar clasificación Leve, Moderado, Grave y posible Pérdida total (preliminar). IA devuelve partes, severidad, confianza, versión de modelo, advertencias y evidencia insuficiente. Backend aplica reglas de cobertura: probable sí/no/revisión con explicación. Perito confirma o corrige. Si ML falla o confianza es baja, revisión manual sin perder evidencias.

Datasets autorizados, separación por vehículo/siniestro para evitar fuga, evitar variables que revelen etiquetas (p. ej. Max_coverage y Amount), métricas por clase, F1, recall, precisión, mAP para detección, matriz de confusión, calibración y pruebas en condiciones reales. DVC, hashes, versiones y procedencia de pesos; no cargar modelos no confiables. Revisar licencias Ultralytics/YOLO, pesos y datasets. No entrenar automáticamente con datos de clientes.

IA local opcional: calidad, encuadre, OCR con confirmación humana; medir memoria, batería, temperatura y latencia. ARCore y GLB para fase 2, con alternativa sin AR. GPS contextual, nunca rastreo continuo.

## 11. Contratos API propuestos

Prefijo público `/api/v1`; reconciliar con OpenAPI existente antes de cambiar rutas. `GET /health` y `/ready` con información mínima. Identidad según proveedor.

| Método | Ruta relativa | Resultado esperado |
| --- | --- | --- |
| GET | /usuarios/me | 200 perfil |
| GET | /polizas/mias | 200 lista paginada |
| GET | /polizas/{id} | 200 póliza |
| POST | /casos | 201 borrador |
| GET | /casos | 200 lista paginada |
| GET | /casos/{id} | 200 detalle |
| PATCH | /casos/{id} | 200 borrador actualizado |
| POST | /casos/{id}/fotos/iniciar | 201 autorización de carga |
| POST | /casos/{id}/fotos/{foto_id}/confirmar | 202 validación pendiente |
| GET | /casos/{id}/fotos | 200 evidencias |
| GET | /casos/{id}/fotos/{foto_id}/acceso | 200 acceso temporal |
| DELETE | /casos/{id}/fotos/{foto_id} | 204 si borrador y permitido |
| POST | /casos/{id}/enviar | 202 procesamiento |
| GET | /casos/{id}/analisis | 200 estado/resultado |
| GET | /revisiones/pendientes | 200 lista autorizada |
| POST | /casos/{id}/revision | 201 revisión |
| POST | /sync/batch | 200 resultados por operación |
| GET | /notificaciones | 200 lista |
| PATCH | /notificaciones/{id} | 200 actualización |
| POST | /dispositivos | 201 registro |

ML privado: `GET /health`, `GET /ready`, `POST /internal/v1/assessments`, `GET /internal/v1/models`; autenticación entre servicios, timeout, límites y reintentos controlados. Worker durable invoca inferencia fuera de petición móvil.

OpenAPI debe definir cuerpos exactos, DTO, ejemplos, permisos, errores, paginación y compatibilidad. Esta tabla no sustituye el contrato. Errores RFC 9457, ejemplo:
```json
{"type":"urn:claimar:error:validation","title":"Error de validación","status":422,"code":"VALIDATION_ERROR","detail":"Uno o más campos son inválidos.","trace_id":"a97e65c8d9f44b21"}
```
400 formato inválido, 401 no autenticado, 403 no autorizado (404 cuando corresponda ocultar existencia), 409 conflicto, 413 tamaño, 415 formato, 422 validación semántica, 429 límite, 503 dependencia indisponible. Nunca devolver trazas internas ni secretos.

## 12. Seguridad y privacidad

Clasificar PII, datos contractuales, ubicación, evidencias y secretos según riesgo; no asumir que todo constituye categoría especial legal. Aplicar minimización, finalidad, acceso mínimo, TLS 1.2+, cifrado autenticado AES-GCM o equivalente mantenido, gestión y rotación de claves, backups cifrados, segregación de ambientes y auditoría de accesos/cambios. Contraseñas gestionadas por IdP; si excepcionalmente se gestionan directamente, usar hash adaptativo mantenido (Argon2id). No inventar criptografía. No guardar tokens en SharedPreferences, secretos en APK o Git, ni PII en logs. Excluir archivos sensibles de backups personales; proteger capturas de pantalla selectivamente; biometría es desbloqueo local, no autorización del servidor. Root/Play Integrity son señales, no controles únicos.

Referencias de ingeniería: OWASP MASVS/MASTG, ASVS, API Security Top 10, STRIDE, ISO 27001/27701 como referencia, no certificación. Modelar amenazas: acceso horizontal, aislamiento tenant, URLs filtradas, cargas maliciosas, replay, pérdida de dispositivo, abuso de IA, secretos, dependencias y operadores privilegiados.

Ecuador: evaluar LOPDP y normativa aplicable, responsables/encargados, base jurídica, aviso, derechos, registro de tratamientos, evaluación de impacto cuando corresponda, transferencias internacionales, proveedores, retención, eliminación, conservación legal e incidentes. Validar con asesoría competente antes de datos reales. No fijar plazos legales sin revisión. No enviar datos reales a herramientas IA externas, notebooks públicos, Telegram ni entornos de prueba. FCM solo aviso genérico; consultar detalle autenticado.

## 13. Infraestructura y operación

Development/testing/staging/production separados, credenciales y buckets independientes; datos sintéticos fuera de producción salvo excepción formal. Compose para desarrollo/piloto, Caddy HTTPS, API y worker, PostgreSQL y ML en red privada. Object Storage y backups independientes. Proveedores candidatos: S3/R2/B2, PostgreSQL administrado RDS/Neon/Supabase, VPS Linux, Keycloak o IdP administrado. Seleccionar por región, soporte, costo total, SLA, salida y protección de datos; no por gratuidad. Servidor único es punto de fallo; producción requiere evaluación de redundancia, restauración, capacidad y soporte. Medir CPU/GPU antes de contratar.

Secretos fuera de imágenes y repositorio, contenedores no root cuando viable, permisos mínimos, versiones fijadas, health/readiness, límites de recursos, firewall y actualizaciones. OpenTelemetry, métricas de latencia, errores, cola, almacenamiento, inferencia, costos y backups. Logs sin PII ni URLs firmadas. Runbooks de despliegue, rollback, restauración e incidentes. RPO inicial 24 h y RTO 4 h son hipótesis de piloto, no SLA; ajustar según riesgo de pérdida de evidencia. Probar restauración de BD y objetos coherentes.

## 14. Viabilidad económica y rendimiento

Ejemplo ilustrativo: 1.000 reclamos/mes × 7 fotos × 2 MB × 12 meses = 168 GB originales; derivados de 0,3 MB/foto = 25,2 GB; una copia de originales = 168 GB; total 361,2 GB decimales. A USD 0,023/GB-mes, almacenamiento ~USD 8,31/mes al final del periodo. Con servidor/BD hipotético USD 25 e inferencia USD 15: ~USD 48,31/mes. No es cotización ni presupuesto completo: faltan solicitudes, egress, identidad, soporte, impuestos, personal, auditorías y redundancia. Medir costo por reclamo y crecimiento.

Objetivos iniciales: 60 FPS, arranque frío <3 s, API habitual p95 <500 ms bajo carga definida. Medir en dispositivos físicos de gama baja/media, no prometer sin pruebas. Decodificar imágenes al tamaño de vista, paginar, liberar cámara, limitar GPS, usar isolates para CPU, optimizar consultas y concurrencia ML. Mantener compatibilidad con versiones móviles desplegadas.

## 15. Integraciones y alertas

FCM: notificaciones genéricas. Crashlytics opcional: redacción y evaluación de privacidad. Mapas: evaluar proveedor y políticas de tiles, evitar transmitir ubicación innecesaria. Telegram bot: solo alertas operativas sin PII. DVC: remotos privados. Aseguradoras: integración futura autorizada y contractual.

Asegurado: offline, calidad de foto, GPS no disponible, evidencias incompletas, poco espacio, sesión vencida, error de sync, actualización. Perito: baja confianza, similitud o inconsistencias de evidencia, gravedad aparente, cobertura incierta, revisión concurrente; nunca etiquetar fraude definitivo. Operaciones: BD/storage caídos, backups fallidos, cola acumulada, ML indisponible, 5xx, certificados, vulnerabilidades, accesos anómalos y costos. Definir umbrales, responsables, escalamiento y evitar fatiga de alertas.

## 16. Calidad, CI/CD y mantenimiento

Flutter test, widget/golden/integration tests, xUnit/Testcontainers, pytest, validación OpenAPI, k6, OWASP ZAP, MobSF, Gitleaks, Trivy y Semgrep según necesidad. Casos críticos: aislamiento por usuario/tenant, roles, cargas inválidas, URL expirada, duplicados, concurrencia, reinicio offline, cambio de cuenta, token vencido, caída ML, recuperación de backup y accesibilidad. Usar datos sintéticos.

Main protegida, ramas feature/fix/refactor, PR revisada, Conventional Commits y SemVer. CI: formato, análisis, pruebas, seguridad, build, staging, aprobación, producción. Proteger firma Android y secretos; AAB y canales internos. Migraciones compatibles, rollback probado, dependencias y licencias revisadas. Documentar decisiones ADR (contexto, alternativas, decisión, consecuencias, revisión). No declarar pruebas ejecutadas si no se ejecutaron.

## 17. Roadmap y responsabilidades propuestas

| Orden | Entregable | Responsable propuesto |
| --- | --- | --- |
| 0 | Auditar código, AGENTS, OpenAPI, dependencias y pruebas; aprobar ADR de stack | Todos |
| 1 | Reorganizar incrementalmente, actualizar documentación y CI | Yostin + equipo |
| 2 | Identidad, PostgreSQL, storage, secretos, backups | Santiago |
| 3 | Pólizas, reclamos, evidencias, revisión, idempotencia y auditoría | Santiago |
| 4 | Repositorios Flutter, navegación, persistencia cifrada, sync y UX | Yostin |
| 5 | Detector, severidad, API ML, cámara y evaluación | Derki + Santiago |
| 6 | FCM, pruebas E2E, seguridad, privacidad, despliegue piloto | Todos |
| 7 | AR, inspección avanzada, PDF, dashboard, iOS, integraciones | Según capacidad |

Fase 1: flujo móvil completo con datos autorizados, siete fotos, offline, IA asistencial, revisión humana y seguimiento. Fase 2: AR, campo avanzado, reportes, web, iOS y aseguradoras. No desarrollar fase 2 antes de estabilizar fase 1.

## 18. Documentación y puertas de salida

Mantener `AGENTS.md`, `.cerebro`, README, CONTRIBUTING, SECURITY, especificación, roadmap, ADR, modelo de datos, almacenamiento, amenazas, acceso, clasificación de datos, evaluación de impacto, retención, registro de tratamiento, respuesta a incidentes, runbooks y OpenAPI público/interno. Actualizar junto con código.

Prototipo: datos sintéticos y demo funcional. Piloto: persistencia y seguridad verificadas, evaluación ML, privacidad y restauración probadas. Producción: auditoría, cumplimiento aplicable, soporte, SLA, continuidad y capacidad demostrados. No confundir niveles.

## 19. Decisiones abiertas y limitaciones

ASP.NET Core frente a FastAPI empresarial, Riverpod frente a Provider, IdP, proveedor/región de almacenamiento, integración SQLCipher, resolución de fotos, licencias ML, CPU/GPU, retención, Android mínimo y presupuesto requieren aprobación o pruebas. El árbol y rutas son objetivo, no inventario implementado. No se ha auditado el código actualizado ni ejecutado pruebas ni modificado el repositorio al elaborar este documento. Los objetivos de costo y rendimiento son ilustrativos. Reconciliar con `AGENTS.md`, especificación y contrato existentes antes de migrar.
