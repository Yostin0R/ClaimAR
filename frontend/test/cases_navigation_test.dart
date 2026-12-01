import 'package:claimar/features/case_detalle/case_detail_screen.dart';
import 'package:claimar/features/case_registro/case_registro_screen.dart';
import 'package:claimar/features/cases_list/cases_list_screen.dart';
import 'package:claimar/shared/data/mock_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Un doble toque abre un detalle y el favorito vuelve por ambos caminos',
    (tester) async {
      final item = MockRepository.instance.cases.first;
      item.favorite = false;
      addTearDown(() => item.favorite = false);
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: CasesListScreen()));
      final card = tester.widget<InkWell>(
        find
            .ancestor(
              of: find.text(item.vehicle.plate).first,
              matching: find.byType(InkWell),
            )
            .first,
      );
      card.onTap!();
      card.onTap!();
      await tester.pumpAndSettle();
      expect(find.byType(CaseDetailScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Añadir a favoritos'));
      await tester.pump();
      tester.view.physicalSize = const Size(1600, 900);
      await tester.pump();
      expect(find.byTooltip('Quitar de favoritos'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(CaseDetailScreen), findsNothing);
      expect(find.text('Caso añadido a favoritos'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsWidgets);

      await tester.tap(find.text(item.vehicle.plate).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Quitar de favoritos'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(CaseDetailScreen), findsNothing);
      expect(item.favorite, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('El formulario confirma antes de descartar cambios', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CaseRegistroScreen(),
                ),
              ),
              child: const Text('Abrir registro'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir registro'));
    await tester.pumpAndSettle();
    expect(find.byType(CaseRegistroScreen), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'ABC-1234');
    await tester.pump();
    expect(
      tester
          .widget<PopScope<dynamic>>(
            find.byWidgetPredicate((widget) => widget is PopScope).last,
          )
          .canPop,
      isFalse,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('¿Descartar el registro?'), findsOneWidget);

    await tester.tap(find.text('Continuar editando'));
    await tester.pumpAndSettle();
    expect(find.byType(CaseRegistroScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(find.byType(CaseRegistroScreen), findsNothing);
  });

  testWidgets('Salir durante la ubicación pendiente no produce errores', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CaseRegistroScreen(),
                ),
              ),
              child: const Text('Abrir registro'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir registro'));
    await tester.pumpAndSettle();
    for (final entry in <int, String>{
      0: 'ABC-1234',
      1: 'Kia',
      2: 'Rio',
      3: '2024',
      4: 'Rojo',
      5: 'POL-1',
    }.entries) {
      await tester.enterText(
        find.byType(TextFormField).at(entry.key),
        entry.value,
      );
    }
    await tester.tap(find.text('Continuar').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Obtener ubicación GPS'));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(find.byType(CaseRegistroScreen), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(CaseRegistroScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
