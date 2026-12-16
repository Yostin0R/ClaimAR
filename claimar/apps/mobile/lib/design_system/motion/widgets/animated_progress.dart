import 'package:flutter/material.dart';

import '../app_motion.dart';

/// Barra de progreso animada para subidas/etapas con valor conocido.
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.backgroundColor,
    this.color,
  });

  final double value;
  final double height;
  final Color? backgroundColor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1)),
      duration: AppMotion.medium,
      curve: AppMotion.standard,
      builder: (context, v, _) => SizedBox(
        height: height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: LinearProgressIndicator(
            value: v,
            minHeight: height,
            color: color ?? scheme.primary,
            backgroundColor: backgroundColor ?? scheme.primaryContainer,
          ),
        ),
      ),
    );
  }
}
