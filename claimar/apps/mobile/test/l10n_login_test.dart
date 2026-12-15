import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:claimar/core/constants/imagenes.dart';
import 'package:claimar/features/auth/login_screen.dart';
import 'package:claimar/l10n/app_localizations.dart';
import 'package:claimar/design_system/theme/tema_app.dart';

Future<void> _pumpLogin(
  WidgetTester tester, {
  Locale locale = const Locale('es'),
  ThemeMode modo = ThemeMode.light,
  double letra = 1,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = letra;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      theme: temaClaro,
      darkTheme: temaOscuro,
      themeMode: modo,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const LoginScreen(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Plural de usuarios demo', () {
    test('es: 0, 1 y muchos', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('es'));
      expect(l10n.demoUsers(0, 'demo123'), 'Sin usuarios de prueba');
      expect(
        l10n.demoUsers(1, 'demo123'),
        '1 usuario de prueba (contraseña: demo123)',
      );
      expect(
        l10n.demoUsers(4, 'demo123'),
        '4 usuarios de prueba (contraseña: demo123)',
      );
    });

    test('en: 0, 1 y muchos', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(l10n.demoUsers(0, 'demo123'), 'No test users');
      expect(l10n.demoUsers(1, 'demo123'), '1 test user (password: demo123)');
      expect(
        l10n.demoUsers(5, 'demo123'),
        '5 test users (password: demo123)',
      );
    });
  });

  testWidgets('es: textos y cantidad según el perfil', (tester) async {
    await _pumpLogin(tester);
    expect(find.text('Inspección pericial aumentada'), findsOneWidget);
    expect(
      find.text('1 usuario de prueba (contraseña: demo123)'),
      findsOneWidget,
    );
    await tester.tap(find.text('Peritos'));
    await tester.pumpAndSettle();
    expect(
      find.text('4 usuarios de prueba (contraseña: demo123)'),
      findsOneWidget,
    );
  });

  testWidgets('en: traducción completa', (tester) async {
    await _pumpLogin(tester, locale: const Locale('en'));
    expect(find.text('Augmented expert inspection'), findsOneWidget);
    expect(find.text('Roadside emergency?'), findsOneWidget);
    final logo = tester.widget<Image>(find.byType(Image));
    expect(logo.semanticLabel, 'ClaimAR logo');
  });

  testWidgets('oscuro: usa el logotipo oscuro', (tester) async {
    await _pumpLogin(tester, modo: ThemeMode.dark);
    final logo = tester.widget<Image>(find.byType(Image));
    expect((logo.image as AssetImage).assetName, Imagenes.logoOscuro);
    expect(logo.semanticLabel, 'Logotipo de ClaimAR');
  });

  testWidgets('200 % de letra en inglés no desborda', (tester) async {
    await _pumpLogin(
      tester,
      locale: const Locale('en'),
      letra: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
