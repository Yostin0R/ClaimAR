import 'package:flutter/material.dart';

/// Preferencias de movimiento derivadas del sistema/plataforma.
abstract final class MotionPreferences {
  static bool reduceMotionOf(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context);
  }

  static T when<T>(
    BuildContext context, {
    required T reduced,
    required T normal,
  }) {
    return reduceMotionOf(context) ? reduced : normal;
  }
}
