import 'dart:typed_data';
import 'dart:ui' as ui;

/// Control de calidad de una foto antes de aceptarla.
///
/// Se revisan dos cosas con cálculos simples sobre una copia reducida de la
/// imagen (no hace falta IA):
/// - **Exposición:** brillo medio y porcentaje de píxeles casi negros o casi
///   blancos. Detecta fotos muy oscuras (de noche, con la mano tapando) o muy
///   claras (contra el sol, flash reflejado).
/// - **Nitidez:** varianza del laplaciano sobre la escala de grises. Una foto
///   movida o desenfocada tiene bordes suaves y la varianza baja.
///
/// Los umbrales son iniciales y se pueden ajustar con fotos reales.
enum ProblemaFoto {
  oscura('Muy oscura', 'Busca más luz o activa el flash.'),
  clara('Muy clara', 'Evita apuntar al sol o a reflejos fuertes.'),
  borrosa('Borrosa', 'Sostén el teléfono firme y espera a que enfoque.');

  const ProblemaFoto(this.titulo, this.consejo);
  final String titulo;
  final String consejo;
}

class CalidadFoto {
  const CalidadFoto({
    required this.brillo,
    required this.nitidez,
    required this.oscuros,
    required this.claros,
    required this.problemas,
  });

  /// Brillo medio, de 0 (negro) a 255 (blanco).
  final double brillo;

  /// Varianza del laplaciano: más alto es más nítido.
  final double nitidez;

  /// Fracción de píxeles casi negros y casi blancos (0 a 1).
  final double oscuros;
  final double claros;

  final List<ProblemaFoto> problemas;

  bool get aceptable => problemas.isEmpty;
}

/// Umbrales del control de calidad.
abstract final class UmbralesCalidad {
  static const brilloMinimo = 55.0;
  static const brilloMaximo = 210.0;
  static const fraccionExtremaMaxima = 0.6;
  static const nitidezMinima = 45.0;

  /// Ancho al que se reduce la foto antes de medir (rápido y estable).
  static const anchoAnalisis = 320;
}

/// Evalúa píxeles RGBA (4 bytes por píxel). Función pura: se prueba sin
/// cámara.
CalidadFoto evaluarRgba(Uint8List rgba, int ancho, int alto) {
  final n = ancho * alto;
  final gris = Float64List(n);
  var suma = 0.0;
  var oscuros = 0;
  var claros = 0;
  for (var i = 0; i < n; i++) {
    final r = rgba[i * 4], g = rgba[i * 4 + 1], b = rgba[i * 4 + 2];
    final y = 0.299 * r + 0.587 * g + 0.114 * b;
    gris[i] = y;
    suma += y;
    if (y < 25) oscuros++;
    if (y > 235) claros++;
  }
  final brillo = n == 0 ? 0.0 : suma / n;

  // Laplaciano de 4 vecinos sobre los píxeles interiores.
  var cuenta = 0;
  var media = 0.0;
  var m2 = 0.0;
  for (var y = 1; y < alto - 1; y++) {
    for (var x = 1; x < ancho - 1; x++) {
      final i = y * ancho + x;
      final l =
          4 * gris[i] -
          gris[i - 1] -
          gris[i + 1] -
          gris[i - ancho] -
          gris[i + ancho];
      // Varianza en una sola pasada (Welford).
      cuenta++;
      final d = l - media;
      media += d / cuenta;
      m2 += d * (l - media);
    }
  }
  final nitidez = cuenta < 2 ? 0.0 : m2 / (cuenta - 1);
  final fOscuros = n == 0 ? 0.0 : oscuros / n;
  final fClaros = n == 0 ? 0.0 : claros / n;

  final problemas = <ProblemaFoto>[
    if (brillo < UmbralesCalidad.brilloMinimo ||
        fOscuros > UmbralesCalidad.fraccionExtremaMaxima)
      ProblemaFoto.oscura,
    if (brillo > UmbralesCalidad.brilloMaximo ||
        fClaros > UmbralesCalidad.fraccionExtremaMaxima)
      ProblemaFoto.clara,
    // Una foto casi toda negra o blanca no tiene bordes: no se acusa además
    // de borrosa para no confundir a la persona.
    if (nitidez < UmbralesCalidad.nitidezMinima &&
        brillo >= UmbralesCalidad.brilloMinimo &&
        brillo <= UmbralesCalidad.brilloMaximo)
      ProblemaFoto.borrosa,
  ];

  return CalidadFoto(
    brillo: brillo,
    nitidez: nitidez,
    oscuros: fOscuros,
    claros: fClaros,
    problemas: problemas,
  );
}

/// Decodifica la foto (JPEG o PNG) reducida y la evalúa.
Future<CalidadFoto> evaluarFoto(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(
    bytes,
    targetWidth: UmbralesCalidad.anchoAnalisis,
  );
  final frame = await codec.getNextFrame();
  final img = frame.image;
  try {
    final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    return evaluarRgba(data!.buffer.asUint8List(), img.width, img.height);
  } finally {
    img.dispose();
    codec.dispose();
  }
}
