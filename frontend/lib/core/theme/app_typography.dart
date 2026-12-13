import 'package:flutter/material.dart';

/// Escala tipográfica de ClaimAR sobre la fuente del cliente (Inter).
///
/// Ley aplicada: Jerarquía por Prägnanz. Cinco niveles visibles y nada más:
/// título de pantalla, título de sección, título de tarjeta, cuerpo y metadato.
/// Pesos y tamaños del sistema de diseño de Stitch (Inter). Cada estilo se
/// mezcla (`merge`) sobre el de [base], así conserva la `fontFamily` que pone
/// el constructor de `ThemeData` en tema_app.dart. `letterSpacing: 0` deja el
/// mismo espaciado que antes (los estilos base de Material traen otro).
abstract final class AppTypography {
  static TextTheme textTheme(TextTheme base) {
    return base.copyWith(
      headlineSmall: base.headlineSmall?.merge(
        const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          height: 1.25,
          letterSpacing: -0.3,
        ),
      ),
      titleLarge: base.titleLarge?.merge(
        const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.3,
          letterSpacing: -0.2,
        ),
      ),
      titleMedium: base.titleMedium?.merge(
        const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          height: 1.35,
          letterSpacing: 0,
        ),
      ),
      titleSmall: base.titleSmall?.merge(
        const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.35,
          letterSpacing: 0,
        ),
      ),
      bodyLarge: base.bodyLarge?.merge(
        const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.5,
          letterSpacing: 0,
        ),
      ),
      bodyMedium: base.bodyMedium?.merge(
        const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.45,
          letterSpacing: 0,
        ),
      ),
      bodySmall: base.bodySmall?.merge(
        const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          height: 1.4,
          letterSpacing: 0,
        ),
      ),
      labelLarge: base.labelLarge?.merge(
        const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: 0.1,
        ),
      ),
      labelMedium: base.labelMedium?.merge(
        const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: 0.2,
        ),
      ),
      labelSmall: base.labelSmall?.merge(
        const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
