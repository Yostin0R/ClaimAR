import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:claimar/app.dart';
import 'package:claimar/core/constants/enums.dart';
import 'package:claimar/features/auth/login_screen.dart';
import 'package:claimar/features/case_registro/case_registro_screen.dart';
import 'package:claimar/shared/data/mock_repository.dart';
import 'package:claimar/tema/tema_app.dart';

/// E2E en emulador Android (app real, datos mock).
/// Cámara/GPS reales no están disponibles en emulador: el paso de fotos se
/// completa por ruta de datos (mock) para validar el flujo de punta a punta.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    final repo = MockRepository.instance;
    repo.logout();
    repo.offlineMode = false;
    for (final c in List.of(repo.cases)) {
      c.status = CaseStatus.pendienteRevision;
      c.severityConfirmed = null;
      c.coverageConfirmed = null;
      c.confirmed = null;
      c.inspectorNotes = null;
      c.synced = true;
    }
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaClaro,
        onGenerateRoute: generarRuta,
        initialRoute: Routes.login,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> login(WidgetTester tester, String email, String pass) async {
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), pass);
    await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
  }

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  group('E2E', () {
    testWidgets('login inválido y guardas de navegación', (tester) async {
      final repo = MockRepository.instance;
      await pumpApp(tester);
      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'x@x.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'badpass');
      await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Correo o contraseña'), findsOneWidget);
      expect(repo.currentUser, isNull);

      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.pushNamed(Routes.home);
      await tester.pumpAndSettle();
      expect(find.text('Acceso restringido'), findsOneWidget);
    });

    testWidgets('asegurado: registra, ve detalle y copia WhatsApp/Telegram',
        (tester) async {
      final repo = MockRepository.instance;
      await repo.login('asegurado@claimar.app', MockRepository.demoPassword);
      final before = repo.visibleCases.length;
      repo.logout();

      await pumpApp(tester);
      await login(tester, 'asegurado@claimar.app', MockRepository.demoPassword);
      expect(find.text('Mis reclamos'), findsWidgets);

      // abrir registro
      await tester.tap(find.textContaining('Reportar').first);
      await tester.pumpAndSettle();
      expect(find.byType(CaseRegistroScreen), findsOneWidget);

      // Paso 0 vehículo/póliza
      await tester.tap(find.widgetWithText(FilledButton, 'Continuar'));
      await tester.pumpAndSettle();

      // Paso 1 siniestro
      await tester.tap(find.byType(DropdownButtonFormField<AccidentType>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choque').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).last, 'Golpe leve E2E');
      await scrollTo(
        tester,
        find.widgetWithText(OutlinedButton, 'Obtener ubicación GPS'),
      );
      await tester.tap(
        find.widgetWithText(OutlinedButton, 'Obtener ubicación GPS'),
      );
      await tester.pump(const Duration(milliseconds: 1400));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Continuar'));
      await tester.pumpAndSettle();

      // Paso 2: cámara no disponible en emulador; completar caso por datos mock
      // (misma lógica de dominio) y abrir detalle para validar flujo restante.
      final policy = repo.myPolicies.first;
      final c = repo.addCase(
        vehicle: policy.vehicle,
        accidentType: AccidentType.choque,
        latitude: -3.99313,
        longitude: -79.20422,
        address: 'Av. Universitaria y Mercadillo, Loja',
        accidentDateTime: DateTime.now(),
        description: 'Golpe leve E2E',
        photos: [
          for (final a in PhotoAngle.requiredAngles)
            CasePhoto(
              id: 'e2e-${a.name}-${DateTime.now().millisecondsSinceEpoch}',
              caseId: 'tmp',
              angle: a,
              localPath: 'mock://${a.name}',
              capturedAt: DateTime.now(),
              latitude: -3.99313,
              longitude: -79.20422,
              syncStatus: SyncStatus.enCola,
            ),
        ],
      );
      await repo.analyzeCase(c);

      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.pushNamedAndRemoveUntil(Routes.home, (_) => false);
      await tester.pumpAndSettle();
      nav.pushNamed(Routes.detalleCaso, arguments: c.id);
      await tester.pumpAndSettle();

      expect(find.textContaining(c.caseNumber), findsWidgets);
      expect(repo.visibleCases.length, greaterThan(before));

      await scrollTo(
        tester,
        find.widgetWithText(FilledButton, 'Copiar mensaje para WhatsApp'),
      );
      await tester.tap(
        find.widgetWithText(FilledButton, 'Copiar mensaje para WhatsApp'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Mensaje copiado. Pégalo en WhatsApp.'), findsOneWidget);

      await scrollTo(
        tester,
        find.widgetWithText(OutlinedButton, 'Enviar por bot de Telegram'),
      );
      await tester.tap(
        find.widgetWithText(OutlinedButton, 'Enviar por bot de Telegram'),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('TELEGRAM_BOT_TOKEN'), findsOneWidget);
    });

    testWidgets('inspector: revisa y agenda visita', (tester) async {
      final repo = MockRepository.instance;
      await repo.login('inspector@claimar.app', MockRepository.demoPassword);
      final pending = repo.pendingReviews.first;
      repo.logout();

      await pumpApp(tester);
      await login(tester, 'inspector@claimar.app', MockRepository.demoPassword);
      expect(find.text('Reclamos'), findsWidgets);

      await tester.tap(find.text('Revisar ahora').first);
      await tester.pumpAndSettle();

      await scrollTo(tester, find.text('Requiere visita presencial'));
      await tester.tap(find.text('Requiere visita presencial'));
      await tester.pumpAndSettle();
      await scrollTo(
        tester,
        find.widgetWithText(FilledButton, 'Guardar revisión'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Guardar revisión'));
      await tester.pumpAndSettle();

      expect(pending.status, CaseStatus.visitaProgramada);
      expect(pending.confirmed, isTrue);
    });

    testWidgets('asegurado bloqueado en rutas de otros/inspector',
        (tester) async {
      final repo = MockRepository.instance;
      await repo.login('inspector@claimar.app', MockRepository.demoPassword);
      final other = repo.cases.firstWhere((c) => c.reportedById != 'u5');
      repo.logout();

      await pumpApp(tester);
      await login(tester, 'asegurado@claimar.app', MockRepository.demoPassword);

      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.pushNamed(Routes.revisar, arguments: other.id);
      await tester.pumpAndSettle();
      expect(find.text('Acceso restringido'), findsOneWidget);
      nav.pop();
      await tester.pumpAndSettle();

      nav.pushNamed(Routes.detalleCaso, arguments: other.id);
      await tester.pumpAndSettle();
      expect(find.text('Caso no encontrado'), findsOneWidget);
    });

    testWidgets('offline/sync: encola y sincroniza', (tester) async {
      final repo = MockRepository.instance;
      await repo.login('inspector@claimar.app', MockRepository.demoPassword);
      repo.offlineMode = true;
      final c = repo.addCase(
        vehicle: repo.cases.first.vehicle,
        accidentType: AccidentType.rayadura,
        latitude: -3.99,
        longitude: -79.2,
        address: 'Loja',
        accidentDateTime: DateTime.now(),
        description: 'Rayadura offline e2e',
        photos: const [],
      );
      expect(c.synced, isFalse);
      repo.logout();

      await pumpApp(tester);
      await login(tester, 'inspector@claimar.app', MockRepository.demoPassword);
      await tester.tap(find.text('Sincronizar'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Pendientes por subir'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Sincronizar ahora'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(repo.pendingSync, isEmpty);
    });
  });
}
