// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appNombre => 'ClaimAR';

  @override
  String get logoSemantica => 'ClaimAR logo';

  @override
  String get loginSubtitulo => 'Augmented claims inspection';

  @override
  String get loginPerfilAsegurado => 'Insured';

  @override
  String get loginPerfilPeritos => 'Staff';

  @override
  String get loginCorreo => 'Email';

  @override
  String get loginCorreoVacio => 'Enter your email';

  @override
  String get loginCorreoInvalido => 'Invalid email';

  @override
  String get loginContrasena => 'Password';

  @override
  String get loginMostrarContrasena => 'Show password';

  @override
  String get loginOcultarContrasena => 'Hide password';

  @override
  String get loginContrasenaCorta => 'At least 6 characters';

  @override
  String get loginRecordar => 'Remember me';

  @override
  String get loginIniciar => 'Sign in';

  @override
  String get loginErrorCredenciales => 'Wrong email or password';

  @override
  String loginIntentosRestantes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts left.',
      one: '1 attempt left.',
      zero: 'No attempts left. Sign in with your fingerprint.',
    );
    return '$_temp0';
  }

  @override
  String get loginSeparadorRapido => 'OR QUICK SIGN-IN';

  @override
  String get loginBiometriaTitulo => 'Fingerprint / Face ID';

  @override
  String get loginBiometriaSubtitulo => 'On-device biometric sign-in';

  @override
  String get loginIngresar => 'Sign in';

  @override
  String get loginEmergenciaTitulo => 'Roadside emergency?';

  @override
  String get loginEmergenciaSubtitulo => '24/7 assistance without signing in';

  @override
  String get loginEmergenciaSemantica => 'Call 24/7 assistance';

  @override
  String get loginAsistenciaTitulo => '24/7 assistance';

  @override
  String get loginAsistenciaTexto =>
      'Simulated: this would call the insurer\'s roadside assistance line. If anyone is injured, call 911 first.';

  @override
  String get loginEntendido => 'Got it';

  @override
  String loginUsuariosPrueba(int count, String password) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count test users',
      one: '1 test user',
      zero: 'No test users',
    );
    return '$_temp0 (password: $password)';
  }

  @override
  String get loginPie =>
      'UIDE Capstone Project · Complies with Ecuador\'s Personal Data Protection Law (LOPDP).';

  @override
  String loginFechaHoy(DateTime fecha) {
    final intl.DateFormat fechaDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String fechaString = fechaDateFormat.format(fecha);

    return 'Today is $fechaString';
  }

  @override
  String get rolAsegurado => 'Policyholder';

  @override
  String get rolInspector => 'Inspector';

  @override
  String get rolAjustador => 'Adjuster';

  @override
  String get rolSupervisor => 'Supervisor';

  @override
  String get rolAdmin => 'Administrator';

  @override
  String get idiomaTooltip => 'Change language';

  @override
  String get idiomaTelefono => 'Phone language';

  @override
  String get idiomaEspanol => 'Español';

  @override
  String get idiomaIngles => 'English';

  @override
  String get muestraEnlace => 'Type specimen';

  @override
  String get muestraTitulo => 'Type specimen';

  @override
  String muestraPeso(int peso) {
    return 'Inter $peso · Policyholder reports a claim';
  }

  @override
  String get muestraEstilos => 'Theme styles';

  @override
  String get muestraPesos => 'Bundled weights';
}
