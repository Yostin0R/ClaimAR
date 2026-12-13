import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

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
    // El selector de idioma del login cambia `idiomaApp` de la misma forma.
    return ListenableBuilder(
      listenable: Listenable.merge([modoTema, idiomaApp]),
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appNombre,
        debugShowCheckedModeBanner: false,
        theme: temaClaro,
        darkTheme: temaOscuro,
        themeMode: modoTema.value,
        // null = idioma del teléfono.
        locale: idiomaApp.value,
        // Español primero: es el idioma por defecto si el del teléfono no
        // está soportado.
        supportedLocales: idiomasApp,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialRoute: Routes.login,
        onGenerateRoute: generarRuta,
      ),
    );
  }
}
