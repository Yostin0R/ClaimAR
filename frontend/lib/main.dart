import 'package:flutter/material.dart';

import 'app.dart';
import 'l10n/app_localizations.dart';
import 'l10n/idioma.dart';
import 'tema/tema_app.dart';

void main() {
  runApp(const ClaimArApp());
}

class ClaimArApp extends StatelessWidget {
  const ClaimArApp({super.key});

  @override
  Widget build(BuildContext context) {
    // El selector de Perfil cambia `modoTema` (Sistema, Claro u Oscuro) y
    // solo se reconstruye el MaterialApp: la navegación y lo que estaba en
    // pantalla se conservan.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: modoTema,
      builder: (context, modo, _) => MaterialApp(
        title: 'ClaimAR',
        debugShowCheckedModeBanner: false,
        theme: temaClaro,
        darkTheme: temaOscuro,
        themeMode: modo,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        localeResolutionCallback: resolverIdioma,
        initialRoute: Routes.login,
        onGenerateRoute: generarRuta,
      ),
    );
  }
}
