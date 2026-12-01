import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app.dart';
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
        locale: const Locale('es', 'EC'),
        supportedLocales: const [Locale('es', 'EC'), Locale('es')],
        localizationsDelegates: const [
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
