import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// Título de la aplicación que aparece en la pantalla de login
  ///
  /// In es, this message translates to:
  /// **'ClaimAR'**
  String get appTitle;

  /// Subtítulo descriptivo de la app en la pantalla de login
  ///
  /// In es, this message translates to:
  /// **'Inspección de siniestros vehiculares'**
  String get appSubtitle;

  /// Etiqueta del campo de correo electrónico
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get emailLabel;

  /// Texto de ayuda (hint) del campo de correo
  ///
  /// In es, this message translates to:
  /// **'correo@ejemplo.com'**
  String get emailHint;

  /// Mensaje de error cuando el campo de correo está vacío
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo'**
  String get emailErrorEmpty;

  /// Mensaje de error cuando el formato de correo es inválido
  ///
  /// In es, this message translates to:
  /// **'Correo no válido'**
  String get emailErrorInvalid;

  /// Etiqueta del campo de contraseña
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// Texto de ayuda (hint) del campo de contraseña
  ///
  /// In es, this message translates to:
  /// **'Mínimo 6 caracteres'**
  String get passwordHint;

  /// Mensaje de error cuando la contraseña es muy corta
  ///
  /// In es, this message translates to:
  /// **'Mínimo 6 caracteres'**
  String get passwordError;

  /// Texto del botón principal de inicio de sesión
  ///
  /// In es, this message translates to:
  /// **'Ingresar'**
  String get loginButton;

  /// Texto mostrado mientras se procesa el login (estado de carga)
  ///
  /// In es, this message translates to:
  /// **'Iniciando sesión...'**
  String get loginLoading;

  /// Texto del botón de acceso biométrico
  ///
  /// In es, this message translates to:
  /// **'Ingresar con huella'**
  String get biometricButton;

  /// Tooltip del botón biométrico para accesibilidad
  ///
  /// In es, this message translates to:
  /// **'Autenticación con huella digital'**
  String get biometricTooltip;

  /// Mensaje de error cuando las credenciales son inválidas
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos'**
  String get loginError;

  /// Título de la tarjeta de usuarios de prueba con placeholder para contraseña
  ///
  /// In es, this message translates to:
  /// **'Usuarios de prueba (contraseña: {password})'**
  String demoUsersTitle(String password);

  /// Rol del usuario de prueba mostrado como subtítulo
  ///
  /// In es, this message translates to:
  /// **'{role}'**
  String demoUserRole(String role);

  /// Mensaje con plural para cantidad de reportes (ejemplo ICU plural)
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{No hay reportes} =1{1 reporte} other{{count} reportes}}'**
  String reportsCount(int count);

  /// Fecha de la última inspección (formateada en código Dart)
  ///
  /// In es, this message translates to:
  /// **'Última inspección: {date}'**
  String lastInspectionDate(String date);

  /// Monto estimado (formateado en código Dart)
  ///
  /// In es, this message translates to:
  /// **'Costo estimado: {amount}'**
  String estimatedCost(String amount);

  /// Etiqueta para selector de idioma (reto opcional)
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get languageSelector;

  /// Opción para usar el idioma del sistema (reto opcional)
  ///
  /// In es, this message translates to:
  /// **'Idioma del teléfono'**
  String get systemLanguage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
