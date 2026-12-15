import 'dart:convert';

import 'package:claimar/core/constants/enums.dart';
import 'package:claimar/features/camera/car_scan_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('todos los ángulos tienen guía 3D con zona dentro del visor', () {
    for (final angle in PhotoAngle.values) {
      final t = carScanTargetFor(angle);
      expect(t.zone.isEmpty, isFalse, reason: '${angle.name} sin zona');
      expect(t.zone.left >= 0 && t.zone.top >= 0, isTrue);
      expect(t.zone.right <= 1 && t.zone.bottom <= 1, isTrue);
      expect(t.hint.trim(), isNotEmpty);
      expect(t.cameraOrbit, endsWith('deg auto'));
    }
  });

  test('cada lateral mira la cara opuesta del auto', () {
    final izq = carScanTargetFor(PhotoAngle.lateralIzq);
    final der = carScanTargetFor(PhotoAngle.lateralDer);
    expect((izq.theta - der.theta).abs(), 180);
  });

  test('los detalles usan una zona más cerrada que el contexto', () {
    final detalle = carScanTargetFor(PhotoAngle.detalle1).zone;
    final contexto = carScanTargetFor(PhotoAngle.contexto).zone;
    expect(
      detalle.width * detalle.height,
      lessThan(contexto.width * contexto.height),
    );
  });

  group('decodeModelViewerDataUrl', () {
    const pngB64 =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQ'
        'DwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

    test('acepta la cadena JSON que devuelve el WebView', () {
      final bytes = decodeModelViewerDataUrl(
        jsonEncode('data:image/png;base64,$pngB64'),
      );
      expect(bytes, isNotNull);
      expect(bytes!.length, greaterThan(8));
    });

    test('acepta la cadena sin comillas', () {
      expect(
        decodeModelViewerDataUrl('data:image/png;base64,$pngB64'),
        isNotNull,
      );
    });

    test('rechaza otro formato, texto suelto o base64 roto', () {
      expect(decodeModelViewerDataUrl('data:image/jpeg;base64,AAAA'), isNull);
      expect(decodeModelViewerDataUrl('""'), isNull);
      expect(decodeModelViewerDataUrl('"sin cerrar'), isNull);
      expect(decodeModelViewerDataUrl('data:image/png;base64,%%%'), isNull);
    });
  });
}
