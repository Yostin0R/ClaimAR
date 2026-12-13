// Genera las capturas de la entrega GPE S6 (tema y diseño adaptable).
//
//   cd frontend
//   flutter test tool/capturas_test.dart
//
// Deja los PNG en ../capturas/<pantalla>/{claro,oscuro,horizontal,letra_maxima,tableta}.png
// Usa la fuente Roboto y los íconos Material que trae el SDK de Flutter, para
// que el texto se vea real (en pruebas Flutter dibuja cajas por defecto).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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

Future<void> cargarFuentes() async {
  final raiz = Platform.environment['FLUTTER_ROOT'] ?? r'C:\src\flutter';
  final dir = '$raiz/bin/cache/artifacts/material_fonts';
  Future<ByteData> leer(String f) async =>
      ByteData.sublistView(File('$dir/$f').readAsBytesSync());
  final roboto = FontLoader('Roboto');
  for (final f in [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-black.ttf',
  ]) {
    roboto.addFont(leer(f));
  }
  await roboto.load();
  final iconos = FontLoader('MaterialIcons')
    ..addFont(leer('materialicons-regular.otf'));
  await iconos.load();
}

/// En el teléfono los estilos sin familia usan la fuente del sistema; en
/// pruebas usarían "Ahem" (cajas), así que para las capturas se fija Roboto.
final claroRoboto = construirTema(Brightness.light, fuente: 'Roboto');
final oscuroRoboto = construirTema(Brightness.dark, fuente: 'Roboto');

enum Variante {
  claro(Size(360, 780), 1, ThemeMode.light),
  oscuro(Size(360, 780), 1, ThemeMode.dark),
  horizontal(Size(780, 360), 1, ThemeMode.light),
  letraMaxima(Size(360, 780), 2, ThemeMode.light),
  tableta(Size(1280, 800), 1, ThemeMode.light);

  const Variante(this.size, this.letra, this.modo);
  final Size size;
  final double letra;
  final ThemeMode modo;

  String get archivo => this == letraMaxima ? 'letra_maxima' : name;
}

void entrarComo(String rol) {
  final repo = MockRepository.instance;
  repo.currentUser = repo.users.firstWhere(
    (u) => u.email == '$rol@claimar.app',
  );
}

final pantallas = <String, (String, Widget Function())>{
  'principal_asegurado': ('asegurado', () => const HomeShell()),
  'principal_perito': ('inspector', () => const HomeShell()),
  'login': ('asegurado', () => const LoginScreen()),
  'mis_reclamos': ('asegurado', () => const CasesListScreen()),
  'mis_polizas': ('asegurado', () => const PoliciesScreen()),
  'resultado_ia': (
    'asegurado',
    () => const SeverityReportScreen(caseId: 'c1265'),
  ),
  'bandeja_perito': ('inspector', () => const ReviewInboxScreen()),
  'avisos': ('inspector', () => const NotificationsScreen()),
  'sincronizacion': ('inspector', () => const SyncScreen()),
  'perfil': ('inspector', () => const ProfileScreen()),
};

void main() {
  setUpAll(cargarFuentes);

  pantallas.forEach((nombre, datos) {
    final (rol, crear) = datos;
    for (final v in Variante.values) {
      testWidgets('captura $nombre · ${v.archivo}', (tester) async {
        entrarComo(rol);
        const dpr = 2.0;
        tester.view.physicalSize = v.size * dpr;
        tester.view.devicePixelRatio = dpr;
        tester.platformDispatcher.textScaleFactorTestValue = v.letra;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final marco = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: marco,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: idiomasApp,
              locale: const Locale('es'),
              theme: claroRoboto,
              darkTheme: oscuroRoboto,
              themeMode: v.modo,
              home: crear(),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 3));

        // En tableta, Mis reclamos abre el primer reclamo en el panel derecho.
        if (nombre == 'mis_reclamos' && v == Variante.tableta) {
          final boton = find.text('Ver seguimiento').first;
          await tester.ensureVisible(boton);
          await tester.pump();
          await tester.tap(boton);
          await tester.pump(const Duration(seconds: 2));
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, 300),
          );
          await tester.pump(const Duration(seconds: 1));
        }

        await tester.runAsync(() async {
          final boundary =
              marco.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final ui.Image img = await boundary.toImage(pixelRatio: dpr);
          final png = await img.toByteData(format: ui.ImageByteFormat.png);
          File('../capturas/$nombre/${v.archivo}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
        });
      });
    }
  });
}
