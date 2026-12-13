import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:claimar/l10n/app_localizations.dart';
import 'package:claimar/l10n/idioma.dart';

import 'package:claimar/tema/tema_app.dart';
import 'package:claimar/features/auth/login_screen.dart';
import 'package:claimar/features/cases_list/cases_list_screen.dart';
import 'package:claimar/features/policies/policies_screen.dart';
import 'package:claimar/features/review/review_inbox_screen.dart';
import 'package:claimar/features/severity/severity_report_screen.dart';
import 'package:claimar/shared/data/mock_repository.dart';

/// Pantallas adaptadas al diseño de Stitch: se renderizan sin desbordes en
/// un teléfono angosto (360 x 780).
Future<void> pumpPhone(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: temaClaro,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: idiomasApp,
      locale: const Locale('es'),
      home: screen,
    ),
  );
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  final repo = MockRepository.instance;

  testWidgets('Login muestra perfiles y emergencia solo para asegurado', (
    tester,
  ) async {
    await pumpPhone(tester, const LoginScreen());
    expect(find.text('Peritos'), findsOneWidget);
    expect(find.text('¿Emergencia en carretera?'), findsOneWidget);
    await tester.tap(find.text('Peritos'));
    await tester.pump();
    expect(find.text('¿Emergencia en carretera?'), findsNothing);
  });

  testWidgets('Mis reclamos del asegurado con saludo y llamada a reportar', (
    tester,
  ) async {
    repo.currentUser = repo.users.firstWhere(
      (u) => u.email == 'asegurado@claimar.app',
    );
    await pumpPhone(tester, const CasesListScreen());
    expect(find.text('Hola, Pedro Salinas'), findsOneWidget);
    expect(find.text('Reportar nuevo siniestro'), findsOneWidget);
    expect(find.text('Ver seguimiento'), findsWidgets);
  });

  testWidgets('Mis pólizas muestra lo que cubre y no cubre', (tester) async {
    repo.currentUser = repo.users.firstWhere(
      (u) => u.email == 'asegurado@claimar.app',
    );
    await pumpPhone(tester, const PoliciesScreen());
    expect(find.text('Póliza Todo riesgo'), findsOneWidget);
    expect(find.text('No cubre'), findsWidgets);
  });

  testWidgets('Bandeja del perito con indicadores y acciones', (tester) async {
    repo.currentUser = repo.users.firstWhere(
      (u) => u.email == 'inspector@claimar.app',
    );
    await pumpPhone(tester, const ReviewInboxScreen());
    expect(find.text('Por validar'.toUpperCase()), findsOneWidget);
    expect(find.text('Revisar y dictaminar'), findsWidgets);
  });

  testWidgets('Resultado IA con anillo de confianza y próximos pasos', (
    tester,
  ) async {
    repo.currentUser = repo.users.firstWhere(
      (u) => u.email == 'asegurado@claimar.app',
    );
    await pumpPhone(tester, const SeverityReportScreen(caseId: 'c1265'));
    expect(find.text('NIVEL GRAVE'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Próximos pasos'), 300);
    expect(find.text('Próximos pasos'), findsOneWidget);
  });
}
