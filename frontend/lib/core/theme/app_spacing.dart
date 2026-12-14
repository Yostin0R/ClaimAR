import 'package:flutter/widgets.dart';

/// Escala de espaciado y radios de ClaimAR.
///
/// Ley aplicada: Semejanza (Gestalt). Todo espacio sale de la misma escala,
/// así el ojo agrupa por proximidad y no por accidentes de 13 o 18 píxeles.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const huge = 48.0;

  /// Padding horizontal de pantalla: 16 compacto, 24 desde tablet.
  static const screen = EdgeInsets.symmetric(horizontal: lg);
  static const screenWide = EdgeInsets.symmetric(horizontal: xl);
  static const card = EdgeInsets.all(lg);
  static const gapXs = SizedBox(height: xs);
  static const gapSm = SizedBox(height: sm);
  static const gapMd = SizedBox(height: md);
  static const gapLg = SizedBox(height: lg);
  static const gapXl = SizedBox(height: xl);
  static const gapColumn = SizedBox(height: md);
}

abstract final class AppRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const pill = 999.0;

  static const smAll = BorderRadius.all(Radius.circular(sm));
  static const mdAll = BorderRadius.all(Radius.circular(md));
  static const lgAll = BorderRadius.all(Radius.circular(lg));
  static const pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Área táctil mínima.
///
/// Ley aplicada: Fitts. Ningún control accionable baja de 48dp aunque su
/// dibujo sea menor (el hit area se logra con padding, no con el ícono).
abstract final class AppTouch {
  static const min = 48.0;
}

/// Tamaños fijos de elementos de marca.
///
/// Ley aplicada: Jakob. El logotipo conserva el mismo tamaño en cada acceso,
/// como en el resto de apps que el usuario ya conoce.
abstract final class AppSizes {
  static const logo = 56.0;
}
