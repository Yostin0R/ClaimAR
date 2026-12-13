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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// Nombre de la app bajo el logotipo; es una marca y no se traduce.
  ///
  /// In es, this message translates to:
  /// **'ClaimAR'**
  String get appNombre;

  /// semanticLabel del logotipo para el lector de pantalla.
  ///
  /// In es, this message translates to:
  /// **'Logotipo de ClaimAR'**
  String get logoSemantica;

  /// Lema bajo el nombre de la app en la pantalla de inicio de sesión.
  ///
  /// In es, this message translates to:
  /// **'Inspección pericial aumentada'**
  String get loginSubtitulo;

  /// Segmento para entrar como dueño de la póliza.
  ///
  /// In es, this message translates to:
  /// **'Asegurado'**
  String get loginPerfilAsegurado;

  /// Segmento para entrar como perito, inspector u otro rol interno.
  ///
  /// In es, this message translates to:
  /// **'Peritos'**
  String get loginPerfilPeritos;

  /// Etiqueta del campo de correo.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get loginCorreo;

  /// Error del campo de correo cuando está vacío.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo'**
  String get loginCorreoVacio;

  /// Error del campo de correo cuando no tiene @.
  ///
  /// In es, this message translates to:
  /// **'Correo no válido'**
  String get loginCorreoInvalido;

  /// Etiqueta del campo de contraseña.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get loginContrasena;

  /// tooltip del botón del ojo cuando la contraseña está oculta.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get loginMostrarContrasena;

  /// tooltip del botón del ojo cuando la contraseña está visible.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get loginOcultarContrasena;

  /// Error de la contraseña cuando tiene menos de 6 caracteres.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 6 caracteres'**
  String get loginContrasenaCorta;

  /// Casilla para mantener la sesión abierta.
  ///
  /// In es, this message translates to:
  /// **'Recordar sesión'**
  String get loginRecordar;

  /// Botón principal del formulario.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get loginIniciar;

  /// Aviso (SnackBar) cuando el correo o la contraseña no coinciden.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos'**
  String get loginErrorCredenciales;

  /// Intentos de contraseña que quedan después de un error; con 0 se bloquea el botón Iniciar sesión.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{No te quedan intentos. Ingresa con tu huella.} =1{Te queda 1 intento.} other{Te quedan {count} intentos.}}'**
  String loginIntentosRestantes(int count);

  /// Separador en mayúsculas entre el formulario y la biometría.
  ///
  /// In es, this message translates to:
  /// **'O AUTENTICACIÓN RÁPIDA'**
  String get loginSeparadorRapido;

  /// Título de la tarjeta de ingreso biométrico.
  ///
  /// In es, this message translates to:
  /// **'Huella / Face ID'**
  String get loginBiometriaTitulo;

  /// Subtítulo de la tarjeta de ingreso biométrico.
  ///
  /// In es, this message translates to:
  /// **'Autenticación biométrica local'**
  String get loginBiometriaSubtitulo;

  /// Botón de la tarjeta biométrica.
  ///
  /// In es, this message translates to:
  /// **'Ingresar'**
  String get loginIngresar;

  /// Título del bloque naranja de emergencia (solo asegurado).
  ///
  /// In es, this message translates to:
  /// **'¿Emergencia en carretera?'**
  String get loginEmergenciaTitulo;

  /// Subtítulo del bloque de emergencia.
  ///
  /// In es, this message translates to:
  /// **'Asistencia 24/7 sin iniciar sesión'**
  String get loginEmergenciaSubtitulo;

  /// semanticLabel del ícono SOS del bloque de emergencia.
  ///
  /// In es, this message translates to:
  /// **'Llamar a asistencia 24/7'**
  String get loginEmergenciaSemantica;

  /// Título del diálogo de emergencia.
  ///
  /// In es, this message translates to:
  /// **'Asistencia 24/7'**
  String get loginAsistenciaTitulo;

  /// Texto del diálogo de emergencia; 911 es el número de emergencias de Ecuador.
  ///
  /// In es, this message translates to:
  /// **'Simulado: se llamaría a la línea de asistencia vial de la aseguradora. Si hay heridos, llama primero al 911.'**
  String get loginAsistenciaTexto;

  /// Botón que cierra el diálogo de emergencia.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get loginEntendido;

  /// Título de la tarjeta con las cuentas de demostración del perfil elegido.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin usuarios de prueba} =1{1 usuario de prueba} other{{count} usuarios de prueba}} (contraseña: {password})'**
  String loginUsuariosPrueba(int count, String password);

  /// Pie de la pantalla; LOPDP es el nombre de una ley ecuatoriana y no se traduce.
  ///
  /// In es, this message translates to:
  /// **'Proyecto Integrador UIDE · Cumple la Ley Orgánica de Protección de Datos Personales (LOPDP, Ecuador).'**
  String get loginPie;

  /// Fecha del día en formato largo del idioma activo, bajo el pie.
  ///
  /// In es, this message translates to:
  /// **'Hoy es {fecha}'**
  String loginFechaHoy(DateTime fecha);

  /// Rol: dueño de la póliza.
  ///
  /// In es, this message translates to:
  /// **'Asegurado'**
  String get rolAsegurado;

  /// Rol: perito que inspecciona el vehículo.
  ///
  /// In es, this message translates to:
  /// **'Inspector'**
  String get rolInspector;

  /// Rol: quien calcula el monto del siniestro.
  ///
  /// In es, this message translates to:
  /// **'Ajustador'**
  String get rolAjustador;

  /// Rol: supervisa a inspectores y ajustadores.
  ///
  /// In es, this message translates to:
  /// **'Supervisor'**
  String get rolSupervisor;

  /// Rol: administra la plataforma.
  ///
  /// In es, this message translates to:
  /// **'Administrador'**
  String get rolAdmin;

  /// tooltip del botón de idioma en la esquina de la pantalla.
  ///
  /// In es, this message translates to:
  /// **'Cambiar idioma'**
  String get idiomaTooltip;

  /// Opción que sigue el idioma configurado en el teléfono.
  ///
  /// In es, this message translates to:
  /// **'Idioma del teléfono'**
  String get idiomaTelefono;

  /// Nombre del idioma español; se deja en su propio idioma.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get idiomaEspanol;

  /// Nombre del idioma inglés; se deja en su propio idioma.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get idiomaIngles;

  /// Botón de texto que abre la pantalla de muestra tipográfica.
  ///
  /// In es, this message translates to:
  /// **'Muestra tipográfica'**
  String get muestraEnlace;

  /// Título de la pantalla que muestra la fuente en cada peso y estilo.
  ///
  /// In es, this message translates to:
  /// **'Muestra tipográfica'**
  String get muestraTitulo;

  /// Frase de ejemplo escrita con cada peso de la fuente.
  ///
  /// In es, this message translates to:
  /// **'Inter {peso} · Asegurado reporta un siniestro'**
  String muestraPeso(int peso);

  /// Título de sección: estilos de textTheme.
  ///
  /// In es, this message translates to:
  /// **'Estilos del tema'**
  String get muestraEstilos;

  /// Título de sección: un renglón por cada archivo de fuente.
  ///
  /// In es, this message translates to:
  /// **'Pesos empaquetados'**
  String get muestraPesos;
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
