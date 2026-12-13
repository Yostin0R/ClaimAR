// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ClaimAR';

  @override
  String get appSubtitle => 'Vehicle accident inspection';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'email@example.com';

  @override
  String get emailErrorEmpty => 'Enter your email';

  @override
  String get emailErrorInvalid => 'Invalid email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Minimum 6 characters';

  @override
  String get passwordError => 'Minimum 6 characters';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginLoading => 'Signing in...';

  @override
  String get biometricButton => 'Sign in with fingerprint';

  @override
  String get biometricTooltip => 'Fingerprint authentication';

  @override
  String get loginError => 'Incorrect email or password';

  @override
  String demoUsersTitle(String password) {
    return 'Demo users (password: $password)';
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
      other: '$count reports',
      one: '1 report',
      zero: 'No reports',
    );
    return '$_temp0';
  }

  @override
  String lastInspectionDate(String date) {
    return 'Last inspection: $date';
  }

  @override
  String estimatedCost(String amount) {
    return 'Estimated cost: $amount';
  }

  @override
  String get languageSelector => 'Language';

  @override
  String get systemLanguage => 'Phone language';
}
