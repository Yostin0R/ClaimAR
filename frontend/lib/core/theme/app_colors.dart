import 'package:flutter/material.dart';

/// Paleta semántica de ClaimAR, tomada del sistema de diseño de Stitch
/// ("InsurTech Forensic Telemetry").
///
/// Ley aplicada: Conectividad uniforme (Gestalt). Un solo lugar decide qué
/// color significa "riesgo", "confirmado" o "pendiente", para que el mismo
/// concepto no cambie de tono entre pantallas.
///
/// Los colores de estado de Stitch (#10B981, #F59E0B, #EF4444, #F97316) no
/// llegan a 4.5:1 como texto sobre blanco. Se usan como relleno o acento
/// (`*Fill`) y para texto se usa su tono oscuro de la misma familia (AA).
abstract final class AppColors {
  /// Azul marino institucional de Stitch.
  static const seed = Color(0xFF0F2C59);

  /// Marino institucional: encabezados, botón primario, marca.
  static const primary = Color(0xFF0F2C59);
  static const primaryDark = Color(0xFF00173B);
  static const primarySoft = Color(0xFFE7EEFF);

  /// Azul acero: navegación, acciones secundarias, enlaces.
  static const secondary = Color(0xFF2B6CB0);
  static const secondarySoft = Color(0xFFD3E4FF);

  /// Naranja de emergencia: solo alertas críticas y la llamada a reportar.
  /// Con texto blanco se usa en tamaño grande y negrita (AA texto grande).
  static const emergency = Color(0xFFEA580C);
  static const emergencyFill = Color(0xFFF97316);
  static const emergencySoft = Color(0xFFFFEDD5);

  /// Se mantiene por compatibilidad con pantallas que lo usan como acento.
  static const accent = secondary;

  static const canvas = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF0F3FF);
  static const border = Color(0xFFE2E8F0);

  static const ink = Color(0xFF1E293B);
  static const inkMuted = Color(0xFF64748B);

  static const success = Color(0xFF047857);
  static const successFill = Color(0xFF10B981);
  static const successSoft = Color(0xFFD1FAE5);
  static const warning = Color(0xFFB45309);
  static const warningFill = Color(0xFFF59E0B);
  static const warningSoft = Color(0xFFFEF3C7);
  static const danger = Color(0xFFB91C1C);
  static const dangerFill = Color(0xFFEF4444);
  static const dangerSoft = Color(0xFFFEE2E2);
  static const info = secondary;
  static const infoSoft = secondarySoft;
  static const neutral = Color(0xFF475569);
  static const neutralSoft = Color(0xFFF1F5F9);
  static const purple = Color(0xFF6A1B9A);
  static const purpleSoft = Color(0xFFF3E8F7);
}
