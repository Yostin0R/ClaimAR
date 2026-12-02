import 'package:claimar/app.dart';
import 'package:claimar/features/case_registro/case_registro_screen.dart';
import 'package:claimar/features/cases_list/cases_list_screen.dart';
import 'package:claimar/features/home/home_shell.dart';
import 'package:claimar/tema/tema_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color foreground, Color background) {
  final first = foreground.computeLuminance();
  final second = background.computeLuminance();
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
}

void main() {
  test('el esquema de color cumple contraste AA en claro y oscuro', () {
    for (final (name, theme) in [
      ('claro', temaClaro),
      ('oscuro', temaOscuro),
    ]) {
      final scheme = theme.colorScheme;
      final primary = _contrast(scheme.onSurface, scheme.surface);
      final secondary = _contrast(scheme.onSurfaceVariant, scheme.surface);
      // Ratios medidos con la luminancia relativa WCAG 2.1.
      // ignore: avoid_print
      print(
        '$name: texto principal ${primary.toStringAsFixed(2)}:1; '
        'texto secundario ${secondary.toStringAsFixed(2)}:1',
      );
      expect(primary, greaterThanOrEqualTo(4.5));
      expect(secondary, greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets('el tema sigue el modo de color del sistema', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const ClaimArApp());
    await tester.enterText(
      find.byType(TextFormField).first,
      'inspector@claimar.app',
    );
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();

    final title = tester.element(find.text('ClaimAR'));
    expect(Theme.of(title).brightness, Brightness.dark);
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller
          ?.text,
      'inspector@claimar.app',
    );
  });

  testWidgets('la navegación cambia de barra a riel a 600 dp', (tester) async {
    _setViewport(tester, const Size(599, 900));
    await tester.pumpWidget(const MaterialApp(home: HomeShell()));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    await tester.tap(find.text('Avisos'));
    await tester.pumpAndSettle();

    _setViewport(tester, const Size(600, 900));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex,
      1,
    );

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('la lista muestra el detalle desde 840 dp', (tester) async {
    _setViewport(tester, const Size(839, 900));
    await tester.pumpWidget(const MaterialApp(home: CasesListScreen()));
    expect(find.text('Abrir informe completo'), findsNothing);

    _setViewport(tester, const Size(840, 900));
    await tester.pumpAndSettle();
    expect(find.text('Abrir informe completo'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('la lista no desborda en horizontal con letra al máximo', (
    tester,
  ) async {
    _setViewport(tester, const Size(1200, 600));
    await tester.pumpWidget(
      MaterialApp(
        home: const CasesListScreen(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('el formulario desplaza el contenido con teclado en horizontal', (
    tester,
  ) async {
    _setViewport(tester, const Size(900, 420));
    await tester.pumpWidget(
      MaterialApp(
        home: const CaseRegistroScreen(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            viewInsets: const EdgeInsets.only(bottom: 220),
            textScaler: const TextScaler.linear(2),
          ),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextFormField).first);
    await tester.pump();

    expect(tester.takeException(), isNull);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
