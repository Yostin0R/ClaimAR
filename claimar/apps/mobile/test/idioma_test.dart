import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:claimar/l10n/app_localizations.dart';
import 'package:claimar/l10n/idioma.dart';

void main() {
  const soportados = AppLocalizations.supportedLocales;

  test('teléfono en inglés usa inglés', () {
    expect(
      resolverIdioma(const Locale('en', 'US'), soportados),
      const Locale('en'),
    );
  });

  test('teléfono en español de Ecuador usa español', () {
    expect(
      resolverIdioma(const Locale('es', 'EC'), soportados),
      const Locale('es'),
    );
  });

  test('idioma sin traducir cae al español, no al inglés', () {
    expect(resolverIdioma(const Locale('fr'), soportados), idiomaBase);
    expect(resolverIdioma(null, soportados), idiomaBase);
  });
}
