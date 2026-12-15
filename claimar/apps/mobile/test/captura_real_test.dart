import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:claimar/core/constants/enums.dart';
import 'package:claimar/features/camera/calidad_foto.dart';
import 'package:claimar/features/camera/guided_camera_screen.dart';
import 'package:claimar/shared/models/mock_repository.dart';
import 'package:claimar/shared/models/models.dart';

/// Imagen RGBA sintética de [w]x[h] a partir de una función de gris.
Uint8List imagen(int w, int h, int Function(int x, int y) gris) {
  final b = Uint8List(w * h * 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      final g = gris(x, y).clamp(0, 255);
      b[i] = g;
      b[i + 1] = g;
      b[i + 2] = g;
      b[i + 3] = 255;
    }
  }
  return b;
}

void main() {
  group('Control de calidad', () {
    test('Una foto nítida y con buena luz se acepta', () {
      // Tablero de ajedrez: muchos bordes, brillo medio.
      final c = evaluarRgba(
        imagen(64, 64, (x, y) => ((x ~/ 4 + y ~/ 4).isEven) ? 70 : 190),
        64,
        64,
      );
      expect(c.aceptable, isTrue, reason: 'nitidez ${c.nitidez}');
    });

    test('Una foto casi negra se marca como oscura', () {
      final c = evaluarRgba(imagen(64, 64, (x, y) => 10 + (x % 3)), 64, 64);
      expect(c.problemas, contains(ProblemaFoto.oscura));
      expect(c.problemas, isNot(contains(ProblemaFoto.borrosa)));
    });

    test('Una foto quemada se marca como clara', () {
      final c = evaluarRgba(imagen(64, 64, (x, y) => 250), 64, 64);
      expect(c.problemas, contains(ProblemaFoto.clara));
    });

    test('Una foto sin bordes (desenfocada) se marca como borrosa', () {
      // Degradado suave: buena luz pero sin detalle.
      final c = evaluarRgba(imagen(64, 64, (x, y) => 100 + x), 64, 64);
      expect(c.problemas, [ProblemaFoto.borrosa]);
    });
  });

  test('Cada paso tiene instrucción', () {
    for (final a in PhotoAngle.values) {
      expect(instruccionPara(a), isNotEmpty);
    }
  });

  testWidgets('La silueta se dibuja para todos los pasos', (tester) async {
    for (final a in PhotoAngle.values) {
      await tester.pumpWidget(
        Center(
          child: SizedBox(
            width: 300,
            height: 400,
            child: CustomPaint(painter: GuiaPainter(a)),
          ),
        ),
      );
    }
    expect(tester.takeException(), isNull);
  });

  group('Cola sin conexión', () {
    final repo = MockRepository.instance;

    CasePhoto foto(PhotoAngle a) => CasePhoto(
      angle: a,
      timestamp: DateTime.now(),
      latitude: -3.99,
      longitude: -79.2,
      gpsDelTelefono: true,
      image: Uint8List.fromList([1, 2, 3]),
    );

    test('Sin señal las fotos quedan en cola y suben al volver', () async {
      repo.currentUser = repo.users.firstWhere(
        (u) => u.role == UserRole.asegurado,
      );
      repo.setOfflineMode(true);
      final c = repo.addCase(
        vehicle: repo.myPolicies.first.vehicle,
        accidentType: AccidentType.choque,
        latitude: -3.99,
        longitude: -79.2,
        address: 'Loja',
        accidentDateTime: DateTime.now(),
        description: 'Choque leve en el parqueadero',
        photos: [foto(PhotoAngle.frontal), foto(PhotoAngle.trasera)],
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(c.photos.every((p) => !p.synced), isTrue);
      expect(repo.colaFotos.where((e) => e.$1 == c).length, 2);

      repo.setOfflineMode(false); // vuelve la señal: sube sola
      while (repo.sincronizando || !c.synced) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      expect(c.photos.every((p) => p.synced), isTrue);
      expect(repo.colaFotos.where((e) => e.$1 == c), isEmpty);
    });
  });
}
