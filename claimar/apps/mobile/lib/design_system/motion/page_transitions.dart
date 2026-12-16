import 'package:flutter/material.dart';

import 'app_motion.dart';

/// Transición de página coherente (fade + slide suave) que respeta
/// movimiento reducido.
class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog = false,
  }) : super(
          transitionDuration: AppMotion.slow,
          reverseTransitionDuration: AppMotion.medium,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (MediaQuery.disableAnimationsOf(context)) return child;
            final curved = CurvedAnimation(
              parent: animation,
              curve: AppMotion.entrance,
              reverseCurve: AppMotion.exit,
            );
            final offset = Tween<Offset>(
              begin: fullscreenDialog
                  ? const Offset(0, 0.06)
                  : const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(curved);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(position: offset, child: child),
            );
          },
        );

  final WidgetBuilder builder;
}
