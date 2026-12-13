// Pantalla de muestra tipográfica para verificar la fuente del cliente.
// Ley aplicada: Prägnanz. Una sola pantalla muestra toda la jerarquía
// tipográfica (5 niveles) para validar pesos y estilos reales.
import 'package:flutter/material.dart';

class TypographySampleScreen extends StatelessWidget {
  const TypographySampleScreen({super.key});

  static const routeName = '/tipografia';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Muestra tipográfica')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Section(
              title: 'Display / Headline',
              children: [
                _StyleRow('headlineSmall', text.headlineSmall!),
              ],
            ),
            const SizedBox(height: 24),
            _Section(
              title: 'Títulos',
              children: [
                _StyleRow('titleLarge', text.titleLarge!),
                _StyleRow('titleMedium', text.titleMedium!),
                _StyleRow('titleSmall', text.titleSmall!),
              ],
            ),
            const SizedBox(height: 24),
            _Section(
              title: 'Cuerpo',
              children: [
                _StyleRow('bodyLarge', text.bodyLarge!),
                _StyleRow('bodyMedium', text.bodyMedium!),
                _StyleRow('bodySmall', text.bodySmall!),
              ],
            ),
            const SizedBox(height: 24),
            _Section(
              title: 'Etiquetas / Labels',
              children: [
                _StyleRow('labelLarge', text.labelLarge!),
                _StyleRow('labelMedium', text.labelMedium!),
                _StyleRow('labelSmall', text.labelSmall!),
              ],
            ),
            const SizedBox(height: 24),
            _Section(
              title: 'Pesos de la fuente (verificar negrita real)',
              children: [
                _WeightRow('Regular (400)', FontWeight.w400),
                _WeightRow('Medium (500)', FontWeight.w500),
                _WeightRow('SemiBold (600)', FontWeight.w600),
                _WeightRow('Bold (700)', FontWeight.w700),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.titleMedium?.copyWith(color: Theme.of(context).colorScheme.primary)),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }
}

class _StyleRow extends StatelessWidget {
  const _StyleRow(this.name, this.style);

  final String name;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(name, style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(
              'The quick brown fox jumps over the lazy dog. 0123456789',
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightRow extends StatelessWidget {
  const _WeightRow(this.name, this.weight);

  final String name;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(name, style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(
              'The quick brown fox jumps over the lazy dog. 0123456789',
              style: text.bodyLarge?.copyWith(fontWeight: weight),
            ),
          ),
        ],
      ),
    );
  }
}
