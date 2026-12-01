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
  Hoy cubre sobre todo el flujo del inspector (Fase 2): login con roles, lista de casos,
  registro con 7 ángulos guiados, cámara simulada, reporte de severidad IA, vista AR simulada,
  informe del caso, compartir, notificaciones y sincronización.
- Pendiente para la Fase 1: rol asegurado y su flujo de reporte, sugerencia de cobertura de
  la IA y bandeja de revisión del inspector con confirmar / rectificar.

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

## Estructura

```
.
├── CLAIMAR_PROJECT_SPEC.md   # Especificación del proyecto
└── frontend/                 # App Flutter
    └── lib/
        ├── core/             # Tema, enums, utilidades
        ├── shared/           # Modelos, datos simulados, widgets comunes
        └── features/         # Pantallas por módulo (auth, casos, registro, cámara, IA, AR...)
```
