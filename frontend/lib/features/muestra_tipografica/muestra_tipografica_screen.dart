import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import '../../tema/tema_app.dart';

/// Muestra tipográfica: comprueba que la fuente empaquetada (Inter) se usa
/// en cada peso del pubspec.yaml y en cada estilo del tema. Si un peso
/// faltara, Flutter lo simularía engrosando el 400 ("negrita falsa") y aquí
/// se notaría: el 600, el 700 y el 800 se verían iguales.
class MuestraTipograficaScreen extends StatelessWidget {
  const MuestraTipograficaScreen({super.key});

  static const _pesos = [
    FontWeight.w400,
    FontWeight.w500,
    FontWeight.w600,
    FontWeight.w700,
    FontWeight.w800,
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final estilos = <String, TextStyle?>{
      'headlineSmall': text.headlineSmall,
      'titleLarge': text.titleLarge,
      'titleMedium': text.titleMedium,
      'titleSmall': text.titleSmall,
      'bodyLarge': text.bodyLarge,
      'bodyMedium': text.bodyMedium,
      'bodySmall': text.bodySmall,
      'labelLarge': text.labelLarge,
      'labelSmall': text.labelSmall,
    };
    return Scaffold(
      appBar: AppBar(title: Text(t.muestraTitulo)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(t.muestraPesos, style: text.titleMedium),
            AppSpacing.gapSm,
            for (final peso in _pesos)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  t.muestraPeso(peso.value),
                  style: text.bodyLarge?.copyWith(fontWeight: peso),
                ),
              ),
            AppSpacing.gapLg,
            Text(t.muestraEstilos, style: text.titleMedium),
            AppSpacing.gapSm,
            for (final e in estilos.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  '${e.key} · ${e.value?.fontFamily ?? familiaMarca} '
                  '${e.value?.fontWeight?.value ?? 400}',
                  style: e.value,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
