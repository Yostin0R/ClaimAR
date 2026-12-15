import 'package:flutter/material.dart';

import '../../design_system/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';

/// Muestra la escala del tema y los pesos de la fuente del cliente.
///
/// Sirve para comprobar que cada peso (400/500/600/700/800) es real y no una
/// negrita simulada por el sistema. Solo se usa en defensa y desarrollo.
class MuestraTipograficaScreen extends StatelessWidget {
  const MuestraTipograficaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muestra = l10n.typeSample;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.typographySample)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(l10n.typeScale, style: text.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          _Estilo(etiqueta: 'headlineSmall', estilo: text.headlineSmall, texto: muestra),
          _Estilo(etiqueta: 'titleLarge', estilo: text.titleLarge, texto: muestra),
          _Estilo(etiqueta: 'titleMedium', estilo: text.titleMedium, texto: muestra),
          _Estilo(etiqueta: 'titleSmall', estilo: text.titleSmall, texto: muestra),
          _Estilo(etiqueta: 'bodyLarge', estilo: text.bodyLarge, texto: muestra),
          _Estilo(etiqueta: 'bodyMedium', estilo: text.bodyMedium, texto: muestra),
          _Estilo(etiqueta: 'bodySmall', estilo: text.bodySmall, texto: muestra),
          _Estilo(etiqueta: 'labelLarge', estilo: text.labelLarge, texto: muestra),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.fontWeights, style: text.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          _Peso(etiqueta: 'w400 · Regular', peso: FontWeight.w400, base: text.bodyLarge, texto: muestra),
          _Peso(etiqueta: 'w500 · Medium', peso: FontWeight.w500, base: text.bodyLarge, texto: muestra),
          _Peso(etiqueta: 'w600 · SemiBold', peso: FontWeight.w600, base: text.bodyLarge, texto: muestra),
          _Peso(etiqueta: 'w700 · Bold', peso: FontWeight.w700, base: text.bodyLarge, texto: muestra),
          _Peso(etiqueta: 'w800 · ExtraBold', peso: FontWeight.w800, base: text.bodyLarge, texto: muestra),
        ],
      ),
    );
  }
}

class _Estilo extends StatelessWidget {
  const _Estilo({
    required this.etiqueta,
    required this.estilo,
    required this.texto,
  });

  final String etiqueta;
  final TextStyle? estilo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta, style: text.labelSmall),
          Text(texto, style: estilo),
        ],
      ),
    );
  }
}

class _Peso extends StatelessWidget {
  const _Peso({
    required this.etiqueta,
    required this.peso,
    required this.base,
    required this.texto,
  });

  final String etiqueta;
  final FontWeight peso;
  final TextStyle? base;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta, style: text.labelSmall),
          Text(texto, style: base?.copyWith(fontWeight: peso)),
        ],
      ),
    );
  }
}
