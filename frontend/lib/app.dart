import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/constants/enums.dart';
import 'features/ar_movil/ar_view_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/camera/car_scan_screen.dart';
import 'features/camera/guided_camera_screen.dart';
import 'features/case_detalle/case_detail_screen.dart';
import 'features/case_registro/case_registro_screen.dart';
import 'features/home/home_shell.dart';
import 'features/review/review_claim_screen.dart';
import 'features/severity/severity_report_screen.dart';
import 'features/typography/typography_sample_screen.dart';
import 'l10n/app_localizations.dart';
import 'shared/models/models.dart';
import 'tema/tema_app.dart';

/// Rutas de la app (navegación con Navigator y rutas con nombre).
class Routes {
  static const login = '/';
  static const home = '/inicio';
  static const nuevoCaso = '/caso/nuevo';
  static const detalleCaso = '/caso/detalle';
  static const severidad = '/caso/severidad';
  static const ar = '/caso/ar';
  static const guiaCarro = '/caso/guia';
  static const camara = '/camara';
  static const revisar = '/caso/revisar';
  static const tipografia = '/tipografia';
}

class ClaimArApp extends StatelessWidget {
  const ClaimArApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClaimAR',
      debugShowCheckedModeBanner: false,
      theme: temaClaro,
      darkTheme: temaOscuro,
      themeMode: ThemeMode.system,
      builder: (context, child) =>
          SafeArea(child: child ?? const SizedBox.shrink()),
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: Routes.login,
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    switch (settings.name) {
      case Routes.login:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      case Routes.home:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const HomeShell(),
        );
      case Routes.nuevoCaso:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const CaseRegistroScreen(),
        );
      case Routes.detalleCaso:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => CaseDetailScreen(caseId: args as String),
        );
      case Routes.severidad:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => SeverityReportScreen(caseId: args as String),
        );
      case Routes.ar:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ArViewScreen(caseId: args as String),
        );
      case Routes.revisar:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ReviewClaimScreen(caseId: args as String),
        );
      case Routes.guiaCarro:
        if (args is! CarScanArgs) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => const Scaffold(
              body: Center(child: Text('Pantalla no encontrada')),
            ),
          );
        }
        return MaterialPageRoute<CasePhoto>(
          settings: settings,
          builder: (_) => CarScanScreen(args: args),
        );
      case Routes.camara:
        if (args is! PhotoAngle) {
          return MaterialPageRoute<CasePhoto>(
            settings: settings,
            fullscreenDialog: true,
            builder: (_) => const Scaffold(
              body: Center(child: Text('Pantalla no encontrada')),
            ),
          );
        }
        return MaterialPageRoute<CasePhoto>(
          settings: settings,
          fullscreenDialog: true,
          builder: (_) => GuidedCameraScreen(angle: args),
        );
      case Routes.tipografia:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const TypographySampleScreen(),
        );
    }
    return MaterialPageRoute(
      builder: (_) =>
          const Scaffold(body: Center(child: Text('Pantalla no encontrada'))),
    );
  }
}
