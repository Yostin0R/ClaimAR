/// Rutas centralizadas de imágenes de la app.
///
/// Ley aplicada: Conectividad uniforme. Una sola fuente de verdad para assets
/// evita rutas rotas por refactor y permite cambiar ubicación sin tocar pantallas.
abstract final class Imagenes {
  static const _base = 'assets/images';
  static const logoLight = '$_base/logo.png';
  static const logoDark = '$_base/logo_dark.png';
}
