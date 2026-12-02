import 'package:geolocator/geolocator.dart';

/// Ubicación GPS de una foto.
class Ubicacion {
  const Ubicacion(this.latitud, this.longitud, this.precision);

  final double latitud;
  final double longitud;

  /// Radio de error en metros que reporta el teléfono.
  final double precision;
}

/// Resultado de pedir la ubicación: o la posición o el motivo del fallo.
class LecturaGps {
  const LecturaGps.ok(Ubicacion this.ubicacion) : motivo = null;
  const LecturaGps.falla(String this.motivo) : ubicacion = null;

  final Ubicacion? ubicacion;
  final String? motivo;
}

/// Lee el GPS del teléfono (o del navegador en web).
abstract final class UbicacionService {
  /// Pide permiso si hace falta y devuelve la posición actual. Nunca lanza:
  /// si no hay permiso o señal, devuelve el motivo para mostrarlo.
  static Future<LecturaGps> leer({
    Duration limite = const Duration(seconds: 10),
  }) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LecturaGps.falla('La ubicación del teléfono está apagada');
      }
      var permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
      }
      if (permiso == LocationPermission.denied ||
          permiso == LocationPermission.deniedForever) {
        return const LecturaGps.falla('Sin permiso de ubicación');
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: limite,
        ),
      );
      return LecturaGps.ok(Ubicacion(p.latitude, p.longitude, p.accuracy));
    } catch (_) {
      return const LecturaGps.falla('No se obtuvo señal GPS');
    }
  }
}
