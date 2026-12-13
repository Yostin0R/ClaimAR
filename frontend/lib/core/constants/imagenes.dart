/// Rutas de las imágenes de la app, en un solo lugar.
///
/// Las pantallas piden cada imagen por nombre (`Imagenes.logo`) y nunca
/// escriben una ruta. Cada PNG tiene su variante en `2.0x/` y `3.0x/`, y
/// Flutter elige sola la que corresponde a la densidad del teléfono: aquí
/// solo va la ruta base (1.0x), nunca la de una variante.
abstract final class Imagenes {
  static const _carpeta = 'assets/images';

  /// Logotipo de ClaimAR para modo claro (fondo azul marino).
  static const logo = '$_carpeta/logo.png';

  /// Logotipo de ClaimAR para modo oscuro (fondo azul claro).
  static const logoOscuro = '$_carpeta/logo_oscuro.png';
}
