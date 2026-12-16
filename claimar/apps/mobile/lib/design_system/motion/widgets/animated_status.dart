import 'package:flutter/material.dart';

import '../app_motion.dart';

/// Cambio de estado con transición suave (crossfade), sin reconstruir layout.
class AnimatedStatus extends StatelessWidget {
  const AnimatedStatus({
    super.key,
    required this.child,
    this.duration = AppMotion.normal,
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final d = AppMotion.resolve(context, duration);
    return AnimatedSwitcher(
      duration: d,
      switchInCurve: AppMotion.entrance,
      switchOutCurve: AppMotion.exit,
      child: child,
    );
  }
}
