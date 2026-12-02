# ClaimAR

Aplicación móvil (Flutter, Android) para **agilizar los reclamos de siniestros vehiculares**.
El asegurado reporta su siniestro desde el teléfono antes de que llegue el inspector, una IA
analiza el reporte y las fotos, y el inspector de la aseguradora revisa ese análisis para
confirmarlo o corregirlo, yendo al lugar solo cuando hace falta.

> La IA **sugiere**; la decisión siempre la toma una persona de la aseguradora.

---

## El problema

Hoy el proceso empieza cuando el inspector llega al lugar: toma fotos, llena formularios en
papel o por WhatsApp y luego alguien transcribe todo. El asegurado espera, el inspector hace
todo el trabajo y un reclamo puede tardar semanas.

## La propuesta

Mover la primera parte del trabajo al asegurado y apoyar al inspector con IA:

| Antes | Con ClaimAR |
|-------|-------------|
| El asegurado espera al inspector sin hacer nada | El asegurado llena el reporte y toma las fotos guiadas al momento |
| El inspector siempre va al lugar | El inspector revisa el reclamo desde la app y va solo si es necesario |
| Nadie sabe la gravedad hasta la inspección | La IA estima la severidad y si el siniestro parece estar cubierto |
| Fotos por WhatsApp sin metadatos | 7 ángulos guiados con GPS, fecha y hora verificados |
| Semanas para una respuesta | Un primer diagnóstico en minutos |

---

## Enfoque por fases

### Fase 1 (enfoque principal): autoinspección del asegurado + revisión del inspector

```mermaid
flowchart LR
    A[Asegurado reporta<br/>formulario + 7 fotos + GPS] --> B[IA analiza<br/>severidad + cobertura sugerida]
    B --> C{Inspector revisa}
    C -->|Confirma| D[Reclamo validado]
    C -->|Rectifica| D
    C -->|Faltan datos o hay dudas| E[Visita presencial]
    E --> D
    D --> F[Asegurado recibe notificación<br/>del estado]
```

1. **El asegurado reporta el siniestro**
   - Ingresa con su cuenta y elige la póliza y el vehículo.
   - Indica tipo de siniestro, fecha, hora y ubicación (GPS automático).
   - Relata lo ocurrido.
   - Toma las **7 fotos guiadas** (frontal, trasera, laterales, dos detalles del daño, VIN/placa)
     y una opcional de contexto. La app valida GPS, hora y encuadre de cada foto.
   - Puede guardar sin conexión y enviar cuando tenga señal.

2. **La IA analiza el reclamo**
   - **Severidad** del daño en 4 clases: Leve, Moderado, Grave, Pérdida total, con su nivel de confianza.
   - **Partes dañadas** detectadas en las fotos.
   - **Sugerencia de cobertura**: *Probablemente cubierto*, *Probablemente no cubierto* o
     *Requiere revisión*, explicando el motivo (tipo de siniestro frente a las coberturas y
     exclusiones de la póliza, coherencia entre relato y fotos).
   - **Alertas** para el inspector: fotos repetidas, GPS lejos del lugar declarado, posible daño previo.

3. **El inspector revisa**
   - Ve una bandeja de reclamos ordenada por prioridad (severidad y alertas).
   - Abre el informe: fotos, mapa, relato, resultado de la IA y vista AR de las partes dañadas.
   - **Confirma o rectifica** la severidad y la cobertura sugeridas, dejando su observación.
   - Decide si hace falta una **visita presencial**; si no, el reclamo avanza sin desplazarse.

4. **El asegurado recibe el resultado**
   - Notificaciones con cada cambio de estado y el informe compartible.

### Fase 2: inspección en campo

Para los casos que sí requieren visita (o los que la aseguradora asigna directamente):

- El inspector registra o completa el siniestro en el lugar con la cámara guiada y el formulario.
- Vista **AR** con las partes dañadas coloreadas por severidad.
- Informe del caso y envío por WhatsApp, Telegram o enlace.
- Trabajo **offline-first** con sincronización diferida.

---

## Roles

| Rol | Qué hace |
|-----|----------|
| **Asegurado** | Reporta el siniestro, sube fotos, sigue el estado de su reclamo |
| **Inspector** | Revisa reclamos, confirma o rectifica a la IA, hace visitas cuando hace falta |
| **Ajustador / Supervisor** | Supervisa reclamos e inspectores, toma decisiones finales |
| **Admin** | Gestiona usuarios, pólizas y catálogos |

## Fuera de alcance (este semestre)

- Aprobar o rechazar reclamos de forma automática: la IA solo sugiere y el inspector decide.
- Calcular el monto de indemnización o el costo de reparación.
- Integración con sistemas reales de aseguradoras.
- Detección de fraude con certeza (solo alertas).
- Siniestros que no sean vehiculares.

---

## Estado actual

- `frontend/`: app Flutter con pantallas navegables y **datos simulados** (sin backend todavía).
  Cubre las dos fases: autoinspección del asegurado (póliza, formulario, 7 fotos guiadas,
  resultado preliminar con sugerencia de cobertura) y revisión del inspector (bandeja de
  pendientes, confirmar / rectificar, visita presencial), además de login con roles, cámara
  simulada, reporte de severidad IA, vista AR, informe, compartir, notificaciones y sync.
- `frontend/assets/models/carro.glb`: modelo 3D del vehículo. La captura de fotos pasa por una
  guía que pinta el auto de verde, marca la zona con un visor blanco y **toma la foto del
  propio render 3D** (obturador, confirmación y reintento), sin abrir la cámara
  (`model_viewer_plus`). La cámara real/galería queda como acción secundaria.
  El mapa de ubicación usa teselas reales de OpenStreetMap (`flutter_map`), con atribución.
- `claimar-api/docs/`: contrato **OpenAPI 3.0** de la API y visor Swagger. Es la fuente de
  verdad del API que el backend FastAPI debe implementar.

Especificación técnica completa: [`CLAIMAR_PROJECT_SPEC.md`](CLAIMAR_PROJECT_SPEC.md).

## Cómo ejecutar el frontend

Requisitos: Flutter 3.47 o superior y un emulador Android (o Chrome para una vista rápida).

```bash
cd frontend
flutter pub get
flutter emulators --launch Medium_Phone_API_37.0   # o el emulador que tengas
flutter run                                        # o: flutter run -d chrome
```

Usuarios de prueba (contraseña `demo123`): `inspector@claimar.app`, `ajustador@claimar.app`,
`supervisor@claimar.app`, `admin@claimar.app`.

### Tema, modo oscuro y diseño adaptable

El tema de marca usa el azul de ClaimAR como semilla. `temaClaro` y `temaOscuro`
se generan con la misma función y `ThemeMode.system` sigue el ajuste del
dispositivo. La aplicación conserva una sola instancia de las pestañas al
cambiar entre `NavigationBar` (menos de 600 dp) y `NavigationRail` (600 dp o
más). La lista de casos pasa a lista y detalle con `LayoutBuilder` a partir de
840 dp; ambos umbrales miden el espacio disponible, no el tipo de dispositivo.
Las rutas de la aplicación quedan protegidas por `SafeArea`.

El contraste de texto principal (`onSurface` sobre `surface`) y secundario
(`onSurfaceVariant` sobre `surface`) se calculó con la luminancia relativa
WCAG 2.1 y se comprueba en `frontend/test/tema_app_test.dart`. Los resultados
superan AA (4.5:1):

| Tema | Texto principal | Texto secundario |
|------|-----------------|------------------|
| Claro | 16.30:1 | 8.87:1 |
| Oscuro | 14.41:1 | 10.91:1 |

La tabla de autoría queda para completar con los integrantes del grupo; las
asignaciones individuales no se infieren de los cambios locales:

| Pantalla / área | Trabajo incluido | Integrante |
|-----------------|------------------|------------|
| Inicio y navegación | Barra/riel adaptable y estado de pestañas preservado | Por asignar |
| Lista de casos | Vista de lista y detalle adaptable | Por asignar |
| Login, registro y revisión | Colores semánticos, tipografía del tema y SafeArea | Por asignar |
| Informe, severidad, AR y mapa | Colores semánticos adaptados a claro/oscuro | Por asignar |
| Sincronización, avisos y perfil | Colores semánticos adaptados a claro/oscuro | Por asignar |
| Cámara guiada y captura 3D | Interfaz adaptada al esquema del tema | Por asignar |

Antes de entregar, cada integrante debe anotar su nombre y adjuntar las cuatro
capturas que solicita la actividad (claro, oscuro, horizontal y letra al
máximo); añadir también la captura de tableta si la obtiene. La comprobación
automatizada de contraste no sustituye la revisión visual final en el emulador.

## Documentación de la API (Swagger / OpenAPI)

El contrato está en [`claimar-api/docs/openapi.yaml`](claimar-api/docs/openapi.yaml)
(OpenAPI 3.0.3, 16 endpoints, esquemas = modelos reales de la app).

Para verlo como **Swagger UI** (hace falta servirlo por HTTP, no abrir el archivo con `file://`):

```bash
cd claimar-api/docs
python3 -m http.server 8080
# abrir http://localhost:8080/swagger.html
```

Alternativas sin escribir código:

```bash
# Redoc, con recarga en vivo
npx @redocly/cli preview-docs claimar-api/docs/openapi.yaml

# Validar el contrato (esto corre en CI)
npx @redocly/cli lint claimar-api/docs/openapi.yaml
```

El backend (FastAPI) debe generar su OpenAPI desde los mismos esquemas y exponerlo en
`/openapi.json`, de modo que Swagger UI quede en `/docs`. Regla de negocio que el contrato
ya refleja: **la IA sugiere, la decisión la toma una persona**; toda respuesta con
`severityIa`/`coverageIa` trae `review` y el cliente debe mostrarla como preliminar mientras
`review` sea `null`.

## Estructura

```
.
├── CLAIMAR_PROJECT_SPEC.md   # Especificación del proyecto
├── claimar-api/
│   └── docs/
│       ├── openapi.yaml      # Contrato OpenAPI 3.0 (fuente de verdad del API)
│       └── swagger.html      # Visor Swagger UI
└── frontend/                 # App Flutter
    └── lib/
        ├── core/             # Tema (colores, tipografía, espaciado), enums, utilidades
        ├── shared/           # Modelos, datos simulados, widgets comunes
        └── features/         # Pantallas por módulo (auth, casos, registro, cámara, IA, AR...)
```
