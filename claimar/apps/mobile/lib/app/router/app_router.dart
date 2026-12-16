import 'package:flutter/material.dart';

import '../../core/constants/enums.dart';
import '../../shared/models/mock_repository.dart';
import '../../shared/models/models.dart';
import '../../features/auth/login_screen.dart';
import '../../features/home/home_shell.dart';
import '../../features/claims/registro/registro_screen.dart';
import '../../features/claims/detalle/detalle_screen.dart';
import '../../features/assessment/severity_report_screen.dart';
import '../../features/augmented_reality/ar_view_screen.dart';
import '../../features/review/review_claim_screen.dart';
import '../../features/camera/car_scan_screen.dart';
import '../../features/camera/guided_camera_screen.dart';
import '../../features/settings/muestra_tipografica_screen.dart';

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
  static const tipografia = '/dev/tipografia';
}

/// Genera las rutas con nombre de la app (la usa `MaterialApp` en app.dart).
Route<dynamic> generarRuta(RouteSettings settings) {
  final args = settings.arguments;
  final repository = MockRepository.instance;
  final user = repository.currentUser;
  const rutasPrivadas = {
    Routes.home,
    Routes.nuevoCaso,
    Routes.detalleCaso,
    Routes.severidad,
    Routes.ar,
    Routes.guiaCarro,
    Routes.camara,
    Routes.revisar,
  };
  if (rutasPrivadas.contains(settings.name) && user == null) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => const _AccesoRestringido(
        message: 'Inicia sesión para acceder a esta pantalla.',
        loginRequired: true,
      ),
    );
  }
  if (settings.name == Routes.revisar && user?.role == UserRole.asegurado) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => const _AccesoRestringido(
        message: 'Solo el equipo de inspección puede revisar un reclamo.',
      ),
    );
  }

  // Rutas que reciben el id de un caso: si el id no existe (por ejemplo
  // 99999) se muestra "Caso no encontrado" en vez de fallar con un `!` nulo.
  const rutasConId = {
    Routes.detalleCaso,
    Routes.severidad,
    Routes.ar,
    Routes.revisar,
  };
  final claim = args is String ? repository.caseById(args) : null;
  if (rutasConId.contains(settings.name) && claim == null) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => const _CasoNoEncontrado(),
    );
  }
  if (rutasConId.contains(settings.name) &&
      claim != null &&
      user != null &&
      user.role == UserRole.asegurado &&
      claim.reportedById != user.id) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => const _CasoNoEncontrado(),
    );
  }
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
        builder: (_) => CaseDetailScreen(item: repository.caseById(args as String)!),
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
      // Acepta CapturaArgs (registro) o solo el ángulo (guía 3D).
      final captura = switch (args) {
        CapturaArgs a => a,
        PhotoAngle a => CapturaArgs(angulo: a),
        _ => null,
      };
      if (captura == null) {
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
        builder: (_) => GuidedCameraScreen(args: captura),
      );
    case Routes.tipografia:
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => const MuestraTipograficaScreen(),
      );
  }
  return MaterialPageRoute(
    builder: (_) =>
        const Scaffold(body: Center(child: Text('Pantalla no encontrada'))),
  );
}

/// Pantalla para un id de caso que no existe.
class _CasoNoEncontrado extends StatelessWidget {
  const _CasoNoEncontrado();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Caso no encontrado')),
      body: const SafeArea(
        child: Center(child: Text('El caso que buscas no existe.')),
      ),
    );
  }
}

class _AccesoRestringido extends StatelessWidget {
  const _AccesoRestringido({required this.message, this.loginRequired = false});

  final String message;
  final bool loginRequired;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acceso restringido')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  if (loginRequired) {
                    Navigator.of(context)
                        .pushNamedAndRemoveUntil(Routes.login, (_) => false);
                  } else {
                    Navigator.of(context).maybePop();
                  }
                },
                child: Text(loginRequired ? 'Iniciar sesión' : 'Volver'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
