import 'package:claimar/app/router/app_router.dart';
import 'package:claimar/core/constants/enums.dart';
import 'package:claimar/shared/models/mock_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    MockRepository.instance.currentUser = MockRepository.instance.users
        .firstWhere((user) => user.role == UserRole.inspector);
  });

  tearDown(() {
    MockRepository.instance.logout();
  });

  testWidgets(
    'Abrir un caso con id inexistente (99999) muestra Caso no encontrado',
    (tester) async {
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          onGenerateRoute: generarRuta,
          home: const SizedBox(),
        ),
      );
      for (final ruta in [Routes.ar, Routes.severidad, Routes.revisar]) {
        nav.currentState!.pushNamed(ruta, arguments: '99999');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Caso no encontrado'), findsOneWidget);
        nav.currentState!.pop();
        await tester.pumpAndSettle();
      }
    },
  );
}
