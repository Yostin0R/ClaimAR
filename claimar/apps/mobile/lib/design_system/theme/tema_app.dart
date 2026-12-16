import 'package:flutter/material.dart';

import '../../core/constants/enums.dart';
import '../../design_system/theme/app_spacing.dart';
import '../../design_system/theme/app_typography.dart';

/// Tema de ClaimAR: un solo archivo para todo el grupo.
///
/// `temaClaro` y `temaOscuro` salen de la misma función [construirTema], con
/// el azul marino institucional del cliente (sistema de diseño de Stitch)
/// como semilla. Las pantallas no escriben colores: usan los roles de
/// `Theme.of(context).colorScheme`, los estilos de `textTheme` y, para los
/// estados del negocio (severidad, cobertura, estado del caso), la
/// extensión [ColoresEstado].
///
/// Ley aplicada: Conectividad uniforme. Un concepto (riesgo, confirmado,
/// pendiente) tiene un solo color por modo, decidido aquí.

/// Color del cliente: azul marino institucional de Stitch.
const colorMarca = Color(0xFF0F2C59);

/// Modo de tema elegido en Perfil. Arranca en "Sistema": sigue la cortina
/// de ajustes rápidos del teléfono.
final modoTema = ValueNotifier<ThemeMode>(ThemeMode.system);

final ThemeData temaClaro = construirTema(Brightness.light);
final ThemeData temaOscuro = construirTema(Brightness.dark);

/// Construye el tema para un brillo. Claro y oscuro comparten tipografía,
/// formas y alturas táctiles; solo cambian los roles de color.
/// [fuente] permite usar la fuente del entorno en pruebas de captura;
/// la app usa Inter empaquetada.
ThemeData construirTema(Brightness brillo, {String? fuente}) {
  final oscuro = brillo == Brightness.dark;
  final semilla = ColorScheme.fromSeed(
    seedColor: colorMarca,
    brightness: brillo,
  );
  // Roles ajustados a la paleta de Stitch. En oscuro se usan los tonos
  // claros de la misma familia para mantener 4.5:1 sobre fondos oscuros.
  final esquema = oscuro
      ? semilla.copyWith(
          primary: const Color(0xFFAEC7FD),
          onPrimary: const Color(0xFF00173B),
          primaryContainer: const Color(0xFF1E3A6B),
          onPrimaryContainer: const Color(0xFFD8E2FF),
          secondary: const Color(0xFF7DB6FF),
          onSecondary: const Color(0xFF00213F),
          secondaryContainer: const Color(0xFF1E3A5F),
          onSecondaryContainer: const Color(0xFFD3E4FF),
          tertiary: const Color(0xFFFB923C),
          onTertiary: const Color(0xFF431407),
          tertiaryContainer: const Color(0xFF7C2D12),
          onTertiaryContainer: const Color(0xFFFFEDD5),
          error: const Color(0xFFF87171),
          onError: const Color(0xFF450A0A),
          errorContainer: const Color(0xFF7F1D1D),
          onErrorContainer: const Color(0xFFFEE2E2),
          surface: const Color(0xFF0B1220),
          onSurface: const Color(0xFFE2E8F0),
          onSurfaceVariant: const Color(0xFF94A3B8),
          surfaceContainerLowest: const Color(0xFF111A2E),
          surfaceContainerLow: const Color(0xFF16213A),
          surfaceContainer: const Color(0xFF1A2640),
          surfaceContainerHigh: const Color(0xFF1F2C48),
          surfaceContainerHighest: const Color(0xFF25345A),
          outline: const Color(0xFF64748B),
          outlineVariant: const Color(0xFF2A3A55),
          inverseSurface: const Color(0xFFE2E8F0),
          onInverseSurface: const Color(0xFF1E293B),
          scrim: const Color(0xFF000000),
        )
      : semilla.copyWith(
          primary: colorMarca,
          onPrimary: const Color(0xFFFFFFFF),
          primaryContainer: const Color(0xFFE7EEFF),
          onPrimaryContainer: const Color(0xFF00173B),
          secondary: const Color(0xFF2B6CB0),
          onSecondary: const Color(0xFFFFFFFF),
          secondaryContainer: const Color(0xFFD3E4FF),
          onSecondaryContainer: colorMarca,
          tertiary: const Color(0xFFEA580C),
          onTertiary: const Color(0xFFFFFFFF),
          tertiaryContainer: const Color(0xFFFFEDD5),
          onTertiaryContainer: const Color(0xFF7C2D12),
          error: const Color(0xFFB91C1C),
          onError: const Color(0xFFFFFFFF),
          errorContainer: const Color(0xFFFEE2E2),
          onErrorContainer: const Color(0xFF7F1D1D),
          surface: const Color(0xFFF8FAFC),
          onSurface: const Color(0xFF1E293B),
          onSurfaceVariant: const Color(0xFF64748B),
          surfaceContainerLowest: const Color(0xFFFFFFFF),
          surfaceContainerLow: const Color(0xFFF0F3FF),
          surfaceContainer: const Color(0xFFE7EEFF),
          surfaceContainerHigh: const Color(0xFFDEE8FF),
          surfaceContainerHighest: const Color(0xFFD8E3FB),
          outline: const Color(0xFF747780),
          outlineVariant: const Color(0xFFE2E8F0),
          inverseSurface: const Color(0xFF263143),
          onInverseSurface: const Color(0xFFECF1FF),
          scrim: const Color(0xFF000000),
        );

  final base = ThemeData(
    useMaterial3: true,
    brightness: brillo,
    colorScheme: esquema,
    scaffoldBackgroundColor: esquema.surface,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    fontFamily: fuente ?? 'Inter',
    extensions: [oscuro ? ColoresEstado.oscuro : ColoresEstado.claro],
  );

  final aplicado = AppTypography.textTheme(base.textTheme).apply(
    bodyColor: esquema.onSurface,
    displayColor: esquema.onSurface,
    fontFamily: fuente ?? 'Inter',
  );
  // Títulos de pantalla en el color de marca (Stitch: display/headline).
  final texto = aplicado.copyWith(
    headlineSmall: aplicado.headlineSmall?.copyWith(color: esquema.primary),
    titleLarge: aplicado.titleLarge?.copyWith(color: esquema.primary),
  );

  final forma = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.md),
  );
  final estiloBoton = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(AppTouch.min, AppTouch.min)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    ),
    shape: WidgetStatePropertyAll(forma),
    textStyle: WidgetStatePropertyAll(texto.labelLarge),
  );
  final borde = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.md),
    borderSide: BorderSide(color: esquema.outlineVariant),
  );

  const pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
      TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
      TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
      TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
    },
  );

  return base.copyWith(
    textTheme: texto,
    pageTransitionsTheme: pageTransitions,
    appBarTheme: AppBarTheme(
      backgroundColor: esquema.surface,
      foregroundColor: esquema.primary,
      surfaceTintColor: esquema.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: texto.titleLarge,
      toolbarHeight: 60,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: esquema.surfaceContainerLowest,
      surfaceTintColor: esquema.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: esquema.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(style: estiloBoton),
    elevatedButtonTheme: ElevatedButtonThemeData(style: estiloBoton),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: estiloBoton.merge(
        ButtonStyle(
          side: WidgetStatePropertyAll(
            BorderSide(color: esquema.outlineVariant),
          ),
          foregroundColor: WidgetStatePropertyAll(esquema.onSurface),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: estiloBoton),
    iconButtonTheme: const IconButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(AppTouch.min, AppTouch.min)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: esquema.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 14,
      ),
      errorMaxLines: 2,
      labelStyle: texto.bodyMedium?.copyWith(color: esquema.onSurfaceVariant),
      hintStyle: texto.bodyMedium?.copyWith(color: esquema.onSurfaceVariant),
      border: borde,
      enabledBorder: borde,
      focusedBorder: borde.copyWith(
        borderSide: BorderSide(color: esquema.secondary, width: 2),
      ),
      errorBorder: borde.copyWith(borderSide: BorderSide(color: esquema.error)),
      focusedErrorBorder: borde.copyWith(
        borderSide: BorderSide(color: esquema.error, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: esquema.surfaceContainerLowest,
      selectedColor: esquema.secondaryContainer,
      side: BorderSide(color: esquema.outlineVariant),
      shape: const StadiumBorder(),
      labelStyle: texto.labelMedium,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      elevation: 0,
      backgroundColor: esquema.surfaceContainerLowest,
      surfaceTintColor: esquema.surfaceContainerLowest,
      indicatorColor: esquema.secondaryContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith((estados) {
        final sel = estados.contains(WidgetState.selected);
        return texto.labelSmall?.copyWith(
          color: sel ? esquema.primary : esquema.onSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((estados) {
        final sel = estados.contains(WidgetState.selected);
        return IconThemeData(
          size: 24,
          color: sel ? esquema.primary : esquema.onSurfaceVariant,
        );
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: esquema.surfaceContainerLowest,
      indicatorColor: esquema.secondaryContainer,
      selectedIconTheme: IconThemeData(color: esquema.primary),
      unselectedIconTheme: IconThemeData(color: esquema.onSurfaceVariant),
      selectedLabelTextStyle: texto.labelMedium?.copyWith(
        color: esquema.primary,
      ),
      unselectedLabelTextStyle: texto.labelMedium?.copyWith(
        color: esquema.onSurfaceVariant,
      ),
      labelType: NavigationRailLabelType.all,
    ),
    dividerTheme: DividerThemeData(
      color: esquema.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      minVerticalPadding: AppSpacing.sm,
      iconColor: esquema.onSurfaceVariant,
      titleTextStyle: texto.titleSmall,
      subtitleTextStyle: texto.bodySmall?.copyWith(
        color: esquema.onSurfaceVariant,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: esquema.inverseSurface,
      contentTextStyle: texto.bodyMedium?.copyWith(
        color: esquema.onInverseSurface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: esquema.surfaceContainerLowest,
      surfaceTintColor: esquema.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      titleTextStyle: texto.titleLarge,
      contentTextStyle: texto.bodyMedium?.copyWith(
        color: esquema.onSurfaceVariant,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: esquema.primary,
      linearTrackColor: esquema.primaryContainer,
      circularTrackColor: esquema.primaryContainer,
    ),
  );
}

/// Colores de estado del negocio, con un valor para claro y otro para
/// oscuro (reto: `ThemeExtension` con contraste medido, ver README).
///
/// Los tonos de texto (`exito`, `aviso`, `peligro`, ...) pasan 4.5:1 sobre
/// la superficie de su modo. Los `relleno*` son los tonos vivos de Stitch y
/// solo se usan en anillos, barras y máscaras, nunca como texto.
@immutable
class ColoresEstado extends ThemeExtension<ColoresEstado> {
  const ColoresEstado({
    required this.exito,
    required this.exitoSuave,
    required this.aviso,
    required this.avisoSuave,
    required this.peligro,
    required this.peligroSuave,
    required this.emergencia,
    required this.sobreEmergencia,
    required this.grave,
    required this.morado,
    required this.neutro,
    required this.informacion,
    required this.rellenoLeve,
    required this.rellenoModerado,
    required this.rellenoGrave,
    required this.rellenoTotal,
  });

  final Color exito;
  final Color exitoSuave;
  final Color aviso;
  final Color avisoSuave;
  final Color peligro;
  final Color peligroSuave;

  /// Naranja de emergencia: solo la llamada a reportar y alertas críticas.
  final Color emergencia;
  final Color sobreEmergencia;
  final Color grave;
  final Color morado;
  final Color neutro;
  final Color informacion;
  final Color rellenoLeve;
  final Color rellenoModerado;
  final Color rellenoGrave;
  final Color rellenoTotal;

  static const claro = ColoresEstado(
    exito: Color(0xFF047857),
    exitoSuave: Color(0xFFD1FAE5),
    aviso: Color(0xFFB45309),
    avisoSuave: Color(0xFFFEF3C7),
    peligro: Color(0xFFB91C1C),
    peligroSuave: Color(0xFFFEE2E2),
    emergencia: Color(0xFFC2410C),
    sobreEmergencia: Color(0xFFFFFFFF),
    grave: Color(0xFFC2410C),
    morado: Color(0xFF6A1B9A),
    neutro: Color(0xFF475569),
    informacion: Color(0xFF2B6CB0),
    rellenoLeve: Color(0xFF10B981),
    rellenoModerado: Color(0xFFF59E0B),
    rellenoGrave: Color(0xFFF97316),
    rellenoTotal: Color(0xFFEF4444),
  );

  static const oscuro = ColoresEstado(
    exito: Color(0xFF34D399),
    exitoSuave: Color(0xFF064E3B),
    aviso: Color(0xFFFBBF24),
    avisoSuave: Color(0xFF78350F),
    peligro: Color(0xFFF87171),
    peligroSuave: Color(0xFF7F1D1D),
    emergencia: Color(0xFFFB923C),
    sobreEmergencia: Color(0xFF431407),
    grave: Color(0xFFFB923C),
    morado: Color(0xFFD8B4FE),
    neutro: Color(0xFF94A3B8),
    informacion: Color(0xFF7DB6FF),
    rellenoLeve: Color(0xFF10B981),
    rellenoModerado: Color(0xFFF59E0B),
    rellenoGrave: Color(0xFFF97316),
    rellenoTotal: Color(0xFFEF4444),
  );

  /// Color de texto para una severidad.
  Color severidad(Severity s) => switch (s) {
    Severity.leve => exito,
    Severity.moderado => aviso,
    Severity.grave => grave,
    Severity.perdidaTotal => peligro,
  };

  /// Color de relleno (anillos, barras, máscaras AR) para una severidad.
  Color relleno(Severity s) => switch (s) {
    Severity.leve => rellenoLeve,
    Severity.moderado => rellenoModerado,
    Severity.grave => rellenoGrave,
    Severity.perdidaTotal => rellenoTotal,
  };

  Color estadoCaso(CaseStatus s) => switch (s) {
    CaseStatus.asignado || CaseStatus.cerrado => neutro,
    CaseStatus.enProgreso => informacion,
    CaseStatus.pendienteRevision => aviso,
    CaseStatus.visitaProgramada => morado,
    CaseStatus.revisado => exito,
    CaseStatus.cancelado => peligro,
  };

  Color cobertura(CoverageSuggestion c) => switch (c) {
    CoverageSuggestion.probablementeCubierto => exito,
    CoverageSuggestion.probablementeNoCubierto => peligro,
    CoverageSuggestion.requiereRevision => aviso,
  };

  @override
  ColoresEstado copyWith({Color? exito, Color? peligro, Color? aviso}) =>
      ColoresEstado(
        exito: exito ?? this.exito,
        exitoSuave: exitoSuave,
        aviso: aviso ?? this.aviso,
        avisoSuave: avisoSuave,
        peligro: peligro ?? this.peligro,
        peligroSuave: peligroSuave,
        emergencia: emergencia,
        sobreEmergencia: sobreEmergencia,
        grave: grave,
        morado: morado,
        neutro: neutro,
        informacion: informacion,
        rellenoLeve: rellenoLeve,
        rellenoModerado: rellenoModerado,
        rellenoGrave: rellenoGrave,
        rellenoTotal: rellenoTotal,
      );

  @override
  ColoresEstado lerp(ColoresEstado? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return ColoresEstado(
      exito: l(exito, other.exito),
      exitoSuave: l(exitoSuave, other.exitoSuave),
      aviso: l(aviso, other.aviso),
      avisoSuave: l(avisoSuave, other.avisoSuave),
      peligro: l(peligro, other.peligro),
      peligroSuave: l(peligroSuave, other.peligroSuave),
      emergencia: l(emergencia, other.emergencia),
      sobreEmergencia: l(sobreEmergencia, other.sobreEmergencia),
      grave: l(grave, other.grave),
      morado: l(morado, other.morado),
      neutro: l(neutro, other.neutro),
      informacion: l(informacion, other.informacion),
      rellenoLeve: l(rellenoLeve, other.rellenoLeve),
      rellenoModerado: l(rellenoModerado, other.rellenoModerado),
      rellenoGrave: l(rellenoGrave, other.rellenoGrave),
      rellenoTotal: l(rellenoTotal, other.rellenoTotal),
    );
  }
}

/// Acceso corto desde las pantallas: `context.estados.exito`,
/// `context.colores.primary`.
extension TemaContexto on BuildContext {
  ColorScheme get colores => Theme.of(this).colorScheme;
  TextTheme get textos => Theme.of(this).textTheme;

  /// Si un `MaterialApp` no trae la extensión (p. ej. en una prueba), se usa
  /// la del brillo actual en vez de fallar.
  ColoresEstado get estados {
    final tema = Theme.of(this);
    return tema.extension<ColoresEstado>() ??
        (tema.brightness == Brightness.dark
            ? ColoresEstado.oscuro
            : ColoresEstado.claro);
  }
}

/// Colores del visor de cámara y AR. Son iguales en claro y oscuro porque
/// imitan el visor de una cámara (fondo negro, texto blanco, guía verde):
/// cambiarlos con el modo haría ilegible la guía sobre el render 3D.
abstract final class ColoresVisor {
  static const fondo = Color(0xFF0E1518);
  static const panel = Color(0xFF131E23);
  static const panelClaro = Color(0xFF37474F);
  static const texto = Color(0xFFFFFFFF);
  static const textoSuave = Color(0xB3FFFFFF);
  static const textoMedio = Color(0x8AFFFFFF);
  static const textoTenue = Color(0x61FFFFFF);
  static const apagado = Color(0x3DFFFFFF);
  static const velo = Color(0x8C000000);
  static const guia = Color(0xFF4ADE80);
  static const transparente = Color(0x00000000);
}
