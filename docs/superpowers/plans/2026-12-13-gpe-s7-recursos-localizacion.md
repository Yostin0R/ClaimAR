# GPE S7: Recursos y Localización Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Integrar assets (imágenes, fuentes) y localización (ES/EN) en la pantalla de Login (GTA S7) con commit y 4 capturas en el teléfono.

**Architecture:** Modificar la pantalla `LoginScreen` existente para usar: (1) clase `Imagenes` para rutas de imágenes centralizadas con variantes de densidad y modo oscuro; (2) fuente personalizada declarada en `pubspec.yaml` y aplicada en `ThemeData`; (3) localización con `gen-l10n`, archivos ARB (español/inglés), plurales y delegados en `MaterialApp`.

**Tech Stack:** Flutter 3.x, `flutter_localizations`, `flutter_gen_l10n`, Material 3, Dart.

**Spec:** Instrucciones GPE S7 (proporcionadas por el usuario en el prompt)

## Global Constraints

- Todo estilo sale del tema: `AppColors`, `AppTextTheme`/`Theme.of(context).textTheme`, `AppSpacing`, `AppRadius` — sin números mágicos en pantallas
- Responsive por restricciones: `LayoutBuilder`/`AppBreakpoints` (compact <600, medium 600-900, expanded >900)
- Área táctil ≥ 48dp (`AppTouch.min`, ley de Fitts)
- Contraste AA: texto 4.5:1, UI 3:1; ámbar `#F9A825` no como texto sobre blanco
- Una sola acción primaria por pantalla visible sin scroll
- Estados obligatorios: vacío, cargando, error en listas/formularios
- Cada decisión visual/interacción justificada con ley de UX
- Español en todo texto visible y comentarios de dominio
- Ponytail: cambio más pequeño que resuelve la tarea; reusar lo que existe; cero paquetes nuevos sin justificar
- Commits en español, modo imperativo, un tema por commit
- `flutter analyze` limpio al terminar

## Review Focus

1. **Imágenes no declaradas en pubspec** → app crashea al pedir asset; test: `flutter run` carga logo en light/dark
2. **Fuente no declarada o peso faltante** → negrita falsa (fallback); test: pantalla tipográfica muestra negrita real
3. **Textos hardcodeados en widgets** → no cambian de idioma; test: cambiar idioma del sistema muestra EN/ES
4. **Plural ICU mal formado** → muestra llaves o valor incorrecto; test: 0, 1, 2+ reportes en ambos idiomas
5. **Delegados locales no conectados** → MaterialApp usa solo ES; test: `supportedLocales` incluye EN y delegado gen-l10n

---

### Task 1: Estructura de assets y clase Imagenes

**Files:**
- Create: `frontend/lib/core/constants/imagenes.dart`
- Modify: `frontend/pubspec.yaml` (assets section)
- Create: `frontend/assets/images/` (directorios 1.0x, 2.0x, 3.0x para logo light/dark)

**Interfaces:**
- Consumes: None
- Produces: `Imagenes.logoLight`, `Imagenes.logoDark` (String paths)

- [ ] **Step 1.1: Crear directorios de assets con variantes de densidad**
```bash
mkdir -p frontend/assets/images/1.0x
mkdir -p frontend/assets/images/2.0x
mkdir -p frontend/assets/images/3.0x
```

- [ ] **Step 1.2: Colocar logo del cliente en variantes (placeholder por ahora)**
- Copiar/crear logo light: `assets/images/1.0x/logo.png`, `2.0x/logo.png`, `3.0x/logo.png`
- Copiar/crear logo dark: `assets/images/1.0x/logo_dark.png`, `2.0x/logo_dark.png`, `3.0x/logo_dark.png`

- [ ] **Step 1.3: Crear clase `Imagenes` con rutas centralizadas**
```dart
// frontend/lib/core/constants/imagenes.dart
abstract final class Imagenes {
  static const _base = 'assets/images';
  static const logoLight = '$_base/logo.png';
  static const logoDark = '$_base/logo_dark.png';
}
```

- [ ] **Step 1.4: Declarar assets en pubspec.yaml con estructura de densidad**
```yaml
flutter:
  assets:
    - assets/models/
    - assets/images/
```

- [ ] **Step 1.5: Verificar que las imágenes cargan**
Run: `cd frontend && flutter run` (debug)
Expected: App compila sin errores de asset

- [ ] **Step 1.6: Commit**
```bash
git add frontend/lib/core/constants/imagenes.dart frontend/pubspec.yaml frontend/assets/images/
git commit -m "feat(assets): agregar estructura de imágenes con variantes de densidad y clase Imagenes"
```

---

### Task 2: Fuente del cliente y tema tipográfico

**Files:**
- Create: `frontend/assets/fonts/` (archivos de fuente con pesos)
- Modify: `frontend/pubspec.yaml` (fonts section)
- Modify: `frontend/lib/tema/tema_app.dart` (aplicar fontFamily en ThemeData)
- Create: `frontend/lib/features/typography/typography_sample_screen.dart` (pantalla de muestra)

**Interfaces:**
- Consumes: Task 1 (pubspec.yaml)
- Produces: `ThemeData` con `fontFamily` configurado

- [ ] **Step 2.1: Obtener/colocar fuente del cliente en assets/fonts/**
- Copiar archivos .ttf/.otf con pesos: Regular (400), Medium (500), SemiBold (600), Bold (700)
- Ejemplo: `ClienteFont-Regular.ttf`, `ClienteFont-Medium.ttf`, `ClienteFont-SemiBold.ttf`, `ClienteFont-Bold.ttf`

- [ ] **Step 2.2: Declarar fuente en pubspec.yaml**
```yaml
flutter:
  fonts:
    - family: ClienteFont
      fonts:
        - asset: assets/fonts/ClienteFont-Regular.ttf
          weight: 400
        - asset: assets/fonts/ClienteFont-Medium.ttf
          weight: 500
        - asset: assets/fonts/ClienteFont-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/ClienteFont-Bold.ttf
          weight: 700
```

- [ ] **Step 2.3: Aplicar fontFamily en tema_app.dart**
Modificar `crearTema()` para incluir `fontFamily: 'ClienteFont'` en `ThemeData`

- [ ] **Step 2.4: Crear pantalla de muestra tipográfica**
Pantalla que muestra todos los estilos de `AppTypography` con la nueva fuente

- [ ] **Step 2.5: Verificar negrita real (no sintética)**
Run: `cd frontend && flutter run` → navegar a pantalla tipográfica
Expected: Textos en Bold usan el archivo Bold.ttf, no síntesis

- [ ] **Step 2.6: Commit**
```bash
git add frontend/assets/fonts/ frontend/pubspec.yaml frontend/lib/tema/tema_app.dart frontend/lib/features/typography/
git commit -m "feat(fonts): agregar fuente del cliente con pesos y aplicar en tema"
```

---

### Task 3: Configuración de localización (gen-l10n)

**Files:**
- Create: `frontend/l10n.yaml`
- Create: `frontend/lib/l10n/app_es.arb`
- Create: `frontend/lib/l10n/app_en.arb`
- Modify: `frontend/pubspec.yaml` (generate: true, flutter_gen_l10n)
- Modify: `frontend/lib/app.dart` (delegados, supportedLocales)

**Interfaces:**
- Consumes: Task 2 (pubspec.yaml)
- Produces: Clases `AppLocalizations` generadas, delegados en MaterialApp

- [ ] **Step 3.1: Crear l10n.yaml con configuración**
```yaml
arb-dir: lib/l10n
template-arb-file: app_es.arb
output-localization-file: app_localizations.dart
output-class: AppLocalizations
synthetic-package: false
nullable-getter: false
```

- [ ] **Step 3.2: Crear app_es.arb con todos los textos de LoginScreen + plural/fecha/moneda**
Incluir: título, subtítulo, labels, hints, botones, mensajes error, tooltip, semanticLabel, plural (reportes), fecha, moneda
Cada entrada con `description`

- [ ] **Step 3.3: Crear app_en.arb con traducciones**
Mismas claves, textos en inglés, mismo formato ICU para plural/fecha/moneda

- [ ] **Step 3.4: Habilitar generate en pubspec.yaml**
```yaml
flutter:
  generate: true
```
Agregar `flutter_gen_l10n` a dev_dependencies

- [ ] **Step 3.5: Generar código y conectar delegados en app.dart**
Run: `cd frontend && flutter gen-l10n`
Modificar `MaterialApp`: `localizationsDelegates` incluye `AppLocalizations.delegate`, `supportedLocales` = [Locale('es'), Locale('en')], español primero

- [ ] **Step 3.6: Verificar generación y compilación**
Run: `cd frontend && flutter analyze && flutter run`
Expected: Sin errores, app usa localizaciones

- [ ] **Step 3.7: Commit**
```bash
git add frontend/l10n.yaml frontend/lib/l10n/ frontend/pubspec.yaml frontend/lib/app.dart
git commit -m "feat(l10n): configurar gen-l10n con ES/EN, plurales y delegados"
```

---

### Task 4: Migrar LoginScreen a localizaciones y assets

**Files:**
- Modify: `frontend/lib/features/auth/login_screen.dart`
- Test: Manual en dispositivo (capturas)

**Interfaces:**
- Consumes: Task 1 (Imagenes), Task 2 (Theme), Task 3 (AppLocalizations)

- [ ] **Step 4.1: Importar AppLocalizations e Imagenes en login_screen.dart**
- [ ] **Step 4.2: Reemplazar todos los textos hardcodeados por `AppLocalizations.of(context)!.clave`**
Incluir: tooltip, semanticLabel, SnackBar, textos de _DemoUsersCard

- [ ] **Step 4.3: Usar Imagenes.logoLight/Imagenes.logoDark según Theme.of(context).brightness**
Reemplazar `Icon(Icons.car_crash...)` por `Image.asset()` con logo correcto

- [ ] **Step 4.4: Verificar en dispositivo: ES, EN, light, dark, plural 0/1/2+, 200% font**
- Cambiar idioma del sistema/dispositivo
- Cambiar tema del sistema
- Probar plural con valores 0, 1, 2+
- Accesibilidad: letra al 200% en el idioma más largo (inglés)

- [ ] **Step 4.5: Tomar 4 capturas en el teléfono**
1. Español + modo claro
2. Inglés + modo claro
3. Español + modo oscuro
4. Pantalla tipográfica (muestra tipográfica)

- [ ] **Step 4.6: Commit final**
```bash
git add frontend/lib/features/auth/login_screen.dart
git commit -m "feat(login): integrar assets, fuente e i18n en pantalla de login (GPE S7)"
```

---

### Task 5: Verificación final y entrega

**Files:**
- Verify: Todo el proyecto

- [ ] **Step 5.1: flutter analyze limpio**
Run: `cd frontend && flutter analyze`
Expected: "No issues found!"

- [ ] **Step 5.2: flutter test pasa**
Run: `cd frontend && flutter test`
Expected: All tests pass

- [ ] **Step 5.3: Verificar commit message y capturas**
Commit message: "GPE S7: recursos y localización – Nombre"
4 capturas en teléfono listas para Canvas

- [ ] **Step 5.4: Push y enlace a Canvas**
```bash
git push origin derky
```
Subir enlace al commit + capturas a Canvas antes de 23:59