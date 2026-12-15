# CLAIMAR_ARCHITECTURE.md — Arquitectura maestra

> Fuente de verdad arquitectónica. Complementa `.cerebro` (directrices para agentes) y `AGENTS.md` (reglas operativas del repo). Si hay contradicción, prevalece la instrucción de mayor autoridad y se declara la decisión pendiente.

## 1. Visión y alcance

ClaimAR es una app móvil de siniestros vehiculares (Android primero). El asegurado registra el siniestro y captura 7 fotos guiadas; el perito revisa las sugerencias de IA y decide si requiere visita. La IA es **asistencial**: nunca decide cobertura, indemnización, fraude definitivo ni reparación definitiva. Fuera de alcance en Fase 1: pagos, cálculo definitivo de reparación, rastreo permanente, AR/dashboard/iOS.

Requisitos no negociables: offline-first, privacidad, accesibilidad, dispositivos económicos, y supervisión humana en decisiones.

## 2. Estado real del repositorio (base para migración incremental)

```
frontend/       Flutter (app actual, mock/local)
claimar-api/    Contrato OpenAPI (docs/openapi.yaml + swagger.html)
claimar-ml/     Experimentos ML (Python, YOLO/segmentación, notebooks/scripts)
```

La reestructuración es **incremental**: no mover ni reescribir lo que funciona sin verificación. Los mocks se mantienen separados de producción.

## 3. Arquitectura objetivo

Monolito modular (no microservicios). Separación por responsabilidad:

| Capa | Responsabilidad |
|---|---|
| App móvil (Flutter) | Captura guiada, cola offline, sync, revisión perito, UI |
| API (contrato OpenAPI) | Auth, casos, evidencias, revisiones, notificaciones; validación y autorización por recurso/tenant |
| Core/Dominio | Reglas de negocio, estados de caso, auditoría, idempotencia |
| Infraestructura | PostgreSQL (metadatos), Object Storage privado (fotos), colas/worker según necesidad medida |
| Worker | Procesamiento asíncrono (derivados de imagen, inferencia, reconciliación) |
| ML (Python) | Inferencia privada versionada; sin acceso directo a BD empresarial |

Decisiones pendientes (no migrar automáticamente): FastAPI → C#; Provider → Riverpod. Registrar ADR ante cambios de proveedor, esquema, contrato o modelo de seguridad.

## 4. Frontend (Flutter/Dart)

- Feature-first + MVVM + repositorios inyectables (`frontend/lib/features/*`).
- Tema centralizado (`tema/tema_app.dart`), Material 3, semilla `#0F2C59`, tipografía Inter.
- L10n ARB español/inglés; sin textos hardcodeados.
- Estados obligatorios en listas/formularios: cargando, vacío, error, éxito.
- Offline-first: SQLite/archivos cifrados localmente; cola de sincronización con idempotencia; no prometer sync inmediata en segundo plano.
- No eliminar copia local sin confirmación durable del servidor.
- Permisos contextuales (cámara/ubicación) y recuperación ante fallo/red/espacio.
- Kotlin solo para necesidad nativa demostrada.

## 5. Backend y contratos

- OpenAPI (`claimar-api/docs/openapi.yaml`) es el contrato; cambios incompatibles exigen versionado y coordinación.
- Validación estricta de entradas, consultas parametrizadas, autorización por recurso y tenant, transacciones, concurrencia y paginación.
- Errores en formato Problem Details, sin detalles internos.
- No confiar en roles/estados/GPS/hashes/resultados enviados por el cliente.
- Idempotencia durable en operaciones de creación/sync.
- No OAuth propio; no microservicios/Redis/Kafka/Kubernetes sin necesidad medida.

## 6. Evidencias y datos

- PostgreSQL: metadatos. Object Storage **privado**: fotos originales y derivados (separados).
- En móvil: SQLite + archivos cifrados. Nunca Base64 en BD, ni buckets públicos, ni nombres personales en claves, ni URLs firmadas en logs.
- Flujo: cuarentena/validación → hash en servidor → almacenar original inmutable → generar derivados → reconciliar fallos.
- Aislamiento por cuenta/organización. No sobrescribir evidencia original ni revisión humana.
- Retención y conservación legal solo según política aprobada.

## 7. Seguridad y privacidad

- Datos personales y evidencias = información restringida (LOPDP). Minimización de datos.
- Sin secretos/tokens/fotos/ubicaciones/PII en prompts, logs, commits, tests, capturas ni servicios externos. Datos sintéticos en pruebas.
- TLS, validación, autorización y cifrado no se desactivan para "arreglar" errores.
- Criptografía mantenida, claves protegidas, privilegios mínimos. RLS no sustituye autorización; probar aislamiento.
- No PII por FCM/Telegram. No afirmar cumplimiento legal sin validación.

## 8. ML

- Python/FastAPI para inferencia privada; modelos y datasets versionados; sin acceso directo a BD empresarial.
- No entrenar con fotos de clientes sin autorización y base jurídica verificadas; revisar licencias/procedencia.
- Evitar data leakage; medir por clase; documentar incertidumbre. Baja confianza/fallo → deriva a perito.
- No inventar métricas. "Pérdida total" es sospecha preliminar; alertas no son prueba de fraude.

## 9. Observabilidad y operación

- Logs estructurados sin PII/secretos. Métricas y trazas para API/worker/ML.
- CI: lint + tests + validación OpenAPI. Backups y restauración verificada para BD/objetos.
- Despliegue y migraciones destructivas solo con aprobación explícita.

## 10. Roadmap (fases)

1. **Fase 1 (actual):** captura guiada + caso + sync robusto + revisión perito + contrato API + base ML offline/experimental.
2. **Fase 2:** backend productivo, auth real, storage privado, pipeline de inferencia, auditoría.
3. **Fase 3:** endurecimiento seguridad/privacidad, observabilidad, métricas de calidad ML.
4. **Fase 4 (solo si aprobado):** AR, dashboard, iOS, optimizaciones avanzadas.

## 11. Decisiones pendientes (requieren aprobación)

- Stack backend empresarial definitivo (FastAPI actual vs ASP.NET Core).
- Gestión de estado Flutter (Provider actual vs Riverpod).
- Proveedor de identidad, almacenamiento y mensajería push.
- Cifrado local (SQLCipher) validado en dispositivo objetivo.
- Política de retención/conservación legal.
- Base legal/licencias para datasets/modelos.

Registrar cada decisión aprobada como ADR (fecha, contexto, decisión, consecuencias).
