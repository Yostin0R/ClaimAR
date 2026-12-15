# UNIVERSIDAD INTERNACIONAL DEL ECUADOR (UIDE) - Sede Loja
**Carrera de Ing. Tecnologías de la Información**

# PERFIL DEL PROYECTO INTEGRADOR: ClaimAR — **Solo Daños Vehiculares**

> Aplicación móvil que agiliza la inspección y validación de **siniestros de vehículos** (choques, colisiones, volcaduras, atropellos) con IA y realidad aumentada.

| Campo | Detalle |
| :--- | :--- |
| **Cliente** | Aseguradora o empresa local de inspección de siniestros **automotrices** |
| **Integrantes** | Yostin Ruiz, Santiago Rios, Derky Sanchez |
| **Docente** | Richard Armijos (Programación Móvil) |
| **Nivel y periodo** | 5 ciclo, Octubre 2026 - Febrero 2027 |
| **Fecha** | Loja, 12 de noviembre de 2026 |

---

## 1. Resumen ejecutivo

Las inspecciones de **siniestros vehiculares** se registran hoy con fotos enviadas por WhatsApp, formularios separados y transcripción manual, lo que genera demoras, evidencia incompleta y riesgo de fraude. **ClaimAR** es una aplicación móvil para que los inspectores de una aseguradora registren **daños en vehículos** (autos, motos, camiones ligeros) con fotografías, geolocalización, realidad aumentada (AR: marcas digitales superpuestas sobre la imagen de la cámara) y formularios digitales.

El sistema organiza la evidencia, propone una **clasificación preliminar de severidad del daño vehicular** con inteligencia artificial y genera un informe para el ajustador, que conserva la decisión final. En la semana 16 se entregará una app Flutter en prueba interna de Google Play, conectada a una API propia, con trabajo sin conexión, notificaciones, panel de revisión e informe digital.

---

## 2. Problema y contexto (Solo vehicular)

**Qué pasa hoy.** Cuando un asegurado reporta un **siniestro automovilístico** (choque, colisión, vuelco, atropello, choque contra objeto fijo), un inspector visita el lugar, toma fotografías con su teléfono, las envía por WhatsApp, llena un formulario en papel o en un documento aparte y, ya en oficina, alguien transcribe los datos al expediente. El ajustador revisa manualmente ese material disperso.

**A quién le pasa y qué provoca.** Afecta al inspector, al ajustador, al supervisor y al cliente asegurado:
* Fotografías sin ubicación ni fecha verificables y evidencia incompleta, que obligan a repetir la visita al taller o lugar del accidente.
* Duplicidad de información y errores de transcripción que distorsionan la valoración del daño vehicular.
* Demoras en la resolución del reclamo y comunicación repetida entre cliente, inspector y aseguradora.
* Espacio para intentos de fraude: fotos reutilizadas de otros siniestros, daños previos presentados como nuevos, ubicación incompatible con el parte policial.

**Evidencia del contexto (fuentes públicas).**
* El ramo de **vehículos es el segundo más demandado** del mercado asegurador ecuatoriano: 17,9% de las primas en el primer semestre de 2026, periodo en que el sector emitió USD 1.261 millones (Primicias, 2026).
* Según la Agencia Nacional de Tránsito, los **choques entre vehículos representaron el 46,3%** de los siniestros viales del primer trimestre de 2025, y solo tres de cada diez vehículos del país están asegurados (KCH Comunicación, 2025).
* El artículo 42 de la Ley General de Seguros fija un plazo (30 días) para que la aseguradora pague u objete el reclamo una vez completa la documentación; cada visita repetida o expediente incompleto consume parte de ese plazo (Código Orgánico Monetario y Financiero, 2014).

---

## 3. Cliente y usuarios (Enfoque vehicular)

| Institución o área | Persona de contacto (cargo) | Tipo de usuario | Qué gana |
| :--- | :--- | :--- | :--- |
| Aseguradora - Siniestros Autos | Jefe de siniestros automotrices | Inspector de campo vehicular | Registra evidencias de daños en vehículos desde el teléfono y trabaja sin conexión |
| Aseguradora - Siniestros Autos | Jefe de siniestros automotrices | Ajustador de seguros de autos | Recibe un expediente organizado por vehículo y prioriza casos por severidad |
| Aseguradora - Operaciones | Supervisor de inspecciones vehiculares | Supervisor | Revisa productividad, tiempos y casos sospechosos en siniestros autos |
| Aseguradora - Atención al cliente | Hispana de Seguros | Cliente asegurado (beneficiario indirecto) | Obtiene un proceso más rápido y transparente para su reclamo de auto |
| Empresa de inspección | Administrador | Administrador | Controla órdenes de inspección vehicular, inspectores y reportes |
| Área de seguridad | Analista antifraude vehicular | Analista antifraude | Identifica patrones anómalos entre reclamos de autos (fotos repetidas, daños previos, ubicaciones falsas) |

---

## 4. Objetivos

### Objetivo general
Desarrollar una aplicación móvil que permita registrar, validar y organizar **inspecciones de siniestros vehiculares** mediante geolocalización, evidencia fotográfica, realidad aumentada e inteligencia artificial.

### Objetivos específicos
1. Registrar un **siniestro vehicular** con fotografías, ubicación, fecha, descripción de daños en el vehículo y datos del asegurado en menos de cinco minutos.
2. Actualizar casos sin conexión a Internet y sincronizarlos con el servidor al recuperar la señal, sin pérdida de datos (talleres, zonas rurales, parqueaderos subterráneos).
3. Clasificar preliminarmente el **daño vehicular** con un modelo de visión artificial (daño leve/moderado/grave/pérdida total), mostrar su nivel de confianza y alertar inconsistencias básicas (fotografías repetidas, daños previos detectados, ubicación incompatible con el parte).
4. Generar un informe digital con evidencias fotográficas del vehículo, ubicación del siniestro, observaciones del inspector, severidad estimada y estado del caso, visible para el supervisor en el panel de revisión.

---

## 5. Alcance

### Módulos del producto mínimo (semana 16) — **Solo Vehicular**

| Aplicación móvil (Inspector vehicular) | Servidor, panel y calidad |
| :--- | :--- |
| Inicio de sesión y roles (inspector/ajustador/supervisor/admin) | API propia y sincronización de casos vehiculares |
| Lista de casos de siniestros autos asignados y registro de siniestro vehicular | Clasificación preliminar de **daño vehicular** con IA (leve/moderado/grave/pérdida total) |
| Captura de fotografías del vehículo dañado (múltiples ángulos obligatorios) | Panel web de revisión para ajustador y supervisor |
| Geolocalización y mapa del lugar del accidente | Generación de informe digital de siniestro vehicular |
| Funcionamiento sin conexión (offline-first con SQLite) | Historial de cambios (auditoría) por caso vehicular |
| **Visualización AR** de zonas dañadas sobre el vehículo (superposición de máscaras de daño) | Pruebas automatizadas |
| Notificaciones push (nuevo caso asignado, cambio de estado, sync completada) | Publicación en prueba interna de Google Play |

### Tipos de siniestros vehiculares cubiertos
- Choque entre dos o más vehículos
- Colisión contra objeto fijo (poste, muro, guardarraíl)
- Vuelco / volcadura
- Atropello a peatón/ciclista (daño al vehículo)
- Caída de objetos (árbol, escombros) sobre vehículo
- Incendio del vehículo
- Robo / hurto del vehículo (daños por recuperación)
- Daños por fenómenos naturales (granizo, inundación, caída de árboles)

### Ángulos fotográficos obligatorios (checklist del inspector)
1. **Frontal** (paragolpes, capó, faros, parrilla)
2. **Trasera** (paragolpes, maletero, luces traseras)
3. **Lateral izquierdo** (puertas, guardabarros, estribera)
4. **Lateral derecho** (puertas, guardabarros, estribera)
5. **Detalle de cada daño** (abolladura, rayón, rotura, desplome)
6. **VIN / placa** (identificación del vehículo)
7. **Contexto** (lugar del accidente, señalización, otras partes involucradas)

### Lo que **NO** se hará este semestre
* Aprobar o rechazar automáticamente un reclamo vehicular, ni sustituir al ajustador humano.
* Calcular el valor definitivo de la indemnización ni costos de reparación (solo severidad estimada).
* Realizar pagos ni emitir diagnóstico legal/pericial oficial.
* Conectarse al sistema real de una aseguradora ni integrar varias compañías.
* Detectar fraude con certeza absoluta: solo se señalan inconsistencias para revisión humana (fotos repetidas entre casos, daños previos en base de datos, GPS incompatible).
* Reconstrucción 3D completa del vehículo.
* Inspección de viviendas, locales comerciales, cultivos, ni otros ramos no automotrices.
* Uso de datos personales reales sin autorización: el prototipo trabaja con datos ficticios de vehículos y siniestros.

---

## 6. Solución técnica (Enfoque vehicular)

El inspector vehicular trabaja en la app, que guarda cada caso de siniestro auto en el teléfono y lo envía cifrado al servidor propio del proyecto; el servidor clasifica las fotos del vehículo dañado, guarda los datos y los sirve al panel web del ajustador y del supervisor.

### Diagrama de arquitectura

```text
+-----------------------------------+           +-----------------------------------+
|   App móvil Flutter (Inspector    |           |      Panel web de revisión        |
|   vehicular)                      |           |      Ajustador y supervisor       |
| Cámara · GPS · AR · SQLite local  |           |      (casos de autos)             |
+-----------------------------------+           +-----------------------------------+
                 ^                                                ^
                 | HTTPS / JSON: caso vehicular,                 | HTTPS / JSON: expediente auto,
                 | fotos vehículo, coords,                       | severidad vehículo, informe auto
                 | descripción daños                             |
                 v                                                v
+-----------------------------------------------------------------------------------+
|                        API REST de ClaimAR (Backend propio)                       |
|        Autenticación · Siniestros Autos · Evidencias Vehículo · IA ·              |
|        Notificaciones · Informes Vehiculares                                       |
+-----------------------------------------------------------------------------------+
          ^                               ^                               ^
          | Datos estructurados           | Imágenes vehículo             | Mapas y avisos push
          v                               v                               v
+-------------------+         +-----------------------+         +-------------------+
|    PostgreSQL     |         |   Almacenamiento de   |         | Servicios externos|
| Casos autos,      |         |        objetos        |         | Google Maps SDK · |
| usuarios, roles,  |         | Fotos vehículo y      |         | Firebase Cloud Msg|
| IA, auditoría     |         | metadatos (EXIF, GPS) |         |                   |
+-------------------+         +-----------------------+         +-------------------+
```

### Stack tecnológico

| Capa | Tecnología | Por qué se eligió |
| :--- | :--- | :--- |
| **Aplicación móvil** | Flutter | Un solo código para Android; es el marco de trabajo de la materia |
| **Gestión de estado** | Riverpod o Provider | Mantiene sincronizadas las pantallas con los datos del caso vehicular |
| **Persistencia local** | SQLite | Base de datos dentro del teléfono: permite trabajar sin conexión en talleres/zonas rurales |
| **Backend** | API REST propia | Servidor que separa la app de los datos y sirve también al panel web |
| **Base de datos** | PostgreSQL | Maneja datos estructurados, relaciones (caso-auto-partes-daños) y auditoría |
| **Imágenes vehículo** | Almacenamiento de objetos | Evita guardar archivos pesados dentro de las tablas; metadatos EXIF + GPS |
| **IA Vehicular** | ML Kit / Modelo Python (YOLO/Detectron2) | Detección de partes de auto (paragolpes, capó, puertas, faros) + clasificación severidad daño |
| **Mapas** | Google Maps SDK | Muestra ubicación del siniestro, del inspector, talleres cercanos, casos previos en zona |
| **Notificaciones** | Firebase Cloud Messaging | Avisa al inspector de casos nuevos, cambios de estado, sync completada |
| **Seguridad** | HTTPS, roles (RBAC), tokens JWT | Cifra la comunicación y limita lo que cada usuario ve (inspector ve sus casos, ajustador ve todos) |
| **DevOps** | GitHub Actions y Docker | Ejecuta pruebas y despliegues de forma automática y repetible |

> **Nota de seguridad y resiliencia:** Las claves de servicios externos (Google Maps, Firebase) se guardan en variables de entorno o configuración segura, nunca en repositorio público. Si el servidor no responde, la app guarda el caso vehicular en el teléfono (SQLite) y lo sincroniza después. Las fotos del vehículo se comprimen y suben en background.

---

## 7. Articulación con las materias del nivel (Enfoque vehicular)

| Materia | Docente | Parte del proyecto que le corresponde | Tema del sílabo que se aplica | Entregable calificable | Semana |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Programación Móvil** | Richard Armijos | App Flutter: cámara, galería vehículo, mapas accidente, SQLite offline, notificaciones, publicación Play | APIs REST, estado y navegación, almacenamiento, geolocalización, pruebas y publicación | App firmada y demostración en teléfono (flujo completo siniestro auto) | 5, 10, 16 |
| **Ingeniería de Software** | Charlie Cardenas | Requisitos vehiculares, arquitectura, API simulada autos, pruebas, riesgos, Scrum, CI/CD | Scrum, historias de usuario, UML, CI/CD, calidad y gestión de riesgos | SRS, diagramas, backlog, pruebas y pipeline | 5, 10, 16 |
| **Inteligencia Artificial** | Milton Palacios | **Clasificación preliminar de daño vehicular** (leve/moderado/grave/total) e imágenes sospechosas | Visión artificial, modelos preentrenados (YOLO, Detectron2), métricas, ética | Modelo entrenado, matriz de confusión, código ético IA vehicular | 10, 16 |
| **Minería de Datos** | Byron Acaro | Análisis histórico de **reclamos automotrices** (datos sintéticos) y patrones de fraude vehicular | EDA, preprocesamiento, clustering, Random Forest, SVM | Notebook documentado y reporte de resultados (fraude autos) | 10, 16 |
| **Estructura de Datos** | Charlie Cardenas | Priorización de casos autos, rutas inspector-taller, detección de fotos repetidas vehículo | Grafos, tablas hash, colas de prioridad, análisis de complejidad | Implementación y comparación de estructuras (cola prioridad severidad, hash fotos) | 5, 10, 16 |
| **Gestión y Seguridad en Redes** | Juan Sanmartin | Protección de la API vehicular, usuarios, dispositivos inspectores, registros de siniestros | AAA, ACL, VPN, Syslog, segmentación y auditoría | Topología segura, configuración y memoria técnica (red aislada siniestros) | 10, 16 |

---

## 8. Cronograma (Enfoque vehicular)

| Fase | Semana | Qué estará listo (Solo vehicular) | Materias que revisan |
| :--- | :--- | :--- | :--- |
| **Fase I** | 1-5 (entrega: 5) | Cliente aseguradora autos confirmado, entrevista, requisitos e historias de usuario vehiculares, arquitectura inicial, prototipo pantallas (lista casos auto, registro siniestro, cámara ángulos), login, navegación, primer endpoint API autos | Programación Móvil, Ingeniería de Software, Estructura de Datos |
| **Fase II** | 6-10 (entrega: 10) | Registro siniestro vehicular completo, cámara con guía ángulos obligatorios, SQLite offline, geolocalización accidente, sincronización diferida, notificaciones push, **primera versión modelo IA daño vehicular** (clasificación 4 clases + confianza) | Programación Móvil, Inteligencia Artificial, Minería de Datos, Ingeniería de Software |
| **Fase III (avance interno)** | 11-15 | **AR sobre vehículo** (máscaras daño superpuestas en cámara), panel web revisión ajustador/supervisor, análisis de riesgo/fraude vehicular (fotos repetidas, daños previos, GPS sospechoso), pruebas integradas, seguridad red, optimización offline, generación informe PDF siniestro auto | Gestión y Seguridad en Redes, Estructura de Datos, Inteligencia Artificial |
| **Entrega final** | 16 | **App firmada en prueba interna Google Play** (flujo completo: notificación → GPS → 7 fotos guiadas → AR daño → IA severidad → offline → sync → panel ajustador → informe PDF), API funcionando, demostración en vivo, informe técnico y defensa | Todas |

---

## 9. Equipo y roles (Enfoque vehicular)

| Integrante | De qué responde (Vehicular) |
| :--- | :--- |
| **Yostin Ruiz** | Líder de la app Flutter: navegación casos auto, estado, cámara con guía ángulos vehiculares, mapas accidente, SQLite offline, notificaciones, publicación Google Play |
| **Santiago Rios** | Líder de backend: API REST siniestros autos, PostgreSQL (casos, vehículos, partes, daños), seguridad (roles, JWT, auditoría), relación con cliente aseguradora |
| **Derky Sanchez** | Líder de IA y datos vehiculares: **modelo clasificación daño auto** (leve/moderado/grave/total), detección partes vehículo (YOLO), minería datos reclamos autos (fraude), **AR máscaras daño**, pruebas, documentación |

*Todos programan, prueban y defienden el proyecto; el rol indica de qué responde cada uno, no exclusividad.*

---

## 10. Riesgos (Enfoque vehicular)

| Riesgo | Probabilidad | Impacto | Qué haremos si ocurre |
| :--- | :--- | :--- | :--- |
| La aseguradora cliente no responde o no entrega evidencia de casos reales autos | Alta | Alto | Usar una **aseguradora ficticia validada** con entrevistas documentadas a peritos/inspectores de autos del sector |
| La API propia aún no existe o falla | Media | Alto | **API simulada desde Fase I** (mock server); la app guarda el caso vehicular localmente y sincroniza después |
| No existen datos reales de daños vehiculares etiquetados | Alta | Alto | **Datos sintéticos** (render 3D daños en modelos de auto), conjuntos públicos (COCO, Pascal VOC adaptado, datasets daños auto Kaggle), fotografías tomadas en condiciones controladas (taller convenio, chatarrería) |
| La IA no clasifica correctamente el daño vehicular | Alta | Medio | Presentarla como **apoyo al ajustador** y mostrar **siempre el nivel de confianza**; umbral bajo → "requiere revisión humana" |
| Problemas con AR en algunos teléfonos (sin ARCore, cámara mala) | Media | Medio | **Modo alternativo**: marcado manual de zonas dañadas sobre la fotografía (editor de máscaras táctil), sin AR |
| Pérdida de conectividad en campo (talleres, zonas rurales, parqueaderos subterráneos) | Alta | Alto | **SQLite offline-first** + sincronización posterior automática al recuperar señal; cola de envío persistente |
| Exposición de datos personales vehiculares (LOPDP: placa, VIN, propietario, parte policial) | Media | Alto | **Datos ficticios** en prototipo, anonimización (hash placa/VIN), roles estrictos (inspector no ve otros casos), cifrado en tránsito y reposo, consentimiento si se usan datos reales |
| Tiempo insuficiente para completar todo | Alta | Alto | **Priorizar el producto mínimo vehicular**: 1) Registro 7 ángulos + GPS + offline, 2) IA severidad 4 clases, 3) Sync + panel ajustador, 4) Informe PDF. AR y antifraude avanzado quedan como **extensión post-semestre** |
| Un integrante se retira | Baja | Alto | Código en repositorio compartido, documentación al día y tareas críticas conocidas por dos personas (pair programming en módulos clave) |

---

## 11. Cómo sabremos que funcionó (Demo final vehicular - Semana 16)

En la semana 16, el cliente y el jurado verán en un teléfono real:

1. El inspector inicia sesión en la aplicación ClaimAR.
2. Recibe por **notificación push** un caso de **siniestro vehicular** asignado (placa, lugar, hora).
3. Llega a la ubicación (taller / lugar accidente) y la app registra las **coordenadas GPS** automáticas.
4. Captura las **7 fotografías guiadas** (frontal, trasera, lateral izq, lateral der, 2 detalles daño, VIN/placa) y describe los daños; el registro completo toma **menos de cinco minutos**.
5. Se **desactiva la conexión** (modo avión): la app sigue funcionando, guía los ángulos faltantes y guarda el caso en SQLite local.
6. El **modelo de IA** clasifica el daño vehicular (Leve / Moderado / Grave / Pérdida Total) y muestra su **nivel de confianza** (ej. "Grave - 87% confianza").
7. El inspector visualiza en **AR** la zona afectada: apunta la cámara al vehículo y ve **máscaras de color** superpuestas sobre paragolpes, capó, puertas según severidad detectada.
8. Al volver la conexión, el caso se **sincroniza automáticamente** y el **supervisor/ajustador revisa el informe PDF** desde el panel web (fotos, GPS, severidad IA, observaciones, estado).

**El proyecto se considerará logrado si los cuatro objetivos específicos se cumplen en vivo y el cliente confirma que el informe generado le sirve para revisar el caso vehicular y tomar decisión de indemnización.**

---

## 12. Fuentes y anexos

* Armijos, R. (2026). *GTA S3: Perfil del proyecto integrador* [Guía de trabajo autónomo]. Universidad Internacional del Ecuador.
* Asamblea Nacional del Ecuador. (2014). *Código Orgánico Monetario y Financiero, Libro III: Ley General de Seguros*. Registro Oficial Suplemento 332.
* Asamblea Nacional del Ecuador. (2021). *Ley Orgánica de Protección de Datos Personales*. Registro Oficial Suplemento 459. https://www.gob.ec/regulaciones/ley-organica-proteccion-datos-personales-0
* Firebase. (s. f.). *Firebase Cloud Messaging*. Google. https://firebase.google.com/docs/cloud-messaging
* Flutter. (s. f.). *Flutter documentation*. Google. https://docs.flutter.dev
* Google. (s. f.-a). *Google Maps Platform documentation*. https://developers.google.com/maps/documentation
* Google. (s. f.-b). *ML Kit / TensorFlow Lite*. https://developers.google.com/ml-kit
* KCH Comunicación. (2025). *Ecuador al volante: siniestros, prevención y el rol del seguro*. https://kchcomunicacion.com/?p=232704
* Presidencia de la República del Ecuador. (2023). *Reglamento General de la Ley Orgánica de Protección de Datos Personales (Decreto Ejecutivo 904)*. Registro Oficial Tercer Suplemento 435.
* Primicias. (2026). *¿Qué coberturas ofrece el sector asegurador de Ecuador ante los riesgos del fenómeno de El Niño?* https://www.primicias.ec/economia/coberturas-seguros-ecuador-riesgos-fenomeno-nino-sector-agropecuario-cultivos-riesgos-primas-133416/
* The PostgreSQL Global Development Group. (s. f.). *PostgreSQL documentation*. https://www.postgresql.org/docs/
* **Datasets daño vehicular**: Kaggle "Car Damage Dataset", "Vehicle Damage Assessment", COCO + fine-tuning partes auto (paragolpes, capó, puertas, faros, guardabarros).