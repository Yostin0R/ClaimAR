import 'package:flutter/material.dart';

/// Roles de usuario (ver especificación §2.2 / §12.2).
enum UserRole {
  inspector('Inspector'),
  ajustador('Ajustador'),
  supervisor('Supervisor'),
  admin('Administrador');

  const UserRole(this.label);
  final String label;
}

/// Estados del caso (tabla `cases.status`).
enum CaseStatus {
  asignado('Asignado', Color(0xFF546E7A)),
  enProgreso('En progreso', Color(0xFF1565C0)),
  pendienteRevision('Pendiente de revisión', Color(0xFFEF6C00)),
  revisado('Revisado', Color(0xFF2E7D32)),
  cerrado('Cerrado', Color(0xFF424242)),
  cancelado('Cancelado', Color(0xFFC62828));

  const CaseStatus(this.label, this.color);
  final String label;
  final Color color;
}

/// Tipos de siniestro vehicular cubiertos (§2.1).
enum AccidentType {
  choque('Choque entre vehículos', Icons.car_crash),
  colisionObjeto('Colisión contra objeto fijo', Icons.fence),
  vuelco('Vuelco / volcadura', Icons.rotate_90_degrees_ccw),
  atropello('Atropello', Icons.directions_walk),
  caidaObjetos('Caída de objetos', Icons.park),
  incendio('Incendio', Icons.local_fire_department),
  robo('Robo / hurto', Icons.no_crash),
  fenomenoNatural('Fenómeno natural', Icons.thunderstorm);

  const AccidentType(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Severidad clasificada por la IA (4 clases).
enum Severity {
  leve('Leve', Color(0xFF2E7D32), 1),
  moderado('Moderado', Color(0xFFF9A825), 2),
  grave('Grave', Color(0xFFEF6C00), 3),
  perdidaTotal('Pérdida total', Color(0xFFC62828), 4);

  const Severity(this.label, this.color, this.level);
  final String label;
  final Color color;
  final int level;
}

/// Ángulos fotográficos guiados: 7 obligatorios + 1 opcional (§4.3).
enum PhotoAngle {
  frontal('Frontal', 'Paragolpes, capó, faros y parrilla', Icons.arrow_upward, true),
  trasera('Trasera', 'Paragolpes, maletero y luces traseras', Icons.arrow_downward, true),
  lateralIzq('Lateral izquierdo', 'Puertas, guardabarros y estribera', Icons.arrow_back, true),
  lateralDer('Lateral derecho', 'Puertas, guardabarros y estribera', Icons.arrow_forward, true),
  detalle1('Detalle daño 1', 'Abolladura, rayón o rotura principal', Icons.zoom_in, true),
  detalle2('Detalle daño 2', 'Segundo daño o ángulo distinto', Icons.zoom_in_map, true),
  vinPlaca('VIN / Placa', 'Identificación del vehículo', Icons.pin, true),
  contexto('Contexto', 'Lugar del accidente y señalización', Icons.landscape, false);

  const PhotoAngle(this.label, this.description, this.icon, this.required);
  final String label;
  final String description;
  final IconData icon;
  final bool required;

  static List<PhotoAngle> get requiredAngles =>
      PhotoAngle.values.where((a) => a.required).toList();
}

/// Catálogo genérico de partes del vehículo (§4.2).
enum VehiclePart {
  paragolpesDelantero('Paragolpes delantero'),
  paragolpesTrasero('Paragolpes trasero'),
  capo('Capó'),
  puertaDelanteraIzq('Puerta delantera izquierda'),
  puertaDelanteraDer('Puerta delantera derecha'),
  puertaTraseraIzq('Puerta trasera izquierda'),
  puertaTraseraDer('Puerta trasera derecha'),
  faroDelanteroIzq('Faro delantero izquierdo'),
  faroDelanteroDer('Faro delantero derecho');

  const VehiclePart(this.label);
  final String label;
}

/// Alertas de posible fraude (solo alertas, nunca decisiones).
const Map<String, String> fraudFlagLabels = {
  'foto_repetida': 'Foto posiblemente repetida de otro caso',
  'gps_sospechoso': 'GPS de las fotos lejos del lugar declarado',
  'danio_previo': 'Posible daño previo al siniestro',
};
