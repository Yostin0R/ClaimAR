import 'dart:convert';

import 'package:claimar/core/constants/enums.dart';
import 'package:claimar/shared/models/models.dart';
import 'package:claimar/shared/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _pngB64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQ'
    'DwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(
    body: Center(child: SizedBox(width: 90, height: 90, child: child)),
  ),
);

void main() {
  testWidgets('muestra la captura del auto cuando la foto tiene PNG', (
    tester,
  ) async {
    final photo = CasePhoto(
      angle: PhotoAngle.frontal,
      timestamp: DateTime(2026, 11, 30),
      latitude: -3.99,
      longitude: -79.2,
      image: base64Decode(_pngB64),
    );
    await tester.pumpWidget(
      _wrap(PhotoThumb(angle: PhotoAngle.frontal, photo: photo)),
    );
    expect(find.byType(Image), findsOneWidget);
    expect(find.text(PhotoAngle.frontal.label), findsOneWidget);
  });

  testWidgets('sin PNG conserva el marcador de foto pendiente', (tester) async {
    await tester.pumpWidget(_wrap(const PhotoThumb(angle: PhotoAngle.trasera)));
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.add_a_photo_outlined), findsOneWidget);
  });
}
