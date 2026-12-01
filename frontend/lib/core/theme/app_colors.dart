import 'package:flutter/material.dart';

/// Paleta semántica de ClaimAR.
///
/// Ley aplicada: Conectividad uniforme (Gestalt). Un solo lugar decide qué
/// color significa "riesgo", "confirmado" o "pendiente", para que el mismo
/// concepto no cambie de tono entre pantallas.
///
/// Los pares `on*` están elegidos para 4.5:1 o más sobre su relleno (AA).
abstract final class AppColors {
  /// Semilla del spec Q7 "Azul aseguradora".
  static const seed = Color(0xFF1565C0);

  static const primary = Color(0xFF1565C0);
  static const primaryDark = Color(0xFF0D47A1);
  static const primarySoft = Color(0xFFE3F0FB);

  static const accent = Color(0xFF0EA5E9);

  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF4F7FA);
  static const border = Color(0xFFDCE4EC);

  static const ink = Color(0xFF0F172A);
  static const inkMuted = Color(0xFF5B6B7C);

  static const success = Color(0xFF2E7D32);
  static const successSoft = Color(0xFFE7F3E8);
  static const warning = Color(0xFFB45309);
  static const warningSoft = Color(0xFFFDEFD9);
  static const danger = Color(0xFFC62828);
  static const dangerSoft = Color(0xFFFBE8E8);
  static const info = primary;
  static const infoSoft = primarySoft;
  static const neutral = Color(0xFF546E7A);
  static const neutralSoft = Color(0xFFEDF1F4);
  static const purple = Color(0xFF6A1B9A);
  static const purpleSoft = Color(0xFFF3E8F7);
}
