// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appNombre => 'ClaimAR';

  @override
  String get logoSemantica => 'Logotipo de ClaimAR';

  @override
  String get loginSubtitulo => 'Inspección pericial aumentada';

  @override
  String get loginPerfilAsegurado => 'Asegurado';

  @override
  String get loginPerfilPeritos => 'Peritos';

  @override
  String get loginCorreo => 'Correo electrónico';

  @override
  String get loginCorreoVacio => 'Ingresa tu correo';

  @override
  String get loginCorreoInvalido => 'Correo no válido';

  @override
  String get loginContrasena => 'Contraseña';

  @override
  String get loginMostrarContrasena => 'Mostrar contraseña';

  @override
  String get loginOcultarContrasena => 'Ocultar contraseña';

  @override
  String get loginContrasenaCorta => 'Mínimo 6 caracteres';

  @override
  String get loginRecordar => 'Recordar sesión';

  @override
  String get loginIniciar => 'Iniciar sesión';

  @override
  String get loginErrorCredenciales => 'Correo o contraseña incorrectos';

  @override
  String loginIntentosRestantes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Te quedan $count intentos.',
      one: 'Te queda 1 intento.',
      zero: 'No te quedan intentos. Ingresa con tu huella.',
    );
    return '$_temp0';
  }

  @override
  String get loginSeparadorRapido => 'O AUTENTICACIÓN RÁPIDA';

  @override
  String get loginBiometriaTitulo => 'Huella / Face ID';

  @override
  String get loginBiometriaSubtitulo => 'Autenticación biométrica local';

  @override
  String get loginIngresar => 'Ingresar';

  @override
  String get loginEmergenciaTitulo => '¿Emergencia en carretera?';

  @override
  String get loginEmergenciaSubtitulo => 'Asistencia 24/7 sin iniciar sesión';

  @override
  String get loginEmergenciaSemantica => 'Llamar a asistencia 24/7';

  @override
  String get loginAsistenciaTitulo => 'Asistencia 24/7';

  @override
  String get loginAsistenciaTexto =>
      'Simulado: se llamaría a la línea de asistencia vial de la aseguradora. Si hay heridos, llama primero al 911.';

  @override
  String get loginEntendido => 'Entendido';

  @override
  String loginUsuariosPrueba(int count, String password) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count usuarios de prueba',
      one: '1 usuario de prueba',
      zero: 'Sin usuarios de prueba',
    );
    return '$_temp0 (contraseña: $password)';
  }

  @override
  String get loginPie =>
      'Proyecto Integrador UIDE · Cumple la Ley Orgánica de Protección de Datos Personales (LOPDP, Ecuador).';

  @override
  String loginFechaHoy(DateTime fecha) {
    final intl.DateFormat fechaDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String fechaString = fechaDateFormat.format(fecha);

    return 'Hoy es $fechaString';
  }

  @override
  String get rolAsegurado => 'Asegurado';

  @override
  String get rolInspector => 'Inspector';

  @override
  String get rolAjustador => 'Ajustador';

  @override
  String get rolSupervisor => 'Supervisor';

  @override
  String get rolAdmin => 'Administrador';

  @override
  String get idiomaTooltip => 'Cambiar idioma';

  @override
  String get idiomaTelefono => 'Idioma del teléfono';

  @override
  String get idiomaEspanol => 'Español';

  @override
  String get idiomaIngles => 'English';

  @override
  String get muestraEnlace => 'Muestra tipográfica';

  @override
  String get muestraTitulo => 'Muestra tipográfica';

  @override
  String muestraPeso(int peso) {
    return 'Inter $peso · Asegurado reporta un siniestro';
  }

  @override
  String get muestraEstilos => 'Estilos del tema';

  @override
  String get muestraPesos => 'Pesos empaquetados';
}
