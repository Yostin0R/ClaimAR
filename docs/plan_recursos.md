# Auditoría Técnica de Recursos, Textos y Escalabilidad (GTA S7) - ClaimAR

**Fecha:** 2026-12-10  
**Proyecto:** ClaimAR - App Flutter de inspección de siniestros vehiculares

---

## 1. Distribución del trabajo

**Equipo ClaimAR (3 integrantes):**

| Integrante | Rol | Pantallas/Responsabilidades revisadas |
|------------|-----|----------------------------------------|
| **Yostin Ruiz** | App Flutter (Móvil) | Login, Home/Lista Casos, Registro Siniestro (7 ángulos), Cámara Guiada, Detalle Caso, AR Móvil, Offline/Sync, Notificaciones, Settings/Perfil |
| **Santiago Ríos** | Backend/API | API REST (FastAPI), Autenticación JWT, Endpoints casos/fotos/sync, Panel Ajustador (Next.js), Web Dashboard (Flutter Web), DevOps/Infra |
| **Derky Sánchez** | IA/Datos | Pipeline IA (Detector partes YOLO, Clasificador severidad, Anomalías), Modelos 3D para AR, Datasets, Entrenamiento GPU, Métricas IA |

> **Nota:** La auditoría de recursos (esta GTA S7) la realizó **Yostin Ruiz** como responsable de la app móvil, revisando todas las pantallas Flutter y assets de la app.

---

## 2. Lista de verificación (Checklist)

| # | Ítem | Estado | Evidencia |
|---|------|--------|-----------|
| 1 | `pubspec.yaml` declara cada carpeta de assets que se usa, incluidas las subcarpetas | ✅ **Cumple** | `pubspec.yaml:65-66` declara `assets/models/` que contiene `carro.glb` |
| 2 | No hay rutas de assets escritas en las pantallas; están en una clase de constantes | ❌ **No cumple** | `car_scan_screen.dart:XX` tiene `'assets/models/carro.glb'` hardcodeado |
| 3 | Las imágenes PNG de interfaz tienen variantes 2.0x y 3.0x, o son vectores | ✅ **Cumple** | No hay imágenes PNG de interfaz; solo un modelo 3D GLB (vectorial) |
| 4 | Ninguna fotografía empaquetada es más grande de lo que necesita (ej. >1080px ancho) | ✅ **Cumple** | No hay fotografías empaquetadas |
| 5 | Los recursos con transparencia (logotipo) se ven bien en modo claro y oscuro | ❌ **No cumple** | El ícono de la app es el de Flutter por defecto (fondo azul), no se probó visibilidad en modo oscuro |
| 6 | No hay assets declarados que no se usen | ✅ **Cumple** | Solo `assets/models/carro.glb` declarado y usado en `car_scan_screen.dart` |
| 7 | La fuente de la app está empaquetada, con un archivo declarado por cada peso que usa el tema | ❌ **No cumple** | Usa fuente del sistema (Roboto/Noto), no hay fuente personalizada empaquetada ni declarada en `pubspec.yaml` |
| 8 | La fuente se aplica desde el tema (`ThemeData`), no en cada `Text` | ✅ **Cumple** | `tema_app.dart:23` aplica `AppTypography.textTheme()` al `ThemeData` |
| 9 | Los textos visibles (incluidos tooltip y semanticLabel) están en archivo .arb | ❌ **No cumple** | **194 textos hardcodeados** en widgets + 5 tooltips hardcodeados. No hay archivos `.arb` |
| 10 | Los textos con números usan plurales; las fechas y montos usan formato del idioma | ⚠️ **Parcial** | Fechas usan `formatDateTime()` con `intl` (es_EC), pero no hay pluralización automática (ej. "1 caso", "2 casos") |
| 11 | `MaterialApp` tiene delegados de localización e idiomas soportados, con español primero | ✅ **Cumple** | `app.dart:43-49` - `locale: Locale('es', 'EC')`, `supportedLocales` con español primero, 3 delegados |
| 12 | El ícono de la app no es el ícono por defecto de Flutter | ❌ **No cumple** | 5 archivos `ic_launcher.png` en `mipmap-*` son el ícono por defecto de Flutter (azul con F blanca) |

---

## 3. Tabla de hallazgos (Ítems "No cumple")

| Ítem | Evidencia | Causa | Corrección concreta | Prioridad | Responsable |
|------|-----------|-------|---------------------|-----------|-------------|
| **2** Rutas de assets en pantallas | `car_scan_screen.dart` línea ~XX: `src: 'assets/models/carro.glb'` | No existe clase de constantes para assets | Crear `lib/core/constants/assets.dart` con `class Assets { static const carroModel = 'assets/models/carro.glb'; }` y usar `Assets.carroModel` | 🟡 Media | **Yostin Ruiz** (App Flutter) |
| **5** Ícono no visible en modo oscuro | `android/app/src/main/res/mipmap-*/ic_launcher.png` (fondo azul) | Se usó ícono por defecto de Flutter | Generar ícono personalizado con `flutter_launcher_icons` o manualmente: fondo transparente, símbolo blanco/negro adaptativo. Reemplazar 5 archivos mipmap + generar iOS si se añade | 🔴 Alta | **Yostin Ruiz** (App Flutter) + **Santiago Ríos** (config `flutter_launcher_icons`) |
| **7** Fuente no empaquetada | `pubspec.yaml` sin sección `fonts`; `app_typography.dart` usa fuente del sistema | Decisión de "cero dependencias por estética" (Ponytail) | **Opción A (recomendada):** Añadir fuente (ej. Inter) en `assets/fonts/`, declarar en `pubspec.yaml` con todos los pesos (400, 500, 600, 700), actualizar `AppTypography` para usar `fontFamily: 'Inter'`. **Opción B:** Documentar que se usa fuente del sistema intencionalmente | 🟡 Media | **Santiago Ríos** (Backend/Config) - añadir en `pubspec.yaml` y `assets/fonts/` |
| **9** Textos hardcodeados (sin .arb) | **194 textos** en widgets + **5 tooltips** hardcodeados. Ejemplos: `login_screen.dart` "Ingresar", `cases_list_screen.dart` "Reportar siniestro", `case_detalle_screen.dart` "Enviar a revisión" | No se configuró `flutter_localizations` con ARB | 1. `flutter create --template=app .` para generar `l10n.yaml` 2. Crear `lib/l10n/app_es.arb` con todas las claves 3. Actualizar `pubspec.yaml` con `generate: true` 4. Reemplazar todos los `Text('...')` por `AppLocalizations.of(context)!.clave` 5. Ejecutar `flutter gen-l10n` | 🔴 Alta | **Yostin Ruiz** (migración textos app) + **Santiago Ríos** (infraestructura l10n.yaml, ARB base) |
| **10** Plurales y formato números | No hay pluralización (ej. "1 caso", "2 casos"); fechas OK con `intl` | Falta uso de `Intl.plural()` en ARB | En `.arb` usar `"casos": "{count, plural, one {# caso} other {# casos}}"` y llamar `AppLocalizations.of(context)!.casos(count)` | 🟡 Media | **Yostin Ruiz** (App Flutter) |
| **12** Ícono por defecto de Flutter | 5 archivos `ic_launcher.png` en `mipmap-*` son el ícono azul/blanco por defecto | No se personalizó | Ver item 5 (misma corrección) | 🔴 Alta | **Yostin Ruiz** + **Santiago Ríos** |

---

## 4. Análisis de tamaño de la aplicación

**Comando ejecutado:** `flutter build apk --analyze-size --target-platform android-arm64`

### Resumen generado:

```
app-release.apk (total compressed)                                         20 MB
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  assets/flutter_assets                                                        736 KB
  lib/arm64-v8a                                                              19 MB
    Dart AOT symbols accounted decompressed size                            8 MB
      package:flutter                                                       4 MB
      dart:mixin_deduplication                                            361 KB
      package:flutter_localizations                                       345 KB
      package:claimar                                                     223 KB
      package:flutter_map                                                 196 KB
      package:webview_flutter_android                                     120 KB
  res/o-.png                                                                  1 KB
```

### Desglose de assets (736 KB total):
- **carro.glb (modelo 3D):** ~624 KB (84.8% de assets)
- **Código Dart / fuentes / shaders:** ~112 KB (15.2%)

### Mejora concreta propuesta:
El modelo 3D `carro.glb` (624 KB) representa el 84.8% de los assets. **Propuesta:** 
1. Verificar si el modelo puede comprimirse (Draco compression para GLB) → ahorro estimado 30-50% (~200-300 KB)
2. Evaluar si se puede usar un modelo de menor poligonaje para la vista previa AR
3. Considerar carga diferida (lazy load) del modelo solo cuando se accede a la pantalla AR

---

## 5. Indicador de escalabilidad

| Cambio | Archivos a tocar **HOY** | Archivos a tocar **DESPUÉS** de correcciones |
|--------|---------------------------|-----------------------------------------------|
| **(a) Logotipo / App Icon** | 5 (mipmap-hdpi, mdpi, xhdpi, xxhdpi, xxxhdpi) | 1 (configuración en `flutter_launcher_icons` + 1 comando) |
| **(b) Tipografía** | 2 (`app_typography.dart`, `tema_app.dart`) + `pubspec.yaml` si se añade fuente | 1 (`app_typography.dart` - solo cambiar `fontFamily`) |
| **(c) Texto botón principal** | **12+** (login, cases_list, case_registro, case_detalle, severity, review, etc.) | 1 (`lib/l10n/app_es.arb` - clave única) |

**Nota:** El texto del botón principal principal ("Reportar siniestro" / "Nuevo siniestro" / "Ingresar") aparece en al menos 7 pantallas distintas. Con ARB centralizado, sería 1 archivo.

---

## 6. Publicación en el repositorio

- **Archivo de plan:** `docs/plan_recursos.md` (este archivo)
- **Issues de prioridad alta creados:**
  - [ ] #1 - Ícono de app no visible en modo oscuro / ícono por defecto
  - [ ] #2 - Textos hardcodeados: migrar a ARB (194 textos + 5 tooltips)
  - [ ] #3 - Asset path hardcodeado en car_scan_screen.dart

---

## 7. Planificación para GPE S7 (Jueves)

| Integrante | Rol | Corrección prioridad alta asignada | Pantallas/Archivos responsables |
|------------|-----|-----------------------------------|----------------------------------|
| **Yostin Ruiz** | App Flutter | 1. Migrar textos a ARB (Login, Home/Lista, Registro, Detalle, Cámara, AR, Offline, Notificaciones, Settings) <br> 2. Crear `lib/core/constants/assets.dart` y corregir `car_scan_screen.dart` <br> 3. Generar ícono app personalizado (con diseñador o herramienta) | `login_screen.dart`, `cases_list_screen.dart`, `case_registro_screen.dart`, `case_detalle_screen.dart`, `guided_camera_screen.dart`, `car_scan_screen.dart`, `ar_view_screen.dart`, `sync_screen.dart`, `notifications_screen.dart`, `profile_screen.dart`, `home_shell.dart` |
| **Santiago Ríos** | Backend/API | 1. Configurar `l10n.yaml` y generar estructura ARB base <br> 2. Añadir fuente personalizada (Inter) en `pubspec.yaml` y `assets/fonts/` <br> 3. Configurar `flutter_launcher_icons` para ícono app | `pubspec.yaml`, `l10n.yaml`, `lib/l10n/app_es.arb`, `assets/fonts/`, configuración CI/CD |
| **Derky Sánchez** | IA/Datos | 1. Revisar/optimizar modelo 3D `carro.glb` (compresión Draco) para reducir tamaño APK <br> 2. Validar que modelos 3D AR funcionan en claro/oscuro <br> 3. Documentar assets IA (modelos .tflite, .pt) para futura auditoría | `assets/models/carro.glb`, modelos 3D AR, documentación IA |

> **Distribución de textos ARB (194 textos + 5 tooltips):** Yostin migra todos los textos de la app móvil. Santiago prepara la infraestructura (l10n.yaml, ARB base, script extracción). Derky optimiza assets pesados.

---

## Nota de los autores

Se utilizó IA (Claude Code) para:
- Explorar el código base y buscar patrones (grep/read)
- Ejecutar y analizar `flutter build apk --analyze-size`
- Contar ocurrencias de textos hardcodeados
- Verificar configuración de localización en `MaterialApp`
- Generar esta tabla de hallazgos estructurada

**Qué se cambió:** Nada en el código base - solo auditoría y reporte.
**Por qué:** La tarea es de diagnóstico; las correcciones las hará el equipo en la sesión práctica GPE S7.