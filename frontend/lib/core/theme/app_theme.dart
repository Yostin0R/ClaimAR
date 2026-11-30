import 'package:flutter/material.dart';

/// Tema Material 3. Color semilla "Azul aseguradora" (spec Q7, recomendado).
class AppTheme {
  static const Color seed = Color(0xFF1565C0);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: seed);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}
