from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from xml.sax.saxutils import escape
import json

ROOT = Path(__file__).parent
OUT = ROOT.parent / 'Ficha_API_REST_LSEC_Yostin_Ruiz.docx'
parts = []
def p(text='', style='Normal'):
    runs = '<w:br/>'.join(f'<w:t xml:space="preserve">{escape(line)}</w:t>' for line in text.split('\n'))
    parts.append(f'<w:p><w:pPr><w:pStyle w:val="{style}"/></w:pPr><w:r>{runs}</w:r></w:p>')
def h(text): p(text,'Heading1')
def sub(text): p(text,'Heading2')
def code(text):
    for line in text.strip('\n').split('\n'): p(line,'Code')
def page(): parts.append('<w:p><w:r><w:br w:type="page"/></w:r></w:p>')
def table(headers, rows, widths):
    parts.append('<w:tbl><w:tblPr><w:tblW w:w="9360" w:type="dxa"/><w:tblLayout w:type="fixed"/><w:tblBorders>' + ''.join(f'<w:{side} w:val="single" w:sz="4" w:color="D9D9D9"/>' for side in ['top','left','bottom','right','insideH','insideV']) + '</w:tblBorders><w:tblCellMar><w:top w:w="80" w:type="dxa"/><w:left w:w="100" w:type="dxa"/><w:bottom w:w="80" w:type="dxa"/><w:right w:w="100" w:type="dxa"/></w:tblCellMar></w:tblPr><w:tblGrid>' + ''.join(f'<w:gridCol w:w="{width}"/>' for width in widths) + '</w:tblGrid>')
    for i,row in enumerate([headers]+rows):
        parts.append('<w:tr><w:trPr><w:cantSplit/>' + ('<w:tblHeader/>' if i==0 else '') + '</w:trPr>')
        for text,width in zip(row,widths):
            fill = '1F3D55' if i==0 else ('F2F5F7' if i%2==0 else 'FFFFFF')
            color = 'FFFFFF' if i==0 else '000000'
            parts.append(f'<w:tc><w:tcPr><w:tcW w:w="{width}" w:type="dxa"/><w:shd w:fill="{fill}"/><w:vAlign w:val="center"/></w:tcPr><w:p><w:pPr><w:pStyle w:val="TableText"/></w:pPr><w:r><w:rPr><w:color w:val="{color}"/>{"<w:b/>" if i==0 else ""}</w:rPr><w:t xml:space="preserve">{escape(str(text))}</w:t></w:r></w:p></w:tc>')
        parts.append('</w:tr>')
    parts.append('</w:tbl>')
    p('','Small')

p('Ficha técnica de API REST para la app de lengua de señas','Title')
p('Proyecto 5 · Programación Móvil · Fase I','Subtitle')
p('Estudiante  Yostin Daniel Ruiz Sinche\nFecha  11 de noviembre de 2026\nAjuste en clase  Jueves 12 de noviembre de 2026','Meta')
h('1 Elección y alcance de la API')
p('Elijo una API simulada en My JSON Server para consultar las señas disponibles desde la pantalla del traductor. La app mostrará palabra, categoría, descripción y disponibilidad de un video. Este catálogo permitirá seleccionar señas para practicar y preparar la salida visual del modo voz a señas. La interpretación de cámara y audio se incorporará después mediante modelos específicos.')
p('Supuesto de trabajo. Como la pantalla GPE S2 no se adjuntó, documento el catálogo accesible desde la pantalla Traductor. Si el diseño del grupo usa otros campos, se ajustará el contrato manteniendo las reglas de seguridad y errores.')
table(['Opción','Qué ofrece','Evaluación para esta pantalla'],[
 ['Zenodo REST API','Metadatos y archivos de corpus de investigación, incluido el corpus ecuatoriano.','Útil para investigación y entrenamiento. Los archivos del corpus requieren procesamiento para convertirse en fichas de señas.'],
 ['My JSON Server elegida','Recursos REST generados a partir de un db.json propio.','Permite definir un catálogo pequeño con datos ficticios y practicar solicitudes, modelos y estados en Flutter.']
],[1900,3300,4160])
p('La elección responde a la etapa académica del proyecto. Zenodo seguirá siendo una fuente para estudiar datasets y permisos de uso. El catálogo simulado contendrá únicamente metadatos inventados y videos nulos hasta disponer de material validado y autorizado. [1–3]')
sub('Identificación')
p('Nombre  Catálogo LSEC de Proyecto 5. Proveedor de alojamiento previsto  My JSON Server de Typicode. Esquema del grupo  0.1.0. El servicio se presenta en beta y no publica una versión estable en la URL. [1]')
code('Base prevista\nhttps://my-json-server.typicode.com/USUARIO/REPOSITORIO')
p('USUARIO y REPOSITORIO son marcadores que el grupo deberá sustituir. Esta dirección todavía no identifica una API del grupo publicada. La documentación oficial está en https://my-json-server.typicode.com/.')

page()
h('2 Condiciones y endpoints de consulta')
p('El servicio publica los recursos de un db.json alojado en un repositorio público. Las escrituras se simulan y no persisten. El proveedor anuncia caché de un minuto. En el plan gratuito figuran hasta 10 KB por db.json, cinco recursos REST y treinta elementos por recurso. No se encontró una cuota numérica de peticiones por minuto ni una garantía de disponibilidad. [1, 2]')
p('Los textos del ejemplo son creación propia y se propone publicarlos con CC0 en el repositorio del grupo. Esa licencia debe incorporarse explícitamente al publicar. Los videos y corpus externos conservarán sus propias licencias y atribuciones. La licencia MIT del repositorio de demostración no sustituye los términos de un material de terceros. [4, 11]')
p('La consulta pública prevista no necesita clave ni encabezado Authorization. Se enviará Accept: application/json. Las respuestas deben analizarse como JSON antes de actualizar la interfaz.')
table(['Uso','Método y ruta','Parámetros'],[
 ['Listar señas','GET /senas','Sin parámetros obligatorios. categoria es un filtro opcional de texto.'],
 ['Consultar una ficha','GET /senas/{id}','id obligatorio en la ruta. Entero positivo. Sin cuerpo.'],
 ['Filtrar por categoría','GET /senas?categoria=saludos','categoria opcional. Coincidencia exacta prevista. Debe verificarse contra el servicio al publicarlo.']
],[1900,3150,4310])
sub('URLs completas de ejemplo para la publicación')
code('https://my-json-server.typicode.com/USUARIO/REPOSITORIO/senas\nhttps://my-json-server.typicode.com/USUARIO/REPOSITORIO/senas/1\nhttps://my-json-server.typicode.com/USUARIO/REPOSITORIO/senas?categoria=saludos')
p('En Flutter se construirán con Uri y queryParameters para codificar los valores. Las tres URLs son plantillas y requieren el repositorio real. El listado devuelve una lista y el detalle devuelve un objeto.')
sub('Códigos de estado previstos')
table(['Código','Situación','Base de la afirmación'],[
 ['200','Lista, detalle o lista vacía.','Contrato esperado del prototipo.'],
 ['404','Ruta o ficha inexistente.','Error esperado que debe probarse al publicar.'],
 ['400','Petición inválida.','Respuesta prevista de un futuro backend propio. My JSON Server podría devolver 404 para /senas/abc.'],
 ['429 y 5xx','Límite de solicitudes o fallo del servicio.','Escenarios defensivos del cliente. No fueron provocados ni observados en esta revisión.']
],[1000,3200,5160])
p('La aplicación aceptará el significado del código y no dependerá del texto exacto del cuerpo de error. La semántica de estos estados se apoya en la referencia HTTP. [5]')

page()
h('3 Evidencia de prueba y validación pendiente')
p('El 11 de noviembre de 2026 se intentó consultar con curl el endpoint público de demostración del proveedor. La conexión falló antes de recibir una respuesta HTTP. También se intentó consultar un servidor local del contrato, pero la conexión a localhost fue bloqueada por permisos del entorno. Por ello, no se presentan códigos 200 o 404 como respuestas verificadas.')
sub('Registro real de la consulta pública')
code('Fecha y hora  2026-11-11T16:28:39-05:00\nZona horaria  America/Guayaquil\nGET https://my-json-server.typicode.com/typicode/demo/posts/1\ncurl: (6) Could not resolve host: my-json-server.typicode.com\nHTTP_CODE=000')
p('Resultado. Error de resolución DNS, código de salida de curl 6. El valor 000 es la ausencia de código HTTP informada por curl. No representa una respuesta enviada por la API. El servidor local tampoco produjo una respuesta HTTP verificable.')
sub('Comandos para completar la evidencia del grupo')
code('curl.exe -i --max-time 15 "https://my-json-server.typicode.com/USUARIO/REPOSITORIO/senas"\ncurl.exe -i --max-time 15 "https://my-json-server.typicode.com/USUARIO/REPOSITORIO/senas/1"\ncurl.exe -i --max-time 15 "https://my-json-server.typicode.com/USUARIO/REPOSITORIO/senas?categoria=saludos"\ncurl.exe -i --max-time 15 "https://my-json-server.typicode.com/USUARIO/REPOSITORIO/senas/999"')
p('Cada comando deberá ejecutarse después de sustituir los marcadores. Se conservará la línea HTTP, Content-Type, el cuerpo recortado y la fecha y hora real de ejecución. Los siguientes ejemplos describen el contrato de datos y no reemplazan esas capturas.')
table(['Prueba','Resultado que debe comprobarse','Estado actual'],[
 ['Lista /senas','200 y una lista con tres fichas.','Pendiente de publicación y prueba.'],
 ['Detalle /senas/1','200 y el objeto con id 1.','Pendiente de publicación y prueba.'],
 ['Filtro categoria=saludos','200 y las fichas con id 1 y 3.','Pendiente de prueba del filtro.'],
 ['Detalle /senas/999','404 para una ficha inexistente.','Pendiente de prueba.'],
 ['Categoría inexistente','200 con [] si el filtro se admite.','Pendiente de prueba.']
],[2300,4000,3060])
p('Criterio para cerrar esta sección. Adjuntar evidencia real de los endpoints de consulta tras publicar db.json. Hasta entonces, la ficha documenta el diseño y la incidencia de conexión, y mantiene esta parte de la actividad pendiente.')

page()
h('4 Modelo de datos y reglas de validación')
table(['Campo JSON','Tipo Dart','Necesidad y manejo'],[
 ['id','int','Obligatorio. Identifica una ficha. Aceptar int o num sin parte decimal. Rechazar valores menores que 1.'],
 ['palabra','String','Obligatorio. Título visible y base de la búsqueda local. Rechazar texto vacío.'],
 ['categoria','String','Obligatorio. Agrupa y filtra las fichas. Rechazar texto vacío.'],
 ['idioma','String','Obligatorio. Debe ser LSEC en este catálogo. Evita mezclar lenguas sin indicarlo.'],
 ['descripcion','String?','Opcional. Si es null o vacía, mostrar Descripción no disponible.'],
 ['videoUrl','Uri?','Opcional. Si es null, deshabilitar Reproducir y mostrar Video pendiente. Si existe, exigir HTTPS y dominio de medios permitido.'],
 ['duracionSegundos','double?','Opcional. Convertir int o decimal con toDouble. Rechazar valores negativos, infinitos y tipos de texto.'],
 ['actualizadoEn','DateTime?','Opcional. ISO 8601 con zona horaria. Aceptar null. Rechazar texto inválido o sin zona. Se usa para información de actualización.']
],[2250,1500,5610])
p('El listado debe ser List y cada elemento debe ser un Map con claves de texto. Un objeto en lugar de lista, un campo obligatorio nulo o un tipo inesperado produce FormatException. El estado de la pantalla será Error de formato, conservando una copia válida previa cuando exista. [6]')
sub('Ejemplo de respuesta de detalle esperada')
code('GET /senas/1\nEstado esperado  200 OK\n{\n  "id": 1,\n  "palabra": "Hola",\n  "categoria": "saludos",\n  "idioma": "LSEC",\n  "descripcion": "Ficha ficticia para probar la interfaz.",\n  "videoUrl": null,\n  "duracionSegundos": null,\n  "actualizadoEn": "2026-11-11T12:00:00Z"\n}')
p('Ejemplo de diseño. No es una captura de la API publicada. Las entradas prueban la interfaz y no describen cómo ejecutar una seña ni acreditan una traducción validada.')

page()
h('5 Primera versión de la clase Dart')
p('La clase valida el contrato al deserializar y conserva los campos opcionales como valores anulables. Las funciones auxiliares de esta versión están completas en la página siguiente.')
code('''class Sena {
  final int id;
  final String palabra, categoria, idioma;
  final String? descripcion;
  final Uri? videoUrl;
  final double? duracionSegundos;
  final DateTime? actualizadoEn;

  const Sena({
    required this.id, required this.palabra,
    required this.categoria, required this.idioma,
    this.descripcion, this.videoUrl,
    this.duracionSegundos, this.actualizadoEn,
  });

  factory Sena.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! num || !id.isFinite || id < 1 ||
        id != id.truncateToDouble()) {
      throw const FormatException('id inválido');
    }
    final palabra = texto(json, 'palabra');
    final categoria = texto(json, 'categoria');
    final idioma = texto(json, 'idioma');
    if (idioma != 'LSEC') {
      throw const FormatException('idioma no admitido');
    }
    final rawVideo = textoOpcional(json['videoUrl']);
    final video = rawVideo == null ? null : Uri.tryParse(rawVideo);
    if (rawVideo != null && (video == null ||
        video.scheme != 'https' || video.host.isEmpty ||
        video.userInfo.isNotEmpty)) {
      throw const FormatException('videoUrl inválida');
    }
    final duracion = json['duracionSegundos'];
    if (duracion != null && (duracion is! num ||
        !duracion.isFinite || duracion < 0)) {
      throw const FormatException('duración inválida');
    }
    final rawFecha = textoOpcional(json['actualizadoEn']);
    final fecha = rawFecha == null ? null : DateTime.tryParse(rawFecha);
    if (rawFecha != null && (fecha == null ||
        !RegExp(r'(Z|[+-]\\d{2}:\\d{2})$').hasMatch(rawFecha))) {
      throw const FormatException('fecha inválida');
    }
    return Sena(
      id: id.toInt(), palabra: palabra, categoria: categoria,
      idioma: idioma, descripcion: textoOpcional(json['descripcion']),
      videoUrl: video, duracionSegundos: (duracion as num?)?.toDouble(),
      actualizadoEn: fecha?.toUtc(),
    );
  }
}''')

page()
h('6 Conversión del listado y datos simulados')
code('''String texto(Map<String, dynamic> json, String campo) {
  final valor = textoOpcional(json[campo]);
  if (valor == null) throw FormatException('$campo obligatorio');
  return valor;
}

String? textoOpcional(Object? valor) {
  if (valor == null) return null;
  if (valor is! String) throw const FormatException('Se esperaba texto');
  return valor.trim().isEmpty ? null : valor.trim();
}

List<Sena> leerSenas(Object? datos) {
  if (datos is! List) throw const FormatException('Se esperaba lista');
  return datos.map((elemento) {
    if (elemento is! Map<String, dynamic>) {
      throw const FormatException('Ficha inválida');
    }
    return Sena.fromJson(elemento);
  }).toList(growable: false);
}''')
p('El código es una primera versión para revisar en clase. La descarga de medios añadirá una lista de dominios HTTPS permitidos cuando el grupo seleccione el alojamiento. Los campos JSON desconocidos se ignoran. Los cambios en campos obligatorios requerirán adaptar el modelo. DateTime.tryParse puede normalizar algunos componentes de fecha, por lo que una validación calendárica estricta sería una mejora posterior.')
sub('Contenido propuesto de db.json')
code('''{
  "senas": [
    {"id": 1, "palabra": "Hola", "categoria": "saludos",
     "idioma": "LSEC", "descripcion": "Ficha ficticia para probar la interfaz.",
     "videoUrl": null, "duracionSegundos": null,
     "actualizadoEn": "2026-11-11T12:00:00Z"},
    {"id": 2, "palabra": "Gracias", "categoria": "cortesia",
     "idioma": "LSEC", "descripcion": null, "videoUrl": null,
     "duracionSegundos": null, "actualizadoEn": "2026-11-11T12:00:00Z"},
    {"id": 3, "palabra": "Adios", "categoria": "saludos",
     "idioma": "LSEC", "descripcion": null, "videoUrl": null,
     "duracionSegundos": null, "actualizadoEn": "2026-11-11T12:00:00Z"}
  ]
}''')
p('Este archivo usa un solo recurso y tres fichas ficticias. Su contenido ocupa menos de 2 KB en UTF-8. Debe guardarse en la raíz del repositorio público del grupo. Cada video permanece en null para evitar enlaces inventados o incorporar imágenes de personas sin autorización.')

page()
h('7 Plan de errores y estados de la pantalla')
table(['Fallo o estado','Mensaje y acción visible','Reintento'],[
 ['Carga inicial','Indicador de progreso y selector temporalmente deshabilitado.','Una solicitud al entrar.'],
 ['Sin red o fallo DNS','Sin conexión. Revisa tu red. Mostrar caché con fecha, si existe.','Botón Reintentar. Evitar ciclos automáticos.'],
 ['Timeout','La consulta tardó demasiado. Intenta otra vez. Conservar caché válida.','Un solo reintento automático de GET, tras 2 segundos y una pequeña variación aleatoria.'],
 ['4xx distintos de 429','404 muestra Seña no disponible. 400 indica solicitud inválida. 401 o 403 indica acceso no disponible.','Sin reintento automático. Corregir petición, acceso o configuración.'],
 ['429','Demasiadas consultas. Intenta más tarde. Mostrar caché y bloquear recarga hasta el plazo indicado.','Respetar Retry-After, como segundos o fecha HTTP. Sin cabecera, esperar 60 s. Sin bucles.'],
 ['5xx','Servicio temporalmente no disponible. Mostrar caché.','Un reintento de GET. Respetar Retry-After si viene en 503.'],
 ['Formato inesperado','No se pudieron interpretar los datos. Mantener última copia válida.','Sin reintento automático. Registrar solo código y ruta.'],
 ['Lista vacía','No hay señas disponibles para esta categoría. Ofrecer Quitar filtro.','Sin reintento automático.'],
 ['Video nulo','Video pendiente. Mantener palabra y categoría visibles.','Deshabilitar Reproducir.']
],[1900,4350,3110])
p('Se aplicará un máximo global de un reintento automático por acción del usuario. Un 429 que ya consumió ese intento dejará la recuperación al botón manual, habilitado tras el plazo. Al salir de la pantalla se cancelan solicitudes y reintentos pendientes. La indicación de conectividad es orientativa y la respuesta de la solicitud determina el resultado. [5, 7]')
sub('Tiempo de espera propuesto con Dio')
code('final dio = Dio(BaseOptions(\n  baseUrl: baseUrlConfigurada,\n  connectTimeout: const Duration(seconds: 5),\n  receiveTimeout: const Duration(seconds: 10),\n  headers: {\'Accept\': \'application/json\'},\n));')
p('Cinco segundos para conectar y diez para recibir son valores iniciales para un JSON de menos de 10 KB en red móvil. No son una garantía del tiempo total de una operación. El temporizador total de cada intento será de 15 segundos y cancelará su CancelToken al vencer. Se revisarán los valores con mediciones en un teléfono real. [8]')

page()
h('8 Seguridad y datos personales')
sub('Transporte y credenciales')
p('La URL pública prevista usa HTTPS. Flutter debe rechazar enlaces HTTP y errores de certificado. La versión de distribución no incorporará excepciones globales a TLS. Los videos solo se reproducirán desde dominios HTTPS permitidos. La API del catálogo es pública y su consulta no requiere credenciales.')
p('Si más adelante se usa una API de IA con clave secreta, esa clave residirá en un backend del proyecto. Un archivo .env o --dart-define dentro de la app no protege un secreto distribuido en el APK. Su extracción permitiría consumir la cuota y generar cargos según los permisos del proveedor. Se restringirá a las operaciones necesarias, con límites de gasto, rotación y acceso desde el servidor. La app utilizará credenciales de sesión limitadas para comunicarse con ese backend.')
sub('Minimización y destino de la información')
table(['Dato','¿Viaja en esta fase?','Tratamiento previsto'],[
 ['Palabra, categoría y ficha','Sí, como metadatos ficticios del catálogo.','Son necesarios para representar la pantalla.'],
 ['IP y metadatos de conexión','Sí, al proveedor del servicio.','Son inherentes a la conexión. El proyecto no añadirá identificadores del usuario.'],
 ['Nombre, cédula, correo, ubicación','No se requieren para consultar el catálogo.','No incluirlos en db.json ni en la URL.'],
 ['Audio, imagen y puntos corporales','No se envían al catálogo.','Se revisarán por separado cuando exista el backend de traducción.'],
 ['Historial de traducción','No se publica en el servidor simulado.','Si se añade, preferir almacenamiento local y borrado por el usuario.']
],[2500,3000,3860])
p('País de destino. El alojamiento de My JSON Server no ofrece en las páginas revisadas una región garantizada para este proyecto. Su ubicación queda sin confirmar. GitHub, donde se publicará db.json, informa que procesa datos en Estados Unidos y otras ubicaciones. No se atribuye automáticamente esa misma región al servidor de Typicode. [9]')
p('Para un servicio futuro con audio o video, se confirmarán proveedor, región, retención, eliminación y consentimiento antes de activar las cargas. Las imágenes identificables y la voz pueden ser datos personales. Los puntos corporales también pueden asociarse a una persona. Se evitará registrarlos en logs o URLs y se limitará su conservación a la finalidad acordada.')
sub('Escrituras necesarias en una fase posterior')
table(['Backend propio propuesto','Objetivo','Protección prevista'],[
 ['POST /v1/traducciones','Procesar video o audio, mediante multipart/form-data.','Sesión del usuario, límites de tamaño y tipo. Idempotency-Key para evitar duplicados al reintentar.'],
 ['GET /v1/traducciones/{id}','Consultar el resultado de un trabajo aceptado con 202.','Verificar propietario del trabajo.'],
 ['PATCH /v1/senas/{id}','Actualizar un catálogo validado.','Rol de administrador y validación de campos.'],
 ['DELETE /v1/traducciones/{id}','Borrar un resultado guardado.','Verificar propietario y política de borrado.']
],[3150,3400,2810])
p('Estos endpoints son propuestas para otro servidor. My JSON Server no ejecutará reconocimiento de IA ni almacenará de forma persistente estas operaciones. [1]')

page()
h('9 Eficiencia y continuidad')
p('El catálogo pequeño se cargará una vez al entrar, con caché válida durante 24 horas y una copia local de respaldo. Con caché vigente se harán cero solicitudes al abrir de nuevo. La recarga manual hará una solicitud y el detalle reutilizará el objeto ya descargado. GET /senas/{id} se reservará para abrir una ficha cuyo contenido no esté en memoria. La búsqueda y el filtro del catálogo descargado se harán localmente.')
p('La solicitud se iniciará en initState o en la capa de estado del repositorio. El Future se conservará y no se creará una nueva petición desde build. Antes de actualizar widgets se comprobará que la pantalla siga montada. Una única operación en curso evitará recargas duplicadas. [6]')
table(['Aspecto','Decisión del prototipo'],[
 ['Caché','Guardar solo JSON válido y la fecha de descarga. Al fallar la red, mostrar la copia con la etiqueta Sin actualizar.'],
 ['Paginación','Tres entradas no la necesitan. Al crecer más allá de los límites del servicio se migrará a un backend paginado.'],
 ['Campos y multimedia','Solicitar metadatos ligeros. Cargar el video solo cuando se pulse Reproducir. No descargar el corpus de investigación en el teléfono.'],
 ['Condicionales HTTP','Usar ETag y 304 únicamente si el proveedor los devuelve y su comportamiento se verifica. No asumir ese soporte.'],
 ['Presupuesto de peticiones','Una por carga sin caché o recarga manual. Como máximo otra por el reintento permitido. Cero por reconstrucción de widgets.'],
 ['Dependencia del proveedor','Configurar baseUrl fuera de los widgets y acceder mediante un repositorio de datos. El esquema del cliente se mantendrá bajo control del grupo.']
],[2500,6860])
sub('Plan B si el servicio cambia o deja de funcionar')
p('La pantalla ofrecerá el catálogo incluido como asset y la última caché válida, indicando el origen local. Una sustitución del proveedor se resolverá en la capa de datos. Se conservarán un db.json propio y pruebas del contrato. Si el esquema remoto es incompatible, el cliente rechazará esa respuesta y mantendrá la copia anterior. Para disponer de escrituras persistentes se migrará a JSON Server controlado por el grupo o a una API propia. [1]')
sub('Publicación que completa la actividad')
p('1. Incorporar el db.json de la sección 6 a la raíz del repositorio público del grupo y declarar la licencia de los datos ficticios.')
p('2. Sustituir USUARIO y REPOSITORIO en la base URL y en los comandos. Verificar lista, detalle, filtro, vacío y recurso inexistente.')
p('3. Pegar en la sección 3 las respuestas reales con fecha, hora y estado. Revisar los límites vigentes antes de entregar.')
p('4. Ejecutar la clase Dart y el flujo de carga en Flutter. Verificar nulos, error de formato, cancelación y caché en un dispositivo real.')

page()
h('10 Preparación para el ajuste del 12 de noviembre')
table(['Tarjeta posible','Qué ocurre y qué cambiaría en la ficha'],[
 ['La API responde 429','Mantengo el catálogo en caché, muestro el aviso y respeto Retry-After. Reviso solicitudes duplicadas y anoto el límite realmente observado.'],
 ['videoUrl llega null','La ficha sigue visible y Reproducir permanece deshabilitado. Confirmo que el campo siga siendo opcional.'],
 ['palabra llega null','El modelo rechaza la ficha por contrato inválido. Muestro error de formato y conservo caché. Revisaría el contrato con el proveedor.'],
 ['El usuario está sin señal','Presento el catálogo local con su fecha. El botón Reintentar permite recuperar el remoto al volver la conexión.'],
 ['id llega como 1.0','Se admite como entero exacto. Un valor 1.5 provoca error de formato.'],
 ['La API cambia a acceso con clave','Paso las llamadas por el backend y reviso costos, permisos y región. Actualizo autenticación y privacidad de la ficha.']
],[2700,6660])
sub('Fuentes consultadas el 11 de noviembre de 2026')
sources = [
 ('1','Typicode. My JSON Server. Funcionamiento, beta, caché y persistencia.','https://my-json-server.typicode.com/'),
 ('2','Typicode. Planes y límites de My JSON Server.','https://my-json-server.typicode.com/pricing'),
 ('3','Zenodo. Documentación oficial de REST API y corpus LSEC.','https://developers.zenodo.org/'),
 ('4','Zenodo. Permisos de uso de registros y metadatos.','https://support.zenodo.org/help/en-gb/2-content/21-can-i-get-permission-to-use-a-specific-record'),
 ('5','MDN. Códigos de estado de respuesta HTTP.','https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status'),
 ('6','Flutter. Fetch data from the internet. Modelos, Future y carga.','https://docs.flutter.dev/cookbook/networking/fetch-data'),
 ('7','MDN. Encabezado Retry-After.','https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Retry-After'),
 ('8','Dio. BaseOptions. Tiempos de espera de conexión y recepción.','https://pub.dev/documentation/dio/latest/dio/BaseOptions-class.html'),
 ('9','GitHub. Declaración general de privacidad y transferencias.','https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement'),
 ('10','Corpus ecuatoriano AI-Ready. Recurso para investigar y entrenar.','https://zenodo.org/records/21627229'),
 ('11','Typicode. Repositorio de demostración y licencia MIT.','https://github.com/typicode/demo')
]
for n,label,url in sources:
    p(f'[{n}] {label}','Reference')
    p(url,'Link')

styles = '''<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
<w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri"/><w:sz w:val="21"/><w:lang w:val="es-EC"/></w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:after="105" w:line="255" w:lineRule="auto"/></w:pPr></w:pPrDefault></w:docDefaults>
<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style>
<w:style w:type="paragraph" w:styleId="Title"><w:name w:val="Title"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:before="50" w:after="190"/><w:keepNext/></w:pPr><w:rPr><w:b/><w:color w:val="000000"/><w:sz w:val="38"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Subtitle"><w:name w:val="Subtitle"/><w:basedOn w:val="Normal"/><w:rPr><w:sz w:val="24"/><w:color w:val="000000"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Meta"><w:name w:val="Meta"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:after="170"/></w:pPr><w:rPr><w:sz w:val="20"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:pPr><w:keepNext/><w:spacing w:before="100" w:after="140"/><w:outlineLvl w:val="0"/></w:pPr><w:rPr><w:b/><w:color w:val="000000"/><w:sz w:val="28"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Heading2"><w:name w:val="heading 2"/><w:basedOn w:val="Normal"/><w:pPr><w:keepNext/><w:spacing w:before="120" w:after="90"/><w:outlineLvl w:val="1"/></w:pPr><w:rPr><w:b/><w:color w:val="000000"/><w:sz w:val="23"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Code"><w:name w:val="Code"/><w:pPr><w:spacing w:after="0" w:line="205" w:lineRule="auto"/><w:widowControl w:val="0"/></w:pPr><w:rPr><w:rFonts w:ascii="Consolas" w:hAnsi="Consolas"/><w:sz w:val="17"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="TableText"><w:name w:val="Table Text"/><w:pPr><w:spacing w:after="0" w:line="228" w:lineRule="auto"/></w:pPr><w:rPr><w:sz w:val="19"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Small"><w:name w:val="Small"/><w:pPr><w:spacing w:after="20" w:line="100" w:lineRule="exact"/></w:pPr><w:rPr><w:sz w:val="8"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Reference"><w:name w:val="Reference"/><w:pPr><w:keepNext/><w:spacing w:after="0" w:line="215" w:lineRule="auto"/></w:pPr><w:rPr><w:sz w:val="18"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Link"><w:name w:val="Link"/><w:pPr><w:spacing w:after="85" w:line="200" w:lineRule="auto"/></w:pPr><w:rPr><w:sz w:val="17"/></w:rPr></w:style>
</w:styles>'''
body=''.join(parts)
section='<w:sectPr><w:footerReference w:type="default" r:id="rId2"/><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1000" w:right="1130" w:bottom="1000" w:left="1130" w:header="350" w:footer="450"/></w:sectPr>'
doc='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><w:body>'+body+section+'</w:body></w:document>'
footer='<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:p><w:pPr><w:jc w:val="right"/></w:pPr><w:r><w:rPr><w:sz w:val="18"/></w:rPr><w:t>Proyecto 5  |  </w:t></w:r><w:fldSimple w:instr="PAGE"><w:r><w:t>1</w:t></w:r></w:fldSimple></w:p></w:ftr>'
types='<?xml version="1.0"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/><Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/><Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/><Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/></Types>'
rootrels='<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/></Relationships>'
rels='<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/></Relationships>'
core='<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:title>Ficha técnica de API REST para la app de lengua de señas</dc:title><dc:creator>Yostin Daniel Ruiz Sinche</dc:creator><dc:description>Catálogo simulado LSEC con endpoints, modelo Dart, seguridad, errores y plan de validación</dc:description></cp:coreProperties>'
with ZipFile(OUT,'w',ZIP_DEFLATED) as z:
    for name,content in {'[Content_Types].xml':types,'_rels/.rels':rootrels,'word/document.xml':doc,'word/styles.xml':styles,'word/footer1.xml':footer,'word/_rels/document.xml.rels':rels,'docProps/core.xml':core}.items(): z.writestr(name,content)
print(OUT)
print('Word file bytes',OUT.stat().st_size)
print('db.json bytes', (ROOT/'db.json').stat().st_size)
