// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTagline => 'Inspección pericial aumentada';

  @override
  String get logoLabel => 'Logotipo de ClaimAR';

  @override
  String get roleAsegurado => 'Asegurado';

  @override
  String get rolePeritos => 'Peritos';

  @override
  String get roleInspector => 'Inspector';

  @override
  String get roleAjustador => 'Ajustador';

  @override
  String get roleSupervisor => 'Supervisor';

  @override
  String get roleAdmin => 'Administrador';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get emailRequired => 'Ingresa tu correo';

  @override
  String get emailInvalid => 'Correo no válido';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get passwordMin => 'Mínimo 6 caracteres';

  @override
  String get rememberSession => 'Recordar sesión';

  @override
  String get loginCta => 'Iniciar sesión';

  @override
  String get quickAuth => 'O AUTENTICACIÓN RÁPIDA';

  @override
  String get biometricTitle => 'Huella / Face ID';

  @override
  String get biometricSubtitle => 'Autenticación biométrica local';

  @override
  String get biometricCta => 'Ingresar';

  @override
  String get emergencyTitle => '¿Emergencia en carretera?';

  @override
  String get emergencySubtitle => 'Asistencia 24/7 sin iniciar sesión';

  @override
  String get emergencyDialogTitle => 'Asistencia 24/7';

  @override
  String get emergencyDialogBody =>
      'Simulado: se llamaría a la línea de asistencia vial de la aseguradora. Si hay heridos, llama primero al 911.';

  @override
  String get understood => 'Entendido';

  @override
  String demoUsers(int count, String password) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count usuarios de prueba (contraseña: $password)',
      one: '$count usuario de prueba (contraseña: $password)',
      zero: 'Sin usuarios de prueba',
    );
    return '$_temp0';
  }

  @override
  String get invalidCredentials => 'Correo o contraseña incorrectos';

  @override
  String get legalFooter =>
      'Proyecto Integrador UIDE · Cumple la Ley Orgánica de Protección de Datos Personales (LOPDP, Ecuador).';

  @override
  String get typographySample => 'Muestra tipográfica';

  @override
  String get typeScale => 'Escala del tema';

  @override
  String get typeSample => 'La rápida inspección del vehículo';

  @override
  String get fontWeights => 'Pesos de Inter (negrita real)';
}
