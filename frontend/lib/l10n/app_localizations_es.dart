// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'ClaimAR';

  @override
  String get appSubtitle => 'Inspección de siniestros vehiculares';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get emailHint => 'correo@ejemplo.com';

  @override
  String get emailErrorEmpty => 'Ingresa tu correo';

  @override
  String get emailErrorInvalid => 'Correo no válido';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get passwordHint => 'Mínimo 6 caracteres';

  @override
  String get passwordError => 'Mínimo 6 caracteres';

  @override
  String get loginButton => 'Ingresar';

  @override
  String get loginLoading => 'Iniciando sesión...';

  @override
  String get biometricButton => 'Ingresar con huella';

  @override
  String get biometricTooltip => 'Autenticación con huella digital';

  @override
  String get loginError => 'Correo o contraseña incorrectos';

  @override
  String demoUsersTitle(String password) {
    return 'Usuarios de prueba (contraseña: $password)';
  }

  @override
  String demoUserRole(String role) {
    return '$role';
  }

  @override
  String reportsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reportes',
      one: '1 reporte',
      zero: 'No hay reportes',
    );
    return '$_temp0';
  }

  @override
  String lastInspectionDate(String date) {
    return 'Última inspección: $date';
  }

  @override
  String estimatedCost(String amount) {
    return 'Costo estimado: $amount';
  }

  @override
  String get languageSelector => 'Idioma';

  @override
  String get systemLanguage => 'Idioma del teléfono';
}
