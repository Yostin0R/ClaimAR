// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTagline => 'Augmented expert inspection';

  @override
  String get logoLabel => 'ClaimAR logo';

  @override
  String get roleAsegurado => 'Insured';

  @override
  String get rolePeritos => 'Adjusters';

  @override
  String get roleInspector => 'Inspector';

  @override
  String get roleAjustador => 'Adjuster';

  @override
  String get roleSupervisor => 'Supervisor';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailRequired => 'Enter your email';

  @override
  String get emailInvalid => 'Invalid email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get passwordMin => 'At least 6 characters';

  @override
  String get rememberSession => 'Remember me';

  @override
  String get loginCta => 'Sign in';

  @override
  String get quickAuth => 'OR QUICK SIGN-IN';

  @override
  String get biometricTitle => 'Fingerprint / Face ID';

  @override
  String get biometricSubtitle => 'Local biometric authentication';

  @override
  String get biometricCta => 'Sign in';

  @override
  String get emergencyTitle => 'Roadside emergency?';

  @override
  String get emergencySubtitle => '24/7 assistance without signing in';

  @override
  String get emergencyDialogTitle => '24/7 assistance';

  @override
  String get emergencyDialogBody =>
      'Simulated: it would call the insurer\'s roadside assistance line. If someone is injured, call 911 first.';

  @override
  String get understood => 'Got it';

  @override
  String demoUsers(int count, String password) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count test users (password: $password)',
      one: '$count test user (password: $password)',
      zero: 'No test users',
    );
    return '$_temp0';
  }

  @override
  String get invalidCredentials => 'Incorrect email or password';

  @override
  String get legalFooter =>
      'UIDE Integrative Project · Complies with Ecuador\'s Organic Personal Data Protection Law (LOPDP).';

  @override
  String get typographySample => 'Typography sample';

  @override
  String get typeScale => 'Theme type scale';

  @override
  String get typeSample => 'A quick vehicle inspection';

  @override
  String get fontWeights => 'Inter weights (true bold)';
}
