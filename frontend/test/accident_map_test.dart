import 'package:claimar/shared/widgets/accident_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('el mapa muestra dirección, coordenadas y atribución OSM', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: AccidentMap(
                latitude: -3.99313,
                longitude: -79.20422,
                address: 'Av. Amazonas y Naciones Unidas',
                accuracyMeters: 8,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Av. Amazonas y Naciones Unidas'), findsOneWidget);
    expect(find.text('-3.99313, -79.20422'), findsOneWidget);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    expect(find.text('GPS ±8 m'), findsOneWidget);
  });
}
