import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/constants/enums.dart';
import '../../core/utils/formatters.dart';
import '../models/models.dart';

/// Etiqueta de color para la severidad IA.
class SeverityBadge extends StatelessWidget {
  const SeverityBadge({super.key, required this.severity, this.confidence});

  final Severity? severity;
  final double? confidence;

  @override
  Widget build(BuildContext context) {
    final s = severity;
    final scheme = Theme.of(context).colorScheme;
    final color = s?.colorFor(scheme) ?? scheme.onSurfaceVariant;
    final labelStyle = Theme.of(context).textTheme.labelSmall;
    final text = s == null
        ? 'Sin análisis'
        : confidence == null
        ? s.label
        : '${s.label} · ${percent(confidence!)}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, size: 13, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: labelStyle?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Indicador de estado del caso.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final CaseStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = status.colorFor(scheme);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            status.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

/// Icono de estado de sincronización.
class SyncIcon extends StatelessWidget {
  const SyncIcon({super.key, required this.synced});

  final bool synced;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: synced ? 'Sincronizado' : 'Pendiente de sincronizar',
      child: Icon(
        synced ? Icons.cloud_done : Icons.cloud_upload_outlined,
        size: 18,
        color: synced ? scheme.tertiary : scheme.secondary,
      ),
    );
  }
}

/// Gauge semicircular de severidad (4 segmentos) con aguja animada.
class SeverityGauge extends StatelessWidget {
  const SeverityGauge({
    super.key,
    required this.severity,
    required this.confidence,
    this.size = 180,
  });

  final Severity severity;
  final double confidence;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final target = (severity.level - 0.5) / Severity.values.length;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => SizedBox(
        width: size,
        height: size * 0.68,
        child: CustomPaint(
          painter: _GaugePainter(value, [
            for (final item in Severity.values) item.colorFor(scheme),
          ], scheme.onSurface),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  severity.label.toUpperCase(),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: severity.colorFor(scheme),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Confianza ${percent(confidence)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.value, this.colors, this.needleColor);

  final double value;
  final List<Color> colors;
  final Color needleColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.09;
    final center = Offset(size.width / 2, size.width / 2);
    final radius = size.width / 2 - stroke / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const segments = 4;
    const gap = 0.04;
    for (var i = 0; i < segments; i++) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt
        ..color = colors[i];
      final start = pi + i * pi / segments + gap / 2;
      canvas.drawArc(rect, start, pi / segments - gap, false, paint);
    }
    final angle = pi + value * pi;
    final needleLen = radius - stroke;
    final tip = center + Offset(cos(angle), sin(angle)) * needleLen;
    final needle = Paint()
      ..color = needleColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, tip, needle);
    canvas.drawCircle(center, 6, Paint()..color = needleColor);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.value != value ||
      old.needleColor != needleColor ||
      old.colors != colors;
}

/// Miniatura simulada de una foto (sin cámara real todavía).
class PhotoThumb extends StatelessWidget {
  const PhotoThumb({super.key, required this.angle, this.photo, this.onTap});

  final PhotoAngle angle;
  final CasePhoto? photo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final taken = photo != null;
    final image = photo?.image;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: image != null
          ? Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: scheme.surfaceContainerHighest,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(image, fit: BoxFit.cover, gaplessPlayback: true),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      color: scheme.inverseSurface.withValues(alpha: 0.8),
                      child: Text(
                        angle.label,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: scheme.onInverseSurface),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: taken
                    ? LinearGradient(
                        colors: [scheme.primary, scheme.tertiary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: taken ? null : scheme.surfaceContainerHighest,
              ),
              padding: const EdgeInsets.all(4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    taken ? Icons.photo_camera : Icons.add_a_photo_outlined,
                    color: taken ? scheme.onPrimary : scheme.onSurfaceVariant,
                    size: 22,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    angle.label,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: taken ? scheme.onPrimary : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Título de sección.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Etiqueta de la sugerencia de cobertura.
class CoverageBadge extends StatelessWidget {
  const CoverageBadge({super.key, required this.coverage});

  final CoverageSuggestion coverage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = coverage.colorFor(scheme);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(coverage.icon, size: 13, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              coverage.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta con la sugerencia de cobertura de la IA y, si existe,
/// la decisión del inspector.
class CoverageCard extends StatelessWidget {
  const CoverageCard({super.key, required this.item, this.preliminary = false});

  final ClaimCase item;

  /// Texto para el asegurado: resultado preliminar.
  final bool preliminary;

  @override
  Widget build(BuildContext context) {
    final cov = item.coverageIa;
    final review = item.review;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    if (cov == null) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.policy_outlined),
          title: Text('Cobertura sin analizar'),
          subtitle: Text('Se calcula junto con el análisis IA.'),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(cov.icon, color: cov.colorFor(scheme), size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sugerencia de la IA', style: text.bodySmall),
                      Text(
                        cov.label,
                        style: text.titleMedium?.copyWith(
                          color: cov.colorFor(scheme),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (item.coverageReason != null) ...[
              const SizedBox(height: 8),
              Text(item.coverageReason!),
            ],
            const Divider(height: 24),
            if (review == null)
              Row(
                children: [
                  const Icon(Icons.hourglass_top, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      preliminary
                          ? 'Resultado preliminar. Un inspector revisará tu reclamo '
                                'y confirmará o corregirá este análisis.'
                          : 'Pendiente de revisión por un inspector.',
                      style: text.bodySmall,
                    ),
                  ),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        review.confirmed ? Icons.check_circle : Icons.edit_note,
                        color: review.confirmed
                            ? scheme.tertiary
                            : scheme.secondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${review.inspectorName} '
                          '${review.confirmed ? 'confirmó' : 'rectificó'} el análisis',
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      SeverityBadge(severity: review.severity),
                      CoverageBadge(coverage: review.coverage),
                      if (review.requiresVisit)
                        const Chip(
                          visualDensity: VisualDensity.compact,
                          avatar: Icon(Icons.directions_car, size: 16),
                          label: Text('Visita presencial'),
                        ),
                    ],
                  ),
                  if (review.notes.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('"${review.notes}"'),
                  ],
                  Text(formatDateTime(review.date), style: text.bodySmall),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
