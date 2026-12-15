import 'dart:math';

import 'package:flutter/material.dart';

import '../../design_system/theme/tema_app.dart';
import '../../design_system/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';

/// Componentes del sistema de diseño de Stitch reutilizados por varias
/// pantallas (marca, anillo de confianza, métricas y progreso por pasos).

/// Marca de ClaimAR: escudo sobre cuadrado marino.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.colores.primary,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(
        Icons.shield_outlined,
        color: context.colores.secondaryContainer,
        size: size * 0.55,
      ),
    );
  }
}

/// Título "ClaimAR" con el sufijo AR en naranja (cabecera de Stitch).
class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key, this.subtitle});

  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: 'Claim',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            children: [
              TextSpan(
                text: 'AR',
                style: text.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: context.estados.emergencia,
                ),
              ),
            ],
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle!.toUpperCase(),
            style: text.labelSmall?.copyWith(
              color: context.colores.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// Anillo de confianza de la IA (Stitch: "87.4 % Confianza").
///
/// Ley aplicada: Prägnanz. Un solo número grande dentro de una forma simple
/// comunica la certeza del análisis de un vistazo.
class ConfidenceRing extends StatelessWidget {
  const ConfidenceRing({
    super.key,
    required this.value,
    required this.color,
    this.size = 96,
    this.caption = 'Confianza',
  });

  final double value;
  final Color color;
  final double size;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1)),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(v, color, context.colores.outlineVariant),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  percent(v),
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: context.colores.primary,
                  ),
                ),
                Text(
                  caption,
                  style: text.labelSmall?.copyWith(
                    color: context.colores.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, this.pista);

  final double value;
  final Color color;
  final Color pista;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.1;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = pista;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect, 0, 2 * pi, false, track);
    canvas.drawArc(rect, -pi / 2, 2 * pi * value, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.pista != pista;
}

/// Tarjeta de métrica pequeña (Stitch: "Por validar 3", "SEVERIDAD IA").
///
/// Ley aplicada: Chunking. Cada dato vive en su propio bloque con etiqueta
/// corta arriba y valor grande abajo.
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.icon,
    this.caption,
  });

  final String label;
  final String value;
  final Color color;
  final IconData? icon;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: color),
                const SizedBox(width: AppSpacing.xs),
              ],
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall?.copyWith(color: color),
                ),
              ),
            ],
          ),
          AppSpacing.gapXs,
          Text(
            value,
            style: text.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (caption != null)
            Text(
              caption!,
              style: text.bodySmall?.copyWith(
                color: context.colores.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// Barra de progreso por pasos con etiquetas (Stitch: "Paso 3 de 4").
///
/// Ley aplicada: Goal-gradient. Ver cuánto falta motiva a terminar el
/// reporte; los pasos hechos quedan en verde.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.steps, required this.current});

  final List<String> steps;

  /// Índice del paso en curso (0..steps.length). Igual a la longitud = todo hecho.
  final int current;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.pillAll,
                    color: i < current
                        ? context.estados.rellenoLeve
                        : i == current
                        ? context.colores.secondary
                        : context.colores.outlineVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
        AppSpacing.gapXs,
        Row(
          children: [
            for (var i = 0; i < steps.length; i++)
              Expanded(
                child: Text(
                  steps[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: text.labelSmall?.copyWith(
                    color: i < current
                        ? context.estados.exito
                        : i == current
                        ? context.colores.secondary
                        : context.colores.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
