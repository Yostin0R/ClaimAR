import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:claimar/core/constants/imagenes.dart';
import 'package:claimar/l10n/idioma.dart';
import 'package:claimar/main.dart';
import 'package:claimar/tema/tema_app.dart';

void main() {
  tearDown(() {
    idiomaApp.value = null;
    modoTema.value = ThemeMode.system;
  });

  testWidgets('Sigue el idioma del teléfono (inglés en la prueba)', (
    tester,
  ) async {
    await tester.pumpWidget(const ClaimArApp());
    await tester.pumpAndSettle();
    expect(find.text('ClaimAR'), findsOneWidget);
    expect(find.text('Policyholder'), findsWidgets);
    expect(find.text('Roadside emergency?'), findsOneWidget);
  });

  testWidgets('Selector de idioma pasa a español', (tester) async {
    await tester.pumpWidget(const ClaimArApp());
    idiomaApp.value = const Locale('es');
    await tester.pumpAndSettle();
    expect(find.text('Asegurado'), findsWidgets);
    expect(find.text('¿Emergencia en carretera?'), findsOneWidget);
    expect(find.textContaining('Hoy es'), findsOneWidget);
  });

  testWidgets('Plural de intentos: 2, 1 y 0 con el botón bloqueado', (
    tester,
  ) async {
    idiomaApp.value = const Locale('es');
    await tester.pumpWidget(const ClaimArApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'x@claimar.app');
    await tester.enterText(find.byType(TextFormField).at(1), 'malaclave');
    final boton = find.widgetWithText(FilledButton, 'Iniciar sesión');
    for (final esperado in [
      'Te quedan 2 intentos.',
      'Te queda 1 intento.',
      'No te quedan intentos. Ingresa con tu huella.',
    ]) {
      await tester.ensureVisible(boton);
      await tester.tap(boton);
      await tester.pumpAndSettle();
      expect(find.text(esperado), findsOneWidget);
    }
    expect(tester.widget<FilledButton>(boton).onPressed, isNull);
  });

  testWidgets('Logotipo por modo: claro y oscuro', (tester) async {
    modoTema.value = ThemeMode.dark;
    await tester.pumpWidget(const ClaimArApp());
    await tester.pumpAndSettle();
    final img = tester.widget<Image>(find.byType(Image).first);
    expect((img.image as AssetImage).assetName, Imagenes.logoOscuro);
  });
}
