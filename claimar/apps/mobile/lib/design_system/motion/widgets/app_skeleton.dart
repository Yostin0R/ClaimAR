import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../app_motion.dart';

/// Skeleton/loading placeholder que respeta movimiento reducido.
/// - movimiento normal: shimmer compartido (un solo controlador).
/// - movimiento reducido: bloque estático (sin animación).
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = AppRadius.sm,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncController();
  }

  void _syncController() {
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _controller?.dispose();
      _controller = null;
      return;
    }
    _controller ??= AnimationController(vsync: this, duration: AppMotion.shimmer)
      ..repeat();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHigh;
    final highlight = scheme.surfaceContainerLowest;
    final controller = _controller;
    if (controller == null) {
      return _box(base);
    }
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        return _box(
          null,
          gradient: LinearGradient(
            begin: Alignment(-1.5 + 3 * t, 0),
            end: Alignment(-0.5 + 3 * t, 0),
            colors: [base, highlight, base],
            stops: const [0.25, 0.5, 0.75],
          ),
        );
      },
    );
  }

  Widget _box(Color? color, {Gradient? gradient}) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: color,
        gradient: gradient,
        borderRadius: BorderRadius.circular(widget.radius),
      ),
    );
  }
}

/// Skeleton de tarjeta (líneas) para listas/detalle.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key, this.lines = 3, this.showImage = false});

  final int lines;
  final bool showImage;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showImage) ...[
              const AppSkeleton(height: 120, radius: AppRadius.md),
              AppSpacing.gapMd,
            ],
            const AppSkeleton(width: 160, height: 14),
            for (var i = 0; i < lines; i++) ...[
              AppSpacing.gapSm,
              FractionallySizedBox(
                widthFactor: i == lines - 1 ? 0.55 : 1,
                child: const AppSkeleton(height: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Lista de skeletons para estados de carga inicial.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: count,
      separatorBuilder: (_, _) => AppSpacing.gapMd,
      itemBuilder: (_, _) => const SkeletonCard(),
    );
  }
}
