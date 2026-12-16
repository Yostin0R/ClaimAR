# ClaimAR

Aplicación móvil (Flutter, Android primero) para agilizar los reclamos de siniestros vehiculares. El asegurado reporta su siniestro desde el teléfono antes de que llegue el inspector: toma las siete fotos guiadas con GPS y la IA sugiere severidad y cobertura. El inspector de la aseguradora revisa, confirma o rectifica, y decide si hace falta una visita presencial.

> **La IA sugiere; la decisión siempre la toma una persona de la aseguradora.** No hay pagos, indemnización automática ni cálculo definitivo de reparación.

## ¿Qué hace?

- **Asegurado:** registra el siniestro, elige póliza y vehículo, indica tipo, fecha, hora y ubicación, relata lo ocurrido y toma las 7 fotos guiadas (frontal, trasera, laterales, dos detalles de daño, VIN/placa + contexto opcional). Puede guardar sin conexión y sincronizar cuando vuelva la señal.
- **IA (asistencial):** detecta partes del vehículo, clasifica severidad (Leve / Moderado / Grave / Pérdida total) con nivel de confianza, sugiere cobertura (probablemente cubierto / probablemente no cubierto / requiere revisión) y emite alertas (foto repetida, GPS sospechoso, daño previo).
- **Inspector:** ve una bandeja de reclamos ordenada por prioridad, abre el informe (fotos, mapa, relato, resultado IA), confirma o rectifica la sugerencia, decide visita presencial y deja su observación.
- **Offline-first:** los borradores y la cola de fotos persisten localmente y se suben al recuperar la conexión.

## Fases

- **Fase 1 (actual):** flujo móvil completo con datos autorizados, siete fotos, offline-first, IA asistencial, revisión humana y seguimiento del caso.
- **Fase 2:** inspección en campo con AR, reportes, dashboard web, iOS e integraciones con aseguradoras.

## Estructura del repositorio

```
.
├── README.md             # Este archivo
├── AGENTS.md             # Reglas del proyecto (lee primero antes de modificar)
├── .cerebro              # Directrices persistentes para agentes de IA
├── CLAIMAR_ARCHITECTURE.md   # Arquitectura maestra ClaimAR 2.0
├── CLAIMAR_PROJECT_SPEC.md   # Especificación técnica completa
├── CONTRIBUTING.md       # Cómo contribuir (protocolo, ramas, commits, PR, pruebas)
├── SECURITY.md           # Política de seguridad y privacidad (cifrado, identidad, evidencias, LOPDP)
├── CHANGELOG.md          # Historial de cambios por versión
├── Makefile              # Comandos: analyze, test, test-e2e, fmt, ci, clean...
├── compose.yaml          # Desarrollo/piloto (PostgreSQL, MinIO, ML, API, worker, Caddy)
├── .env.example          # Variables de entorno (copiar a .env)
├── claimar/
│   ├── apps/mobile/      # App Flutter (pantallas, tema, datos simulados, pruebas)
│   ├── contracts/openapi/# Contrato OpenAPI 3.0 (fuente de verdad del API)
│   ├── services/ml/      # Pipeline ML (YOLOv8 segmentación, reglas, datasets, pruebas)
│   ├── tools/telegram_bot/# Bot de Telegram para envío de informes
│   ├── capturas/         # Capturas de pantalla por escenario y modo
│   ├── entrega_gpe_s7/   # Entrega académica S7
│   └── docs/architecture/# Documentación de arquitectura y motion design
└── .agents/skills/       # Skills de opencode (configuración de agentes, no parte del producto)
```

## Cómo ejecutar el frontend (Flutter)

Requisitos: Flutter y un emulador Android (o Chrome para vista rápida).

```bash
cd claimar/apps/mobile
flutter pub get
flutter emulators --launch <tu_emulador>   # o: flutter run -d chrome
flutter run
```

Usuarios de prueba (contraseña `demo123`): `inspector@claimar.app`, `ajustador@claimar.app`, `supervisor@claimar.app`, `admin@claimar.app`.

## Documentación de la API

El contrato OpenAPI 3.0 está en `claimar/contracts/openapi/openapi.yaml` (16 endpoints). Es la fuente de verdad que el backend debe implementar.

```bash
# Servir Swagger UI
cd claimar/contracts/openapi
python3 -m http.server 8080
# abrir http://localhost:8080/swagger.html
```

## Verificación

```bash
make ci        # flutter analyze + flutter test + pytest (ML)
# o por separado:
cd claimar/apps/mobile && flutter analyze   # debe quedar en "No issues found!"
cd claimar/apps/mobile && flutter test      # tests unitarios y de widgets
cd claimar/services/ml && python -m pytest  # tests de ML
```

## Documentación detallada

- `CLAIMAR_ARCHITECTURE.md` — arquitectura maestra ClaimAR 2.0 (diseño móvil, backend, PostgreSQL, evidencias, offline-first, ML, contratos API, seguridad, infraestructura, roadmap).
- `CLAIMAR_PROJECT_SPEC.md` — especificación técnica completa.
- `SECURITY.md` — política de seguridad y privacidad (cifrado, identidad, OIDC PKCE, OWASP MASVS, LOPDP Ecuador).
- `CONTRIBUTING.md` — protocolo de contribución, ramas, commits (Conventional Commits), PRs y pruebas obligatorias.
- `CHANGELOG.md` — historial de cambios.

---

Proyecto integrador universitario — ClaimAR. Datos sintéticos en pruebas y demos. No enviar datos reales a herramientas IA externas, notebooks públicos ni entornos de prueba.
