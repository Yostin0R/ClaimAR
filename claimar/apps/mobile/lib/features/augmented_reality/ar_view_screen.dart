import 'package:flutter/material.dart';

import '../../design_system/theme/tema_app.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/formatters.dart';
import '../../shared/models/mock_repository.dart';
import '../../shared/models/models.dart';
import '../../design_system/motion/app_motion.dart';

/// Vista AR simulada: vehículo (vista superior) con las partes coloreadas
/// según la severidad. Toca una parte para ver su información.
/// Se reemplazará por ARCore cuando se integre el plugin nativo.
class ArViewScreen extends StatefulWidget {
  const ArViewScreen({super.key, required this.caseId});

  final String caseId;

  @override
  State<ArViewScreen> createState() => _ArViewScreenState();
}

class _ArViewScreenState extends State<ArViewScreen>
    with SingleTickerProviderStateMixin {
  late final ClaimCase _case = MockRepository.instance.caseById(widget.caseId)!;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppMotion.shimmer,
  )..repeat(reverse: true);
  VehiclePart? _selected;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _pulse.stop();
      _pulse.value = 0.0;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Damage? _damageFor(VehiclePart p) {
    for (final d in _case.damages) {
      if (d.part == p) return d;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colores.onPrimaryContainer,
      appBar: AppBar(
        backgroundColor: ColoresVisor.transparente,
        foregroundColor: ColoresVisor.texto,
        title: Text('AR · ${_case.vehicle.plate}'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(
                    Icons.view_in_ar,
                    color: ColoresVisor.textoSuave,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Vista simulada. Toca una parte para ver el daño.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: ColoresVisor.textoSuave),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = constraints.biggest;
                  final rects = carPartRects(size);
                  return GestureDetector(
                    onTapUp: (details) {
                      VehiclePart? hit;
                      rects.forEach((part, r) {
                        if (r.inflate(4).contains(details.localPosition)) {
                          hit = part;
                        }
                      });
                      setState(() => _selected = hit);
                    },
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (context, _) => CustomPaint(
                        size: size,
                        painter: _CarPainter(
                          rects: rects,
                          severityOf: (p) => _damageFor(p)?.severity,
                          estados: context.estados,
                          carroceria: context.colores.outline,
                          techo: context.colores.onSurfaceVariant,
                          selected: _selected,
                          pulse: _pulse.value,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            _legend(),
            _infoPanel(context),
          ],
        ),
      ),
    );
  }

  Widget _legend() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Wrap(
      spacing: 12,
      alignment: WrapAlignment.center,
      children: [
        for (final s in Severity.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.square, size: 12, color: context.estados.relleno(s)),
              const SizedBox(width: 4),
              Text(
                s.label,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: ColoresVisor.textoSuave),
              ),
            ],
          ),
      ],
    ),
  );

  Widget _infoPanel(BuildContext context) {
    final p = _selected;
    final d = p == null ? null : _damageFor(p);
    return AnimatedContainer(
      duration: AppMotion.resolve(context, AppMotion.normal),
      curve: AppMotion.standard,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: p == null
          ? Text(
              '${_case.damages.length} parte(s) con daño detectado. '
              'Toca una zona del vehículo.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  p.label,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                if (d == null)
                  const Text('Sin daño detectado en esta parte.')
                else ...[
                  Text(
                    'Severidad: ${d.severity.label} · '
                    'confianza ${percent(d.confidence)}',
                    style: TextStyle(
                      color: context.estados.severidad(d.severity),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(d.description),
                ],
              ],
            ),
    );
  }
}

/// Rectángulos de cada parte (vista superior, frente hacia arriba).
Map<VehiclePart, Rect> carPartRects(Size size) {
  final bw = size.width * 0.46;
  final bh = size.height * 0.86;
  final l = (size.width - bw) / 2;
  final t = (size.height - bh) / 2;
  final side = bw * 0.2;
  return {
    VehiclePart.paragolpesDelantero: Rect.fromLTWH(l, t, bw, bh * 0.06),
    VehiclePart.faroDelanteroIzq: Rect.fromLTWH(
      l,
      t + bh * 0.065,
      side,
      bh * 0.05,
    ),
    VehiclePart.faroDelanteroDer: Rect.fromLTWH(
      l + bw - side,
      t + bh * 0.065,
      side,
      bh * 0.05,
    ),
    VehiclePart.capo: Rect.fromLTWH(
      l + side + 4,
      t + bh * 0.065,
      bw - 2 * side - 8,
      bh * 0.2,
    ),
    VehiclePart.puertaDelanteraIzq: Rect.fromLTWH(
      l,
      t + bh * 0.3,
      side,
      bh * 0.2,
    ),
    VehiclePart.puertaDelanteraDer: Rect.fromLTWH(
      l + bw - side,
      t + bh * 0.3,
      side,
      bh * 0.2,
    ),
    VehiclePart.puertaTraseraIzq: Rect.fromLTWH(
      l,
      t + bh * 0.51,
      side,
      bh * 0.2,
    ),
    VehiclePart.puertaTraseraDer: Rect.fromLTWH(
      l + bw - side,
      t + bh * 0.51,
      side,
      bh * 0.2,
    ),
    VehiclePart.paragolpesTrasero: Rect.fromLTWH(
      l,
      t + bh * 0.94,
      bw,
      bh * 0.06,
    ),
  };
}

class _CarPainter extends CustomPainter {
  _CarPainter({
    required this.rects,
    required this.severityOf,
    required this.selected,
    required this.pulse,
    required this.estados,
    required this.carroceria,
    required this.techo,
  });

  final Map<VehiclePart, Rect> rects;
  final Severity? Function(VehiclePart) severityOf;
  final ColoresEstado estados;
  final Color carroceria;
  final Color techo;
  final VehiclePart? selected;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final front = rects[VehiclePart.paragolpesDelantero]!;
    final rear = rects[VehiclePart.paragolpesTrasero]!;
    final body = Rect.fromLTRB(front.left, front.top, front.right, rear.bottom);

    // Carrocería
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, const Radius.circular(28)),
      Paint()..color = carroceria,
    );
    // Techo / parabrisas
    final roof = Rect.fromLTRB(
      body.left + body.width * 0.22,
      body.top + body.height * 0.3,
      body.right - body.width * 0.22,
      body.top + body.height * 0.72,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(roof, const Radius.circular(12)),
      Paint()..color = techo,
    );

    rects.forEach((part, r) {
      final sev = severityOf(part);
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(6));
      if (sev != null) {
        canvas.drawRRect(
          rr,
          Paint()
            ..color = estados
                .relleno(sev)
                .withValues(alpha: 0.45 + 0.4 * pulse),
        );
      }
      canvas.drawRRect(
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = part == selected ? 3 : 1
          ..color = part == selected
              ? ColoresVisor.texto
              : ColoresVisor.textoMedio,
      );
    });
  }

  @override
  bool shouldRepaint(_CarPainter old) =>
      old.pulse != pulse || old.selected != selected;
}
