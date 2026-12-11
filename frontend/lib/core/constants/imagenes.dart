/// Rutas de los recursos empaquetados de ClaimAR.
///
/// Ninguna pantalla escribe rutas de assets a mano: se piden por nombre desde
/// aquí. Flutter resuelve solo las variantes `2.0x/` y `3.0x/` según la
/// densidad del teléfono; nunca se pide una variante de forma explícita.
abstract final class Imagenes {
  static const String carroModel = 'assets/models/carro.glb';

  /// Logotipo para fondos claros.
  static const String logoClaro = 'assets/images/logo_claimar.png';

  /// Logotipo para fondos oscuros.
  static const String logoOscuro = 'assets/images/logo_claimar_oscuro.png';
}
