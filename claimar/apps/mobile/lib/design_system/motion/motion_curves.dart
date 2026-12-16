import 'app_motion.dart';

/// Curvas con nombre semántico para evitar usar Curves ad-hoc en pantallas.
abstract final class MotionCurves {
  static const standard = AppMotion.standard;
  static const entrance = AppMotion.entrance;
  static const exit = AppMotion.exit;
  static const emphasized = AppMotion.emphasized;
}
