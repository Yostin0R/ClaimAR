import 'package:flutter/widgets.dart';

/// Idioma de respaldo: el español de Ecuador es el idioma base de ClaimAR.
const idiomaBase = Locale('es');

/// Elige el idioma de la app según el del teléfono.
///
/// Si el teléfono pide un idioma que no está traducido (por ejemplo francés),
/// se usa el español y no el primero de la lista generada, que es el inglés.
Locale resolverIdioma(Locale? pedido, Iterable<Locale> soportados) {
  for (final idioma in soportados) {
    if (idioma.languageCode == pedido?.languageCode) return idioma;
  }
  return idiomaBase;
}
