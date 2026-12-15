import 'package:claimar/app/router/app_router.dart';
import 'package:claimar/core/constants/enums.dart';
import 'package:claimar/features/review/review_claim_screen.dart';
import 'package:claimar/shared/models/mock_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final repository = MockRepository.instance;

  setUp(() {
    repository.logout();
  });

  tearDown(() {
    repository.logout();
  });

  testWidgets('redirige el acceso a rutas privadas sin sesión', (tester) async {
    await _abrirRuta(tester, Routes.home);

    expect(find.text('Acceso restringido'), findsOneWidget);
    expect(
      find.text('Inicia sesión para acceder a esta pantalla.'),
      findsOneWidget,
    );
  });

  testWidgets('un asegurado no puede entrar a revisión de reclamos', (
    tester,
  ) async {
    repository.currentUser = repository.users.firstWhere(
      (user) => user.role == UserRole.asegurado,
    );

    await _abrirRuta(tester, Routes.revisar, arguments: 'c1250');

    expect(
      find.text('Solo el equipo de inspección puede revisar un reclamo.'),
      findsOneWidget,
    );
    expect(find.byType(ReviewClaimScreen), findsNothing);
  });

  testWidgets('un asegurado no puede abrir el caso de otra persona', (
    tester,
  ) async {
    repository.currentUser = repository.users.firstWhere(
      (user) => user.role == UserRole.asegurado,
    );

    await _abrirRuta(tester, Routes.ar, arguments: 'c1257');

    expect(find.text('Caso no encontrado'), findsOneWidget);
    expect(find.text('El caso que buscas no existe.'), findsOneWidget);
  });

  testWidgets('un inspector autenticado sí puede abrir la revisión', (
    tester,
  ) async {
    repository.currentUser = repository.users.firstWhere(
      (user) => user.role == UserRole.inspector,
    );

    await _abrirRuta(tester, Routes.revisar, arguments: 'c1250');

    expect(find.byType(ReviewClaimScreen), findsOneWidget);
    expect(find.text('Acceso restringido'), findsNothing);
  });
}

Future<void> _abrirRuta(
  WidgetTester tester,
  String ruta, {
  Object? arguments,
}) async {
  final navigatorKey = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: navigatorKey,
      onGenerateRoute: generarRuta,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () =>
              Navigator.of(context).pushNamed(ruta, arguments: arguments),
          child: const Text('Abrir pantalla'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Abrir pantalla'));
  await tester.pumpAndSettle();
}
