import 'package:flutter/material.dart';

import '../design_system/theme/tema_app.dart';
import '../app/router/app_router.dart';
import '../l10n/app_localizations.dart';
import '../l10n/idioma.dart';

/// Widget raíz de ClaimAR.
///
/// Lee `modoTema` (ValueNotifier) para reconstruir solo el `MaterialApp`
/// cuando el usuario cambia el tema desde Perfil, sin perder la navegación.
class ClaimArApp extends StatelessWidget {
  const ClaimArApp({super.key});

  @override
  Widget build(BuildContext context) {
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
        initialRoute: Routes.splash,
        onGenerateRoute: generarRuta,
      ),
    );
  }
}
