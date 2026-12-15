# ClaimAR — Changelog

Todos los cambios notables del proyecto están documentados aquí. El formato se basa en [Keep a Changelog](https://keepachangelog.com/) y el proyecto usa [Conventional Commits](https://www.conventionalcommits.org/).

## [No publicado] — Reestructuración a claimar/

### Reestructurado
- Todo el contenido del repositorio movido bajo `claimar/` preservando historial de Git (`git mv`).
- `claimar/apps/mobile/`: app Flutter (Android, assets, lib, test, web).
- `claimar/contracts/openapi/`: contratos OpenAPI públicos e internos.
- `claimar/services/ml/`: pipeline de ML (YOLOv8 segmentación, reglas, datasets, pruebas).
- `claimar/tools/telegram_bot/`: bot de Telegram para envío de informes.
- `claimar/docs/architecture/`: documentación de arquitectura y motion design.
- `claimar/capturas/`, `claimar/entrega_gpe_s7/`, `claimar/api_ficha_tmp/` preservados.

### Añadido
- `claimar/.editorconfig`, `claimar/Makefile`, `claimar/compose.yaml`, `claimar/.env.example`.
- `claimar/CONTRIBUTING.md`, `claimar/SECURITY.md`, `claimar/CHANGELOG.md`.

## [v0.1.0] — 2026-12-15 — Arquitectura, .cerebro y motion design

### Añadido
- `.cerebro` con directrices persistentes para agentes de IA (secciones 0-8).
- `CLAIMAR_ARCHITECTURE.md` con arquitectura maestra ClaimAR 2.0 (secciones 1-19).
- `docs/design/MOTION_DESIGN.md` con sistema de animaciones, motion y estados de carga.
- Pruebas E2E en `frontend/integration_test/app_e2e_test.dart`.

### Corregido
- `frontend/integration_test/app_e2e_test.dart`: campos alineados al modelo real (`severityIa`, `coverageIa`, `review`, `CasePhoto` con `angle`/`timestamp`/`lat`/`lon`, `review?.confirmed`, `AccidentType.colisionObjeto`).
- Import faltante de `shared/models/models.dart` en el test E2E.

### Verificación
- `flutter analyze`: No issues found.
- `flutter test`: 65 tests passed.

## [v0.0.9] — 2026-12-14 — Entrega S7 y auditoría S6

### Añadido
- Entrega S7: `entrega_gpe_s7/` (documento, PDF, capturas).
- Compartir informe por WhatsApp/Telegram (`case_detail_screen.dart`).
- Bot de Telegram (`tools/telegram_bot/bot.py`).
- Prueba E2E (`integration_test/app_e2e_test.dart`).

### Corregido
- Auditoría S6: tema, adaptabilidad, arquitectura, navegación, estado, archivos grandes, accesibilidad.

## [v0.0.8] — 2026-12-10 — i18n y fuentes

### Añadido
- `gen-l10n` con ES/EN, plurales y delegados.
- Fuente Inter con pesos (Bold, ExtraBold, Medium, Regular, SemiBold).
- Estructura de imágenes con variantes de densidad (1x, 2x, 3x) y clase `Imagenes`.

## [v0.0.7] — 2026-12-09 — Navegación y detalle de casos

### Añadido
- Conexión de casos con detalle y conservación de favoritos al volver.
- Protección de rutas privadas por sesión y rol.

## [v0.0.6] — 2026-12-08 — Auditoría S6

### Añadido
- Documentación de auditoría S6 (antes/después por eje).

### Corregido
- Ignorar entregas y respaldos locales de la auditoría S6.

## [v0.0.5] — 2026-12-07 — Integración de ML

### Añadido
- Integración del trabajo de IA de la rama derky (detector de partes, reglas de cobertura).

## [v0.0.4] — 2026-12-06 — Tema y login

### Añadido
- Tema claro/oscuro con semilla #0F2C59.
- Pantalla de login y guarda de navegación.
- WIP main S7 (theme/l10n/login).
