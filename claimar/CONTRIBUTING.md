# ClaimAR — Guía de contribución

## 1. Antes de contribuir

Leer obligatoriamente, en este orden:
1. `.cerebro` — directrices persistentes para agentes de IA y humanos.
2. `CLAIMAR_ARCHITECTURE.md` — arquitectura maestra ClaimAR 2.0.
3. `AGENTS.md` — reglas del proyecto (incluidos los anidados).
4. Especificación vigente, roadmap y contratos relevantes.

## 2. Protocolo antes de modificar código

- Inspeccionar archivos reales, `git status`, `git diff`, rama y pruebas relevantes. No inventar contenido.
- Preservar cambios ajenos y trabajo sin commit. No `reset`, `clean`, `force push`, borrados masivos, publicación, despliegue ni migración destructiva sin autorización explícita.
- Identificar objetivo, alcance, dependencias, contratos, riesgos de datos, compatibilidad y criterios de aceptación. Para cambios grandes, presentar plan incremental y obtener aprobación antes de decisiones irreversibles.
- Reutilizar componentes y patrones existentes. Preferir el cambio mínimo correcto; no refactorizar áreas ajenas ni introducir dependencias por moda.
- Verificar licencia, soporte, compatibilidad, costo y seguridad de nuevas tecnologías. Registrar ADR si cambia arquitectura, proveedor, esquema, contrato o modelo de seguridad.
- No migrar automáticamente FastAPI a C# ni Provider a Riverpod: son propuestas pendientes de validación del equipo.

## 3. Estructura de ramas y commits

- Rama protegida: `main` (o `Staging` según convenio del equipo).
- Ramas de trabajo: `feature/`, `fix/`, `refactor/`.
- Commits: [Conventional Commits](https://www.conventionalcommits.org/) + [SemVer](https://semver.org/).
  Ejemplo: `feat(auth): agregar login con OIDC PKCE`

## 4. Flujo de pull request

1. Crear rama desde `main`/`Staging`.
2. Implementar cambio mínimo y correcto.
3. Ejecutar verificaciones pertinentes (`flutter analyze`, `flutter test`, `pytest`, validación OpenAPI).
4. Abrir PR revisado por al menos un miembro del equipo.
5. Merge solo si pruebas pasan y documentación está actualizada.

## 5. Pruebas obligatorias

- Flutter: `flutter analyze` y `flutter test` deben pasar sin issues.
- ML: `pytest` en `services/ml/tests/`.
- Backend: `dotnet test` (si stack aprobado) o equivalente.
- UI: verificar claro/oscuro, español/inglés, texto grande, horizontal, tablet y accesibilidad (TalkBack).
- No debilitar tests para hacerlos pasar. Si no se pueden ejecutar, declarar motivo y comandos pendientes.

## 6. Cierre de cada cambio

Revisar `diff` final, evitar cambios accidentales, actualizar contratos, pruebas y documentación afectados. Registrar decisiones y riesgos pendientes. Entregar resumen de archivos modificados, comportamiento, pruebas realmente ejecutadas y resultados, pruebas no ejecutadas, limitaciones, decisiones tomadas sin guía explícita y pasos de verificación/rollback.

No declarar listo para producción sin evidencia. No dejar placeholders en funcionalidades declaradas completas.
