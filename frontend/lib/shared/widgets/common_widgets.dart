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
    final color = s?.color ?? Colors.grey;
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
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: status.color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          status.label,
          style: TextStyle(
            color: status.color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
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
    return Tooltip(
      message: synced ? 'Sincronizado' : 'Pendiente de sincronizar',
      child: Icon(
        synced ? Icons.cloud_done : Icons.cloud_upload_outlined,
        size: 18,
        color: synced ? Colors.green : Colors.orange,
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
    final target = (severity.level - 0.5) / Severity.values.length;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => SizedBox(
        width: size,
        height: size * 0.68,
        child: CustomPaint(
          painter: _GaugePainter(value),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  severity.label.toUpperCase(),
                  style: TextStyle(
                    color: severity.color,
                    fontWeight: FontWeight.w800,
                    fontSize: size * 0.1,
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
  _GaugePainter(this.value);

  final double value;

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
        ..color = Severity.values[i].color;
      final start = pi + i * pi / segments + gap / 2;
      canvas.drawArc(rect, start, pi / segments - gap, false, paint);
    }
    final angle = pi + value * pi;
    final needleLen = radius - stroke;
    final tip = center + Offset(cos(angle), sin(angle)) * needleLen;
    final needle = Paint()
      ..color = Colors.black87
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, tip, needle);
    canvas.drawCircle(center, 6, Paint()..color = Colors.black87);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value;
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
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
              color: taken ? Colors.white : scheme.onSurfaceVariant,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              angle.label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: taken ? Colors.white : scheme.onSurfaceVariant,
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

/// Mapa simulado (placeholder hasta integrar google_maps_flutter).
class AccidentMap extends StatelessWidget {
  const AccidentMap({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.address,
    this.height = 170,
  });

  final double latitude;
  final double longitude;
  final String address;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _MapPainter()),
            const Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 28),
                child: Icon(Icons.location_on, color: Colors.red, size: 44),
              ),
            ),
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$address\n${formatCoords(latitude, longitude)}',
                  style: const TextStyle(fontSize: 11, color: Colors.black87),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFE8EEF2),
    );
    final block = Paint()..color = const Color(0xFFD6E4D3);
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 10;
    final minor = Paint()
      ..color = Colors.white
      ..strokeWidth = 4;
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.05,
        size.height * 0.08,
        size.width * 0.3,
        size.height * 0.3,
      ),
      block,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.62,
        size.height * 0.55,
        size.width * 0.32,
        size.height * 0.35,
      ),
      block,
    );
    for (var x = 0.0; x < size.width; x += 46) {
      canvas.drawLine(Offset(x, 0), Offset(x + 30, size.height), minor);
    }
    canvas.drawLine(
      Offset(0, size.height * 0.45),
      Offset(size.width, size.height * 0.5),
      road,
    );
    canvas.drawLine(
      Offset(size.width * 0.55, 0),
      Offset(size.width * 0.45, size.height),
      road,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Etiqueta de la sugerencia de cobertura.
class CoverageBadge extends StatelessWidget {
  const CoverageBadge({super.key, required this.coverage});

  final CoverageSuggestion coverage;

  @override
  Widget build(BuildContext context) {
    final color = coverage.color;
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
          Text(
            coverage.label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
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
                Icon(cov.icon, color: cov.color, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sugerencia de la IA', style: text.bodySmall),
                      Text(
                        cov.label,
                        style: text.titleMedium?.copyWith(
                          color: cov.color,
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
                            ? Colors.green
                            : Colors.deepPurple,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${review.inspectorName} '
                          '${review.confirmed ? 'confirmó' : 'rectificó'} el análisis',
                          style: const TextStyle(fontWeight: FontWeight.w600),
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
