# AGENTS.md · ClaimAR

App Flutter de inspección de siniestros vehiculares. La IA **sugiere**; la decisión la toma
una persona de la aseguradora. Eso no es negociable en UI ni en API.

## Comandos

```bash
cd frontend
flutter analyze            # debe quedar en "No issues found!"
flutter test               # tests de layout y widgets
flutter run -d <device>

npx @redocly/cli lint claimar-api/docs/openapi.yaml   # contrato de la API
```

## Arquitectura

```
frontend/lib/
  tema/          tema_app.dart: temaClaro, temaOscuro, ColoresEstado, ColoresVisor, modoTema
  core/theme/     app_spacing.dart · app_typography.dart
  core/ui/        breakpoints, primitivas responsivas
  shared/         modelos, mock_repository, widgets comunes
  features/       una carpeta por pantalla
claimar-api/docs/ openapi.yaml (fuente de verdad) + swagger.html
```

## Reglas de UI

1. **Todo estilo sale del tema.** Nada de `Color(0x...)`, `fontSize:` ni `EdgeInsets` con
   números mágicos en una pantalla. Se usa `context.colores` (colorScheme), `context.estados` (ColoresEstado), `context.textos`,
   `AppSpacing`, `AppRadius`. Excepción: pintura con `CustomPainter` y la vista de cámara/AR.
2. **Responsive por restricciones**, no por ancho de teléfono: `LayoutBuilder`/`AppBreakpoints`
   (compact <600, medium 600-900, expanded >900). Prohibido `GridView.count` con columnas fijas:
   usa `ResponsiveGrid` (`maxCrossAxisExtent`).
3. **Área táctil ≥ 48dp** (`AppTouch.min`, ley de Fitts), aunque el ícono sea menor.
4. **Contraste AA**: texto 4.5:1, UI 3:1. El ámbar `#F9A825` no se usa como texto sobre blanco;
   para severidad "moderado" en texto va `AppColors.warning`.
5. **Una sola acción primaria por pantalla** y visible sin scroll cuando la tarea la necesita.
6. **Estados obligatorios**: vacío, cargando y error en toda lista o formulario. Sin excepción.
7. **Cada decisión visual o de interacción se justifica con una ley de UX** (Fitts, Von Restorff,
   Hick, Miller, Chunking, Zeigarnik, Prägnanz, Semejanza, Proximidad, Conectividad uniforme,
   Región común, Doherty, Goal-gradient, Jakob, Tesler, Pareto, Peak-End, Estética-Usabilidad).
   Si no hay ley que la sostenga, no se hace.
8. **Español** en todo texto visible y en comentarios de dominio.

## Ponytail (modo por defecto)

- El cambio más pequeño que resuelve la tarea completa; borrar antes que agregar.
- Reusar lo que ya existe en el repo antes de escribir algo nuevo.
- No agregar dependencias por conveniencia: cero paquetes nuevos sin justificarlo.
- No abstraer "para el futuro". Sin opciones ni configuración que nadie pidió.
- Toda lógica no trivial deja un test pequeño. Nada de código sin verificar.
- Al terminar: `flutter analyze` limpio y la verificación que corresponda.

## Convenciones

- Commits en español, modo imperativo, un tema por commit.
- No commitear secretos; las credenciales de demo están en el README a propósito.
- No se toca `.agents/skills/` ni se "arregla" el contrato OpenAPI para que pase el linter.

## Directriz base (obligatoria)

Antes de cualquier análisis, planificación o modificación de ClaimAR, lee `.cerebro` y `CLAIMAR_ARCHITECTURE.md` en la raíz del repositorio. Aplica sus directrices junto con este AGENTS.md y los AGENTS.md anidados pertinentes. Si existen contradicciones o decisiones pendientes, decláralas y solicita aprobación cuando corresponda. Al finalizar, informa cambios, pruebas, riesgos y limitaciones.
