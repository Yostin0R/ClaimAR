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

  /// Subtítulo bajo el logotipo de la marca en la pantalla de acceso
  ///
  /// In es, this message translates to:
  /// **'Inspección pericial aumentada'**
  String get appTagline;

  /// Etiqueta accesible del logotipo de la marca
  ///
  /// In es, this message translates to:
  /// **'Logotipo de ClaimAR'**
  String get logoLabel;

  /// Perfil del asegurado en el selector de acceso
  ///
  /// In es, this message translates to:
  /// **'Asegurado'**
  String get roleAsegurado;

  /// Perfil del equipo de peritos en el selector de acceso
  ///
  /// In es, this message translates to:
  /// **'Peritos'**
  String get rolePeritos;

  /// Rol de usuario inspector
  ///
  /// In es, this message translates to:
  /// **'Inspector'**
  String get roleInspector;

  /// Rol de usuario ajustador
  ///
  /// In es, this message translates to:
  /// **'Ajustador'**
  String get roleAjustador;

  /// Rol de usuario supervisor
  ///
  /// In es, this message translates to:
  /// **'Supervisor'**
  String get roleSupervisor;

  /// Rol de usuario administrador
  ///
  /// In es, this message translates to:
  /// **'Administrador'**
  String get roleAdmin;

  /// Etiqueta del campo de correo electrónico
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get emailLabel;

  /// Error cuando el correo electrónico está vacío
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo'**
  String get emailRequired;

  /// Error cuando el correo electrónico no tiene formato válido
  ///
  /// In es, this message translates to:
  /// **'Correo no válido'**
  String get emailInvalid;

  /// Etiqueta del campo de contraseña
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// Tooltip del botón que muestra la contraseña
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get showPassword;

  /// Tooltip del botón que oculta la contraseña
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get hidePassword;

  /// Error cuando la contraseña es demasiado corta
  ///
  /// In es, this message translates to:
  /// **'Mínimo 6 caracteres'**
  String get passwordMin;

  /// Casilla para recordar la sesión iniciada
  ///
  /// In es, this message translates to:
  /// **'Recordar sesión'**
  String get rememberSession;

  /// Botón principal que inicia sesión
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get loginCta;

  /// Separador para el acceso rápido con biometría
  ///
  /// In es, this message translates to:
  /// **'O AUTENTICACIÓN RÁPIDA'**
  String get quickAuth;

  /// Título de la tarjeta de acceso biométrico
  ///
  /// In es, this message translates to:
  /// **'Huella / Face ID'**
  String get biometricTitle;

  /// Descripción del acceso biométrico
  ///
  /// In es, this message translates to:
  /// **'Autenticación biométrica local'**
  String get biometricSubtitle;

  /// Botón para iniciar sesión con biometría
  ///
  /// In es, this message translates to:
  /// **'Ingresar'**
  String get biometricCta;

  /// Título del bloque de emergencia de la pantalla de acceso
  ///
  /// In es, this message translates to:
  /// **'¿Emergencia en carretera?'**
  String get emergencyTitle;

  /// Subtítulo del bloque de emergencia
  ///
  /// In es, this message translates to:
  /// **'Asistencia 24/7 sin iniciar sesión'**
  String get emergencySubtitle;

  /// Título del diálogo de asistencia vial
  ///
  /// In es, this message translates to:
  /// **'Asistencia 24/7'**
  String get emergencyDialogTitle;

  /// Cuerpo del diálogo de asistencia vial
  ///
  /// In es, this message translates to:
  /// **'Simulado: se llamaría a la línea de asistencia vial de la aseguradora. Si hay heridos, llama primero al 911.'**
  String get emergencyDialogBody;

  /// Botón para cerrar el diálogo de asistencia
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get understood;

  /// Cantidad de usuarios de demostración con la contraseña compartida
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0 {Sin usuarios de prueba} one {{count} usuario de prueba (contraseña: {password})} other {{count} usuarios de prueba (contraseña: {password})}}'**
  String demoUsers(int count, String password);

  /// Mensaje cuando el acceso falla
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos'**
  String get invalidCredentials;

  /// Pie legal sobre protección de datos
  ///
  /// In es, this message translates to:
  /// **'Proyecto Integrador UIDE · Cumple la Ley Orgánica de Protección de Datos Personales (LOPDP, Ecuador).'**
  String get legalFooter;

  /// Acceso a la pantalla de muestra tipográfica
  ///
  /// In es, this message translates to:
  /// **'Muestra tipográfica'**
  String get typographySample;

  /// Encabezado de los estilos tipográficos del tema
  ///
  /// In es, this message translates to:
  /// **'Escala del tema'**
  String get typeScale;

  /// Frase que permite comparar la apariencia de cada estilo
  ///
  /// In es, this message translates to:
  /// **'La rápida inspección del vehículo'**
  String get typeSample;

  /// Encabezado de las muestras de pesos reales de la fuente
  ///
  /// In es, this message translates to:
  /// **'Pesos de Inter (negrita real)'**
  String get fontWeights;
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
