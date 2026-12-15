import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:claimar/app/app.dart';

void main() {
  testWidgets('Muestra la pantalla de login', (tester) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('es')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(const ClaimArApp());
    expect(find.text('Inspección pericial aumentada'), findsOneWidget);
    expect(find.text('Ingresar'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });
}
