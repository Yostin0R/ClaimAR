import 'package:flutter/material.dart';

/// Idiomas de ClaimAR, con el español primero: si el teléfono está en un
/// idioma que la app no tiene, Flutter usa el primero de esta lista.
const idiomasApp = [Locale('es'), Locale('en')];

/// Idioma elegido en el selector de la pantalla de inicio de sesión.
/// `null` = "Idioma del teléfono": sigue el idioma de Android (o el idioma
/// por app de Android 13+, ver res/xml/locales_config.xml).
final idiomaApp = ValueNotifier<Locale?>(null);
