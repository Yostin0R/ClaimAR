# Siguiente paso: servicio backend para detectar partes del vehículo

## Objetivo

Convertir el detector YOLOv8-seg ya entrenado en un servicio backend interno
que reciba una imagen y devuelva las partes visibles del vehículo, su confianza,
su caja y su polígono de segmentación.

Este paso **no** debe determinar si una parte está dañada, asignar severidad,
sugerir cobertura, aprobar/rechazar un reclamo ni calcular una indemnización.
La salida es una observación sugerida por IA; una persona de la aseguradora
conserva la decisión.

## Estado actual verificado

- El checkpoint de nueve clases está en `models/yolov8n_seg_best.pt`. Está
  excluido de Git por las reglas de modelos de `claimar-ml/.gitignore`.
- Las métricas del entrenamiento seleccionado están en
  `reports/colab_test_metrics.json`. Reportan mAP@0.5 de segmentación de 0.878
  y mAP@0.5:0.95 de 0.772 sobre el conjunto de prueba de ese dataset.
- `src/claimar_ml/parts_detector.py` carga el checkpoint y entrega
  `part_code`, `confidence`, `box_xyxy` y `segmentation_xy`.
- `src/claimar_ml/api.py` implementa un servicio FastAPI interno separado de la
  API principal. Carga el checkpoint al iniciar, calcula su SHA-256, valida las
  clases, autentica con bearer token y limita tamaño, dimensiones y concurrencia.
- `claimar-api/docs/openapi.yaml` ya contiene el contrato de
  `POST /ia/detectar-partes` con multipart `image`, respuesta camelCase y
  `serviceBearerAuth`.
- La suite enfocada de API y detector pasa: 31 pruebas. La prueba de integración
  con el checkpoint local también se ejecutó en este entorno.
- Redocly valida el contrato con dos advertencias preexistentes (servidores de
  ejemplo/local y falta de respuesta 4xx en `/health`).
- No hay evidencia de despliegue, conexión desde la API principal/Flutter,
  artefacto de modelo versionado reproduciblemente ni validación con fotos
  reales autorizadas.
- El contrato actual define `POST /ia/clasificar` con `caseId` y opcionalmente
  `photoKeys`. Su respuesta exige severidad, confianza, cobertura, daños,
  alertas y versión de modelo. El detector de partes no puede proporcionar
  honestamente todos esos campos.
- Las capturas fotográficas actuales en Flutter son simuladas; todavía no son
  fotos reales tomadas y enviadas por la aplicación.

## Decisión de diseño que debe respetarse

Mantener la detección de partes como una operación independiente de la
clasificación completa del reclamo:

1. `POST /ia/detectar-partes` ya está implementado en el paquete ML con su
   propio contrato de entrada y salida.
2. No devolver una respuesta incompleta o inventada desde `/ia/clasificar`.
3. Antes de publicar el servicio, confirmar con el dueño de la API la ubicación
   e integración del backend y aprobar el cambio de OpenAPI ya propuesto.
4. Tratar el servicio como implementación local/interna hasta que exista
   evidencia de despliegue y conexión con la API principal.

## Alcance de esta fase

### Incluye

- Carga del checkpoint una sola vez al iniciar el proceso.
- Validación de modelo, clases y versión.
- Recepción y validación de imágenes JPEG o PNG.
- Ejecución del detector existente.
- Respuesta estructurada con detecciones de partes y metadatos de imagen.
- Autenticación/uso interno del servicio, límites de carga y errores explícitos.
- Pruebas unitarias, del endpoint y de inferencia real.
- Evaluación visual y medición de latencia con imágenes autorizadas.

### No incluye

- Clasificador de daños o severidad.
- Reglas de cobertura, fraude o aprobación de reclamos.
- Cambios en la interfaz Flutter o activación de la cámara real.
- Sustituir `POST /ia/clasificar` por el nuevo endpoint.
- Publicar el servicio sin autenticación o exponerlo directamente a Internet.
- Afirmar que el desempeño en fotos reales es igual al mAP medido en Colab.

## Plan de trabajo detallado

### 1. Confirmar el límite entre la API y el servicio ML

- [ ] Identificar el repositorio o equipo dueño de la implementación FastAPI.
- [ ] Confirmar si el servicio de inferencia vivirá dentro de la API principal o
  como servicio interno independiente del paquete `claimar-ml`.
- [ ] Acordar que la API principal será responsable de autenticación, permisos,
  asociación con el caso y acceso seguro a las fotos.
- [ ] Acordar que el servicio ML recibe solo imágenes autorizadas y devuelve
  detecciones; no decide sobre el reclamo.
- [ ] Definir la comunicación entre API y servicio ML (HTTP interno u otro
  mecanismo que ya use la infraestructura del proyecto).

**Salida de esta tarea:** ubicación del código, responsable y límite entre
API pública/interna y servicio de inferencia documentados antes de programar.

### 2. Definir el contrato de detección

Propuesta inicial para revisión del dueño de API:

- Método y ruta: `POST /ia/detectar-partes`.
- Visibilidad: solo servicio interno autenticado; no expuesto como endpoint
  público sin autorización.
- Entrada: una imagen JPEG o PNG. Si el flujo necesita asociar la foto a un
  reclamo, aceptar un identificador de caso/ángulo como metadatos validados por
  la API, nunca como sustituto de la autorización.
- Salida: versión del modelo, dimensiones de la imagen y lista `detections`.
- Cada detección incluiría:
  - `partCode`: uno de los nueve códigos ClaimAR.
  - `confidence`: número entre 0 y 1.
  - `bbox`: coordenadas de caja en píxeles, con orden explícito
    `[x1, y1, x2, y2]`.
  - `segmentation`: polígono de puntos `[x, y]` en píxeles, si el modelo lo
    devolvió.
- Las coordenadas deben referirse a la imagen original. Incluir `imageWidth` y
  `imageHeight` para que el consumidor pueda interpretar las coordenadas.
- Si no se detecta ninguna parte, responder correctamente con una lista vacía;
  no convertirlo en un error ni inventar detecciones.
- No llamar `partCode` un “daño”; una parte detectada puede estar intacta.

**Errores que el contrato debe contemplar:** formato no soportado, imagen
corrupta, tamaño excedido, solicitud no autorizada, modelo no disponible y fallo
de inferencia. Usar los códigos HTTP y el formato de error estándar de la API.

- [ ] Revisar este payload con el dueño de la API y el consumidor móvil/web.
- [ ] Actualizar OpenAPI solo después de aprobar el endpoint y los esquemas.
- [ ] Validar el contrato con el linter Redocly configurado en el proyecto; no
  modificar otros elementos del contrato para ocultar fallos preexistentes.

### 3. Preparar una distribución reproducible del modelo

El checkpoint y el reporte están excluidos de Git. No quitar esa exclusión ni
commitear el binario de 7 MB solo para que el servicio lo encuentre.

- [ ] Elegir el mecanismo de artefactos ya aceptado por el proyecto
  (por ejemplo, almacenamiento de modelos/versiones o DVC si está configurado
  para ese flujo).
- [ ] Publicar el checkpoint como artefacto versionado y registrar su SHA-256.
- [ ] Versionar junto al artefacto las métricas y el catálogo ordenado de clases.
- [ ] Definir una ruta configurable para el modelo, con valor por defecto
  explícito para desarrollo y configuración externa para despliegue.
- [ ] Fallar con un mensaje claro si falta el modelo; no descargar un checkpoint
  desconocido ni sustituirlo silenciosamente por pesos genéricos.
- [ ] Registrar versión/checksum del modelo en la configuración de despliegue
  y en `modelVersion` de las respuestas.

Antes de desplegar, verificar que el checkpoint distribuido tenga las mismas
nueve clases, en el mismo orden, que `PART_CODES` en
`src/claimar_ml/parts_detector.py`.

### 4. Implementar y endurecer la capa HTTP

La clase `PartsDetector` y la capa FastAPI están implementadas en `claimar-ml`.
Se validaron localmente; lo que no está marcado sigue pendiente:

- [x] Crear el punto de entrada FastAPI como servicio interno del paquete ML.
- [x] Cargar y validar el detector durante el ciclo de vida de la aplicación,
  no una vez por cada solicitud.
- [x] Aceptar solo JPEG/PNG y validar el contenido real de la imagen; no confiar
  únicamente en el nombre o `Content-Type` enviado por el cliente.
- [x] Establecer límites de tamaño (10 MB por defecto) y dimensiones
  (40 megapíxeles por defecto); confirmar valores con infraestructura antes del
  despliegue.
- [x] Usar un archivo temporal seguro que se elimina al cerrar su contexto.
- [x] Serializar inferencias a una por proceso y ejecutarlas fuera del event loop.
- [x] Traducir errores de inferencia a respuestas explícitas, registrar el
  detalle técnico en servidor y no exponer stack traces al cliente.
- [x] No registrar bytes ni imágenes en los logs de la ruta de inferencia.
- [x] Añadir `/health` y `/readiness`; readiness comprueba que el detector está
  cargado.
- [x] Requerir bearer token de servicio de al menos 32 caracteres.
- [ ] Aplicar y verificar restricciones de red/configuración del entorno de
  despliegue.
- [ ] Acordar los valores de límites con infraestructura y medirlos en el
  hardware objetivo.

### 5. Probar sin depender del checkpoint en cada prueba

- [x] Probar el adaptador HTTP con detector falso: varias detecciones,
  detecciones vacías y máscara ausente.
- [x] Probar formato, contenido, tamaño, dimensiones y solicitudes no
  autenticadas.
- [x] Comprobar que los fallos de inferencia son 500 explícitos y no respuestas
  exitosas vacías.
- [x] Comprobar que la respuesta no incluye severidad, daño confirmado ni
  cobertura.
- [x] Ejecutar la prueba de integración con el checkpoint local disponible
  (sobre una imagen sintética; no evalúa calidad).
- [x] Confirmar que la integración se omite si falta el artefacto y que el
  arranque real falla si falta token o checkpoint.
- [x] Ejecutar `pytest -q tests/test_api.py tests/test_parts_detector.py`:
  31 pasaron.
- [ ] Probar con una imagen fija autorizada, resultado esperado y tolerancias
  acordadas.

### 6. Validar con imágenes reales autorizadas

El resultado actual de Colab es una medida sobre su conjunto de test, no una
garantía para fotos de inspección ClaimAR. Antes de usar el modelo en reclamos:

- [ ] Conseguir permiso y usar fotos de prueba sin datos personales innecesarios.
- [ ] Crear una muestra representativa de tomas frontales, traseras, laterales,
  detalles, distintas iluminaciones, oclusiones y condiciones de cámara.
- [ ] Etiquetar partes visibles y revisar que las clases se correspondan con el
  catálogo ClaimAR de nueve partes.
- [ ] Revisar manualmente falsos positivos, falsos negativos y polígonos
  incorrectos por clase.
- [ ] Reportar métricas por clase y globales; no limitarse a una sola métrica.
- [ ] Medir latencia y memoria en el hardware de despliegue objetivo. Acordar un
  objetivo medible con el equipo antes de declarar que cumple.
- [ ] Registrar fallos y limitaciones para que el consumidor pueda mostrar el
  resultado como preliminar y pedir revisión humana.

### 7. Conectar con el flujo ClaimAR después de validar el servicio

- [ ] La API principal obtiene las fotos del caso desde el almacenamiento
  autorizado y llama al servicio interno.
- [ ] Asociar cada respuesta con su caso y ángulo, conservando trazabilidad de
  versión del modelo y fecha de inferencia.
- [ ] Definir idempotencia/reintentos en el nivel de API sin duplicar registros
  ni perder errores.
- [ ] Mostrar únicamente “partes detectadas por IA” y sus confianzas; no
  etiquetarlas como daños confirmados.
- [ ] Mantener una acción humana de confirmar/corregir. No aprobar cobertura ni
  indemnización automáticamente.
- [ ] Integrar con `/ia/clasificar` solo cuando existan modelos/servicios
  validados para los campos que ese contrato exige, o tras diseñar y aprobar
  explícitamente un cambio contractual compatible.

### 8. Actualizar los documentos del proyecto al cerrar

Se sincronizaron los documentos con la implementación local comprobada, sin
presentarla como desplegada:

- [x] `CLAIMAR_ML_INTEGRATION.md`: documenta endpoint, auth, límites,
  validaciones, estado local y brechas de despliegue.
- [x] `CLAIMAR_IA_PROGRESS.md`: registra las pruebas y dependencias pendientes.
- [x] `CLAIMAR_IA_MISSING.md`: cierra solo la brecha de implementación del
  endpoint y conserva pendientes de datos/operación.
- [x] `CLAIMAR_IA_CONTEXT.md`: distingue la detección de partes de daños,
  severidad y cobertura.
- [x] Revisar referencias y reemplazar afirmaciones obsoletas de que el
  servidor HTTP no está implementado.
- [x] Mantener `claimar-api/docs/openapi.yaml` como contrato y validar con
  Redocly; el linter no reportó errores, solo dos advertencias preexistentes.
- [x] Registrar pruebas y limitaciones sin incluir credenciales ni imágenes.

## Criterios de aceptación

El paso se considera terminado solo cuando:

1. El servicio carga una versión identificable del checkpoint y valida las
   nueve clases esperadas.
2. Una solicitud autenticada con imagen válida devuelve una respuesta conforme
   al contrato aprobado, con caja y polígono interpretables en coordenadas de
   la imagen.
3. Una imagen sin detecciones devuelve una lista vacía válida.
4. Imágenes inválidas, solicitudes no autorizadas, cargas excesivas y fallos de
   modelo producen errores explícitos y no respuestas exitosas engañosas.
5. Las pruebas unitarias, de endpoint y de integración acordadas pasan.
6. El checkpoint no se incorpora accidentalmente al control de versiones; su
   versión y checksum se pueden reproducir desde el mecanismo de artefactos.
7. El endpoint no produce severidad, daño confirmado, cobertura ni decisión de
   reclamo.
8. Las métricas/limitaciones en fotos reales y la latencia objetivo quedan
   registradas y aprobadas antes de su uso operativo.
9. Los documentos relacionados enumerados en §8 reflejan fielmente qué se
   completó, qué sigue pendiente y qué evidencias respaldan el estado.

## Riesgos y decisiones pendientes

| Tema | Riesgo | Decisión necesaria |
|---|---|---|
| Integración del backend | El servicio FastAPI existe en `claimar-ml`, pero no hay evidencia de despliegue ni conexión con la API principal. | Confirmar dueño, infraestructura y flujo de llamadas internas. |
| Compatibilidad del contrato | `/ia/clasificar` exige severidad y cobertura, que el detector no predice. | Mantener detección separada o aprobar una evolución del contrato. |
| Calidad fuera del dataset | Las fotos reales pueden diferir de Roboflow. | Medir en una muestra autorizada y revisar errores por clase. |
| Distribución del checkpoint | El modelo está ignorado por Git. | Elegir almacenamiento/versionado reproducible y checksum. |
| Uso en móvil | La cámara Flutter es simulada y TFLite no está conectado al flujo. | Posponer esa integración hasta tener captura real y contrato del backend. |

## Orden recomendado para continuar

1. Acordar con el equipo la distribución versionada del checkpoint fuera de Git.
2. Confirmar dueño, despliegue y restricciones de red del servicio interno.
3. Conseguir fotos reales autorizadas; validar calidad por clase y medir latencia.
4. Conectar la API principal/Flutter sin presentar detecciones como daños o
   decisiones.
5. Planear por separado el dataset y modelo de daños/severidad.
