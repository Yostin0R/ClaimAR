import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Roles de usuario (ver especificación §2.2 / §12.2).
enum UserRole {
  asegurado('Asegurado'),
  inspector('Inspector'),
  ajustador('Ajustador'),
  supervisor('Supervisor'),
  admin('Administrador');

  const UserRole(this.label);
  final String label;
}

/// Estados del caso (tabla `cases.status`).
enum CaseStatus {
  asignado('Asignado', AppColors.neutral),
  enProgreso('En progreso', AppColors.secondary),
  pendienteRevision('En revisión', AppColors.warning),
  visitaProgramada('Visita programada', AppColors.purple),
  revisado('Revisado', AppColors.success),
  cerrado('Cerrado', AppColors.neutral),
  cancelado('Cancelado', AppColors.danger);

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
  leve('Leve', AppColors.success, AppColors.successFill, 1),
  moderado('Moderado', AppColors.warning, AppColors.warningFill, 2),
  grave('Grave', Color(0xFFC2410C), AppColors.emergencyFill, 3),
  perdidaTotal('Pérdida total', AppColors.danger, AppColors.dangerFill, 4);

  const Severity(this.label, this.color, this.fill, this.level);
  final String label;

  /// Tono para texto e íconos (contraste AA sobre blanco).
  final Color color;

  /// Tono vivo de Stitch para rellenos, anillos y máscaras.
  final Color fill;
  final int level;
}

/// Ángulos fotográficos guiados: 7 obligatorios + 1 opcional (§4.3).
enum PhotoAngle {
  frontal(
    'Frontal',
    'Paragolpes, capó, faros y parrilla',
    Icons.arrow_upward,
    true,
  ),
  trasera(
    'Trasera',
    'Paragolpes, maletero y luces traseras',
    Icons.arrow_downward,
    true,
  ),
  lateralIzq(
    'Lateral izquierdo',
    'Puertas, guardabarros y estribera',
    Icons.arrow_back,
    true,
  ),
  lateralDer(
    'Lateral derecho',
    'Puertas, guardabarros y estribera',
    Icons.arrow_forward,
    true,
  ),
  detalle1(
    'Detalle daño 1',
    'Abolladura, rayón o rotura principal',
    Icons.zoom_in,
    true,
  ),
  detalle2(
    'Detalle daño 2',
    'Segundo daño o ángulo distinto',
    Icons.zoom_in_map,
    true,
  ),
  vinPlaca('VIN / Placa', 'Identificación del vehículo', Icons.pin, true),
  contexto(
    'Contexto',
    'Lugar del accidente y señalización',
    Icons.landscape,
    false,
  );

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

/// Origen del caso: autoinspección del asegurado (Fase 1) o en campo (Fase 2).
enum CaseOrigin {
  autoinspeccion('Autoinspección del asegurado', Icons.phone_android),
  campo('Inspección en campo', Icons.engineering);

  const CaseOrigin(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Sugerencia de cobertura de la IA. Es orientativa: decide el inspector.
enum CoverageSuggestion {
  probablementeCubierto(
    'Probablemente cubierto',
    AppColors.success,
    Icons.verified_user,
  ),
  probablementeNoCubierto(
    'Probablemente no cubierto',
    AppColors.danger,
    Icons.gpp_bad,
  ),
  requiereRevision('Requiere revisión', AppColors.warning, Icons.policy);

  const CoverageSuggestion(this.label, this.color, this.icon);
  final String label;
  final Color color;
  final IconData icon;
}

/// Alertas de posible fraude (solo alertas, nunca decisiones).
const Map<String, String> fraudFlagLabels = {
  'foto_repetida': 'Foto posiblemente repetida de otro caso',
  'gps_sospechoso': 'GPS de las fotos lejos del lugar declarado',
  'danio_previo': 'Posible daño previo al siniestro',
};
