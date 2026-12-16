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

- `claimar/apps/mobile/`: app Flutter con pantallas navegables y **datos simulados** (sin backend todavía).
  Cubre las dos fases: autoinspección del asegurado (póliza, formulario, 7 fotos guiadas,
  resultado preliminar con sugerencia de cobertura) y revisión del inspector (bandeja de
  pendientes, confirmar / rectificar, visita presencial), además de login con roles, cámara
  simulada, reporte de severidad IA, vista AR, informe, compartir, notificaciones y sync.
- `claimar/apps/mobile/assets/models/carro.glb`: modelo 3D del vehículo. La captura de fotos pasa por una
  guía que pinta el auto de verde, marca la zona con un visor blanco y **toma la foto del
  propio render 3D** (obturador, confirmación y reintento), sin abrir la cámara
  (`model_viewer_plus`). La cámara real/galería queda como acción secundaria.
  El mapa de ubicación usa teselas reales de OpenStreetMap (`flutter_map`), con atribución.
- `claimar/contracts/openapi/`: contrato **OpenAPI 3.0** de la API y visor Swagger. Es la fuente de
  verdad del API que el backend debe implementar.

Especificación técnica completa: [`CLAIMAR_PROJECT_SPEC.md`](CLAIMAR_PROJECT_SPEC.md).

**Lo que falta, dividido en tareas:** [`README_PENDIENTES.md`](README_PENDIENTES.md).

## Captura real guiada de fotos

- **Cámara real** con vista previa en vivo (paquete `camera`): usa la cámara trasera del teléfono
  en Android y la de la laptop en web (`flutter run -d chrome`).
- **Guía por paso:** sobre la cámara se dibuja una silueta según la foto pedida (costado, frente o
  parte trasera, daño de cerca, placa o vista panorámica), con una instrucción corta y la lista de
  fotos obligatorias que se va marcando. Desde la cámara también se puede abrir la guía 3D.
- **Control de calidad** antes de aceptar la foto (`features/camera/calidad_foto.dart`): mide
  la luz (si está muy oscura o muy clara) y la nitidez (varianza del laplaciano, para detectar si
  está borrosa). Si no pasa, se pide repetirla. La persona puede usarla igual, y el perito verá
  el aviso.
- **Datos de respaldo:** con cada foto se guardan la hora, la posición GPS del teléfono (paquete
  `geolocator`) y el paso al que corresponde. Si no hay GPS, se usa la ubicación del reporte y se
  indica en la foto.
- **Cola sin conexión:** las fotos quedan en cola hasta tener señal. La pantalla
  **Sincronización** muestra cada foto pendiente, y al volver la conexión se suben solas.
  Por ahora la subida es simulada (aún no hay backend) y la cola vive en memoria.

Permisos de Android: `CAMERA`, `ACCESS_FINE_LOCATION` y `ACCESS_COARSE_LOCATION` (en
`claimar/apps/mobile/android/app/src/main/AndroidManifest.xml`).

## Cómo ejecutar el frontend

Requisitos: Flutter 3.47 o superior y un emulador Android (o Chrome para una vista rápida).

```bash
cd claimar/apps/mobile
flutter pub get
flutter emulators --launch Medium_Phone_API_37.0   # o el emulador que tengas
flutter run                                        # o: flutter run -d chrome
```

Usuarios de prueba (contraseña `demo123`): `inspector@claimar.app`, `ajustador@claimar.app`,
`supervisor@claimar.app`, `admin@claimar.app`.

## Documentación de la API (Swagger / OpenAPI)

El contrato está en [`claimar/contracts/openapi/openapi.yaml`](claimar/contracts/openapi/openapi.yaml)
(OpenAPI 3.0.3, 16 endpoints, esquemas = modelos reales de la app).

Para verlo como **Swagger UI** (hace falta servirlo por HTTP, no abrir el archivo con `file://`):

```bash
cd claimar/contracts/openapi
python3 -m http.server 8080
# abrir http://localhost:8080/swagger.html
```

Alternativas sin escribir código:

```bash
# Redoc, con recarga en vivo
npx @redocly/cli preview-docs claimar/contracts/openapi/openapi.yaml

# Validar el contrato (esto corre en CI)
npx @redocly/cli lint claimar/contracts/openapi/openapi.yaml
```

El backend (FastAPI) debe generar su OpenAPI desde los mismos esquemas y exponerlo en
`/openapi.json`, de modo que Swagger UI quede en `/docs`. Regla de negocio que el contrato
ya refleja: **la IA sugiere, la decisión la toma una persona**; toda respuesta con
`severityIa`/`coverageIa` trae `review` y el cliente debe mostrarla como preliminar mientras
`review` sea `null`.

## Entrega GPE S6: tema y diseño adaptable

Cada integrante hace su propio commit con el mensaje
`GPE S6: tema y diseño adaptable – Nombre Apellido` y responde en la defensa por sus pantallas.

| Integrante | Pantallas que trabajó |
|------------|-----------------------|
| Yostin Ruiz | Mis reclamos (lista con detalle), Principal (asegurado: barra / riel), Avisos, Resultado preliminar IA |
| Santiago Ríos | Login, Bandeja del perito, Mis pólizas |
| Derky Sánchez | Sincronización, Principal (perito: barra / riel), Perfil (selector de tema) |

### Capturas

Se generan con `cd claimar/apps/mobile && flutter test tool/capturas_test.dart` y quedan en `capturas/`.
Variantes: tema claro y oscuro (360×780), horizontal (780×360), letra del sistema al máximo
(2×) y tableta (1280×800).

| Pantalla | Archivo | Claro | Oscuro | Horizontal | Letra máxima | Tableta |
|----------|---------|---|---|---|---|---|
| Pantalla | Archivo | Claro | Oscuro | Horizontal | Letra máxima | Tableta |
|----------|---------|---|---|---|---|---|
| Principal (asegurado: barra / riel) | `features/home/home_shell.dart` | [ver](capturas/principal_asegurado/claro.png) | [ver](capturas/principal_asegurado/oscuro.png) | [ver](capturas/principal_asegurado/horizontal.png) | [ver](capturas/principal_asegurado/letra_maxima.png) | [ver](capturas/principal_asegurado/tableta.png) |
| Principal (perito: barra / riel) | `features/home/home_shell.dart` | [ver](capturas/principal_perito/claro.png) | [ver](capturas/principal_perito/oscuro.png) | [ver](capturas/principal_perito/horizontal.png) | [ver](capturas/principal_perito/letra_maxima.png) | [ver](capturas/principal_perito/tableta.png) |
| Login | `features/auth/login_screen.dart` | [ver](capturas/login/claro.png) | [ver](capturas/login/oscuro.png) | [ver](capturas/login/horizontal.png) | [ver](capturas/login/letra_maxima.png) | [ver](capturas/login/tableta.png) |
| Mis reclamos (lista con detalle) | `features/claims/lista/lista_screen.dart` | [ver](capturas/mis_reclamos/claro.png) | [ver](capturas/mis_reclamos/oscuro.png) | [ver](capturas/mis_reclamos/horizontal.png) | [ver](capturas/mis_reclamos/letra_maxima.png) | [ver](capturas/mis_reclamos/tableta.png) |
| Mis pólizas | `features/policies/policies_screen.dart` | [ver](capturas/mis_polizas/claro.png) | [ver](capturas/mis_polizas/oscuro.png) | [ver](capturas/mis_polizas/horizontal.png) | [ver](capturas/mis_polizas/letra_maxima.png) | [ver](capturas/mis_polizas/tableta.png) |
| Resultado preliminar IA | `features/assessment/severity_report_screen.dart` | [ver](capturas/resultado_ia/claro.png) | [ver](capturas/resultado_ia/oscuro.png) | [ver](capturas/resultado_ia/horizontal.png) | [ver](capturas/resultado_ia/letra_maxima.png) | [ver](capturas/resultado_ia/tableta.png) |
| Bandeja del perito | `features/review/review_inbox_screen.dart` | [ver](capturas/bandeja_perito/claro.png) | [ver](capturas/bandeja_perito/oscuro.png) | [ver](capturas/bandeja_perito/horizontal.png) | [ver](capturas/bandeja_perito/letra_maxima.png) | [ver](capturas/bandeja_perito/tableta.png) |
| Avisos | `features/notifications/notifications_screen.dart` | [ver](capturas/avisos/claro.png) | [ver](capturas/avisos/oscuro.png) | [ver](capturas/avisos/horizontal.png) | [ver](capturas/avisos/letra_maxima.png) | [ver](capturas/avisos/tableta.png) |
| Sincronización | `features/offline_sync/sync_screen.dart` | [ver](capturas/sincronizacion/claro.png) | [ver](capturas/sincronizacion/oscuro.png) | [ver](capturas/sincronizacion/horizontal.png) | [ver](capturas/sincronizacion/letra_maxima.png) | [ver](capturas/sincronizacion/tableta.png) |
| Perfil (selector de tema) | `features/settings/profile_screen.dart` | [ver](capturas/perfil/claro.png) | [ver](capturas/perfil/oscuro.png) | [ver](capturas/perfil/horizontal.png) | [ver](capturas/perfil/letra_maxima.png) | [ver](capturas/perfil/tableta.png) |

## Tema claro/oscuro, diseño adaptable y contraste

### Tema

- Un solo archivo para el grupo: `claimar/apps/mobile/lib/design_system/theme/tema_app.dart`. La semilla es el color del
  cliente, el azul marino institucional `#0F2C59` del sistema de diseño de Stitch.
  `temaClaro` y `temaOscuro` salen de la misma función `construirTema(Brightness)`.
- En `claimar/apps/mobile/lib/main.dart`: `theme: temaClaro`, `darkTheme: temaOscuro` y `themeMode` desde un
  `ValueNotifier` (`modoTema`) que arranca en `ThemeMode.system`. En **Perfil → Tema** hay un
  selector Sistema / Claro / Oscuro. Al cambiar el modo solo se reconstruye el `MaterialApp`, así que
  la pantalla abierta no se pierde.
- Ninguna pantalla escribe `Color(0x...)` ni `Colors.*`. Usan los roles de
  `Theme.of(context).colorScheme` (atajo `context.colores`) y los estilos de `textTheme`
  (`context.textos`). Los colores del negocio (severidad, cobertura, estado del caso) salen de la
  extensión `ColoresEstado` (`context.estados`), que tiene un valor para claro y otro para oscuro.
- Única excepción: la cámara y la AR usan `ColoresVisor` (también definido en `tema_app.dart`).
  Imitan el visor de una cámara, son iguales en los dos modos y la guía verde debe leerse sobre el
  render 3D.

### Diseño adaptable

| Pantalla | Herramienta | Umbral | Por qué |
|----------|-------------|--------|---------|
| Principal (`home_shell.dart`) | `MediaQuery.sizeOf` | 600 dp | La navegación depende del ancho de la ventana entera. Bajo 600 la `NavigationBar` queda al alcance del pulgar. Desde 600 (teléfono en horizontal, plegable, tableta) se usa `NavigationRail` para no robar alto útil. Una `GlobalKey` en el `IndexedStack` conserva el estado de las pestañas al cambiar de barra a riel. |
| Mis reclamos (`claims/lista/lista_screen.dart`) | `LayoutBuilder` | 840 dp | Importa el espacio que recibe la pantalla, que en tableta ya descontó el riel. Desde 840 se muestra la lista (400 dp) y el detalle del reclamo lado a lado. La selección vive en el `State` y se conserva al girar. |
| Tarjeta de la bandeja del perito (`review/review_inbox_screen.dart`) | `LayoutBuilder` | 420 dp | Mide el ancho de la tarjeta. Por debajo, los botones "Revisar y dictaminar" e "Inspeccionar AR" se apilan para no cortar el texto. |

No se decide por tipo de dispositivo: un teléfono girado también pasa a riel.

### Robustez

- Todas las pantallas tienen `SafeArea` en el `body`, así que nada queda debajo de las barras del sistema (Android 15+).
- Las pruebas de `claimar/apps/mobile/test/adaptable_test.dart` renderizan cada pantalla en tres casos:
  - teléfono vertical con la letra al doble;
  - teléfono horizontal en modo oscuro;
  - tableta de 1280×800.

  Un "RenderFlex overflowed" hace fallar la prueba.

### Contraste (WCAG 2.1 AA)

Medido con la fórmula de luminancia relativa de WCAG, la misma del verificador de WebAIM. La prueba
`Contraste AA del tema` de `adaptable_test.dart` lo recalcula en cada `flutter test`. Mínimo: 4.5:1
para texto normal.

| Par | Claro | Oscuro |
|-----|-------|--------|
| Texto principal sobre fondo | #1E293B / #F8FAFC · **14.0:1** | #E2E8F0 / #0B1220 · **15.2:1** |
| Texto secundario sobre fondo | #64748B / #F8FAFC · **4.5:1** | #94A3B8 / #0B1220 · **7.3:1** |
| Texto secundario sobre tarjeta | #64748B / #FFFFFF · **4.8:1** | #94A3B8 / #111A2E · **6.8:1** |
| Títulos (primary) sobre fondo | #0F2C59 / #F8FAFC · **13.2:1** | #AEC7FD / #0B1220 · **11.0:1** |
| Botón primario (texto sobre primary) | #FFFFFF / #0F2C59 · **13.8:1** | #00173B / #AEC7FD · **10.4:1** |
| Éxito / Leve sobre tarjeta | #047857 / #FFFFFF · **5.5:1** | #34D399 / #111A2E · **9.0:1** |
| Aviso / Moderado sobre tarjeta | #B45309 / #FFFFFF · **5.0:1** | #FBBF24 / #111A2E · **10.4:1** |
| Grave sobre tarjeta | #C2410C / #FFFFFF · **5.2:1** | #FB923C / #111A2E · **7.7:1** |
| Peligro / Pérdida total sobre tarjeta | #B91C1C / #FFFFFF · **6.5:1** | #F87171 / #111A2E · **6.3:1** |
| Información sobre tarjeta | #2B6CB0 / #FFFFFF · **5.4:1** | #7DB6FF / #111A2E · **8.3:1** |
| Texto sobre botón de emergencia | #FFFFFF / #C2410C · **5.2:1** | #431407 / #FB923C · **6.9:1** |

Los tonos vivos de Stitch (`#10B981`, `#F59E0B`, `#F97316`, `#EF4444`) no llegan a 4.5:1 como
texto sobre blanco. Por eso solo se usan como relleno en anillos, barras y máscaras AR. Para el
texto se usa el tono oscuro de la misma familia en modo claro y el tono claro en modo oscuro.

> Pendiente del grupo: confirmar estos valores en el teléfono con Accessibility Scanner (claro y
> oscuro) antes de la defensa.

## Estructura

```
.
├── AGENTS.md                 # Reglas del proyecto (lee primero)
├── .cerebro                  # Directrices persistentes para agentes de IA
├── CLAIMAR_ARCHITECTURE.md   # Arquitectura maestra ClaimAR 2.0
├── CLAIMAR_PROJECT_SPEC.md   # Especificación del proyecto
├── CONTRIBUTING.md           # Cómo contribuir
├── SECURITY.md               # Política de seguridad y privacidad
├── CHANGELOG.md              # Historial de cambios
├── Makefile                  # Comandos: analyze, test, test-e2e, fmt, ci...
├── compose.yaml              # Desarrollo/piloto (postgres, minio, ml, api, worker, caddy)
├── .env.example              # Variables de entorno (copiar a .env)
├── claimar/
│   ├── apps/mobile/          # App Flutter
│   │   ├── lib/
│   │   │   ├── main.dart
│   │   │   ├── app/            # app.dart, bootstrap.dart, router/app_router.dart
│   │   │   ├── core/           # config, network, database, security, storage, platform, services, errors, utils
│   │   │   ├── design_system/  # theme, tokens, components, layouts, accessibility
│   │   │   ├── features/       # auth, home, policies, claims/{registro,detalle,lista}, camera, assessment, offline_sync, notifications, settings, augmented_reality
│   │   │   ├── shared/         # models, widgets
│   │   │   └── l10n/
│   │   ├── test/               # Unit, widget, golden, security
│   │   ├── integration_test/
│   │   └── pubspec.yaml
│   ├── contracts/openapi/    # OpenAPI 3.0 (fuente de verdad del API)
│   ├── docs/architecture/    # MOTION_DESIGN.md
│   ├── services/ml/          # Pipeline ML (YOLOv8 segmentación, reglas, datasets, pruebas)
│   ├── tools/telegram_bot/   # Bot de Telegram para informes
│   ├── capturas/             # Capturas de pantalla por escenario y modo
│   ├── entrega_gpe_s7/       # Entrega S7
│   └── api_ficha_tmp/        # Scripts temporales de documentación API
└── .agents/skills/           # Skills de opencode (no versionar como parte del producto)
```
