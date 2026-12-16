import 'package:flutter/material.dart';

/// Tokens centralizados de movimiento para ClaimAR.
///
/// Ley aplicada: consistencia (Motion Design System). Duraciones y curvas
/// viven aquí para evitar valores arbitrarios repartidos por la UI.
abstract final class AppMotion {
  static const instant = Duration.zero;
  static const micro = Duration(milliseconds: 80);
  static const fast = Duration(milliseconds: 120);
  static const normal = Duration(milliseconds: 200);
  static const medium = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 350);
  static const emphasis = Duration(milliseconds: 450);
  static const shimmer = Duration(milliseconds: 1500);

  static const standard = Curves.easeInOutCubic;
  static const entrance = Curves.easeOutCubic;
  static const exit = Curves.easeInCubic;
  static const emphasized = Curves.easeOutQuart;

  /// Separación para entradas escalonadas (stagger) de pocos elementos.
  static const staggerGap = Duration(milliseconds: 40);

  /// Resuelve una duración respetando el modo de movimiento reducido.
  static Duration resolve(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
