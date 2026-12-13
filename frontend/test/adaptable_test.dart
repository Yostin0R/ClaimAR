import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:claimar/l10n/app_localizations.dart';
import 'package:claimar/l10n/idioma.dart';

import 'package:claimar/features/auth/login_screen.dart';
import 'package:claimar/features/cases_list/cases_list_screen.dart';
import 'package:claimar/features/home/home_shell.dart';
import 'package:claimar/features/notifications/notifications_screen.dart';
import 'package:claimar/features/offline_sync/sync_screen.dart';
import 'package:claimar/features/policies/policies_screen.dart';
import 'package:claimar/features/review/review_inbox_screen.dart';
import 'package:claimar/features/settings/profile_screen.dart';
import 'package:claimar/features/severity/severity_report_screen.dart';
import 'package:claimar/shared/data/mock_repository.dart';
import 'package:claimar/tema/tema_app.dart';

/// Ficha de práctica: tema claro/oscuro, diseño adaptable y robustez.
/// Un desborde ("RenderFlex overflowed") hace fallar la prueba.

const telefono = Size(360, 780);
const horizontal = Size(780, 360);
const tableta = Size(1280, 800);

Future<void> pumpEn(
  WidgetTester tester,
  Widget pantalla, {
  Size size = telefono,
  double letra = 1,
  ThemeMode modo = ThemeMode.light,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = letra;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      theme: temaClaro,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: idiomasApp,
      locale: const Locale('es'),
      darkTheme: temaOscuro,
      themeMode: modo,
      home: pantalla,
    ),
  );
  await tester.pump(const Duration(seconds: 3));
}

void entrarComo(String rol) {
  final repo = MockRepository.instance;
  repo.currentUser = repo.users.firstWhere(
    (u) => u.email == '$rol@claimar.app',
  );
}

/// Contraste WCAG entre dos colores.
double contraste(Color a, Color b) {
  double lum(Color c) {
    double ch(double v) =>
        v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
  }

  final l1 = lum(a), l2 = lum(b);
  return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05);
}

void main() {
  group('Contraste AA del tema (texto 4.5:1)', () {
    for (final (nombre, tema) in [
      ('claro', temaClaro),
      ('oscuro', temaOscuro),
    ]) {
      test('Tema $nombre', () {
        final cs = tema.colorScheme;
        final e = tema.extension<ColoresEstado>()!;
        final fondo = cs.surface;
        final tarjeta = cs.surfaceContainerLowest;
        for (final (par, a, b) in [
          ('texto principal', cs.onSurface, fondo),
          ('texto secundario', cs.onSurfaceVariant, fondo),
          ('texto secundario en tarjeta', cs.onSurfaceVariant, tarjeta),
          ('título (primary)', cs.primary, fondo),
          ('botón primario', cs.onPrimary, cs.primary),
          ('éxito', e.exito, tarjeta),
          ('aviso', e.aviso, tarjeta),
          ('peligro', e.peligro, tarjeta),
          ('grave', e.grave, tarjeta),
          ('información', e.informacion, tarjeta),
        ]) {
          expect(
            contraste(a, b),
            greaterThanOrEqualTo(4.5),
            reason: '$par en tema $nombre',
          );
        }
      });
    }
  });

  group('Navegación principal: barra < 600 <= riel', () {
    testWidgets('Teléfono vertical usa NavigationBar', (tester) async {
      entrarComo('asegurado');
      await pumpEn(tester, const HomeShell());
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('Teléfono horizontal y tableta usan NavigationRail', (
      tester,
    ) async {
      entrarComo('inspector');
      await pumpEn(tester, const HomeShell(), size: horizontal);
      expect(find.byType(NavigationRail), findsOneWidget);
      await pumpEn(tester, const HomeShell(), size: tableta);
      expect(find.byType(NavigationRail), findsOneWidget);
    });
  });

  testWidgets('Lista con detalle desde 840 conserva la selección', (
    tester,
  ) async {
    entrarComo('asegurado');
    await pumpEn(tester, const CasesListScreen(), size: tableta);
    expect(find.text('Elige un reclamo para ver su detalle'), findsOneWidget);
    await tester.ensureVisible(find.text('Ver seguimiento').first);
    await tester.pump();
    await tester.tap(find.text('Ver seguimiento').first);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Elige un reclamo para ver su detalle'), findsNothing);
  });

  final pantallas = <String, (String, Widget)>{
    'Login': ('asegurado', const LoginScreen()),
    'Mis reclamos': ('asegurado', const CasesListScreen()),
    'Mis pólizas': ('asegurado', const PoliciesScreen()),
    'Resultado IA': ('asegurado', const SeverityReportScreen(caseId: 'c1265')),
    'Bandeja del perito': ('inspector', const ReviewInboxScreen()),
    'Avisos': ('inspector', const NotificationsScreen()),
    'Sincronización': ('inspector', const SyncScreen()),
    'Perfil': ('inspector', const ProfileScreen()),
  };

  group('Robustez sin desbordes', () {
    pantallas.forEach((nombre, datos) {
      final (rol, pantalla) = datos;
      testWidgets('$nombre · letra 2x en vertical', (tester) async {
        entrarComo(rol);
        await pumpEn(tester, pantalla, letra: 2);
      });
      testWidgets('$nombre · horizontal, modo oscuro', (tester) async {
        entrarComo(rol);
        await pumpEn(tester, pantalla, size: horizontal, modo: ThemeMode.dark);
      });
      testWidgets('$nombre · tableta', (tester) async {
        entrarComo(rol);
        await pumpEn(tester, pantalla, size: tableta);
      });
    });
  });
}
