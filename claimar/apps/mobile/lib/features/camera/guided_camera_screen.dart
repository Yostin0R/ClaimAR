import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../app/router/app_router.dart';
import '../../core/constants/enums.dart';
import '../../core/services/ubicacion_service.dart';
import '../../design_system/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../shared/models/models.dart';
import '../../design_system/theme/tema_app.dart';
import '../../design_system/motion/motion.dart';
import 'calidad_foto.dart';
import 'car_scan_screen.dart';

/// Argumentos de la cámara guiada.
class CapturaArgs {
  const CapturaArgs({
    required this.angulo,
    this.tomadas = const {},
    this.latitudRespaldo,
    this.longitudRespaldo,
  });

  final PhotoAngle angulo;

  /// Ángulos ya capturados, para marcar la lista de fotos obligatorias.
  final Set<PhotoAngle> tomadas;

  /// Ubicación declarada del siniestro: se usa solo si el GPS no responde.
  final double? latitudRespaldo;
  final double? longitudRespaldo;
}

/// Instrucción corta para cada paso (se lee sobre la vista de la cámara).
String instruccionPara(PhotoAngle a) => switch (a) {
  PhotoAngle.frontal =>
    'Párate a 2 o 3 metros del frente y encuadra todo el vehículo.',
  PhotoAngle.trasera =>
    'Párate a 2 o 3 metros de la parte de atrás y encuadra todo el vehículo.',
  PhotoAngle.lateralIzq ||
  PhotoAngle.lateralDer => 'Aléjate hasta que el costado entre en la silueta.',
  PhotoAngle.detalle1 ||
  PhotoAngle.detalle2 => 'Acércate al daño y céntralo en el recuadro.',
  PhotoAngle.vinPlaca =>
    'Encuadra la placa completa dentro del rectángulo, sin reflejos.',
  PhotoAngle.contexto =>
    'Toma una vista amplia del lugar: vía, señales y otros vehículos.',
};

/// Cámara real guiada: vista previa en vivo, silueta según el paso, control
/// de calidad antes de aceptar y hora + GPS + paso guardados con la foto.
class GuidedCameraScreen extends StatefulWidget {
  const GuidedCameraScreen({super.key, required this.args});

  final CapturaArgs args;

  @override
  State<GuidedCameraScreen> createState() => _GuidedCameraScreenState();
}

class _GuidedCameraScreenState extends State<GuidedCameraScreen>
    with WidgetsBindingObserver {
  CameraController? _cam;
  String? _error;
  bool _tomando = false;
  bool _flash = false;
  LecturaGps? _gps;

  PhotoAngle get _angulo => widget.args.angulo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _iniciarCamara();
    _leerGps();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cam?.dispose();
    super.dispose();
  }

  /// Android libera la cámara al salir de la app: se cierra y se vuelve a
  /// abrir al regresar, como pide el paquete `camera`.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cam = _cam;
    if (cam == null || !cam.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      cam.dispose();
      _cam = null;
    } else if (state == AppLifecycleState.resumed) {
      _iniciarCamara();
    }
  }

  Future<void> _iniciarCamara() async {
    setState(() => _error = null);
    try {
      final camaras = await availableCameras();
      if (camaras.isEmpty) {
        setState(() => _error = 'No se encontró ninguna cámara.');
        return;
      }
      final trasera = camaras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => camaras.first,
      );
      final cam = CameraController(
        trasera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await cam.initialize();
      if (!mounted) {
        await cam.dispose();
        return;
      }
      setState(() => _cam = cam);
    } on CameraException catch (e) {
      setState(
        () => _error = switch (e.code) {
          'CameraAccessDenied' ||
          'CameraAccessDeniedWithoutPrompt' ||
          'cameraPermission' =>
            'Sin permiso de cámara. Actívalo en los ajustes del teléfono '
                '(o del navegador) y vuelve a intentar.',
          _ => 'No se pudo abrir la cámara (${e.code}).',
        },
      );
    } catch (_) {
      setState(() => _error = 'No se pudo abrir la cámara.');
    }
  }

  Future<void> _leerGps() async {
    final lectura = await UbicacionService.leer();
    if (mounted) setState(() => _gps = lectura);
  }

  Future<void> _alternarFlash() async {
    final cam = _cam;
    if (cam == null) return;
    try {
      await cam.setFlashMode(_flash ? FlashMode.off : FlashMode.torch);
      setState(() => _flash = !_flash);
    } catch (_) {
      // En web y en algunas cámaras no hay flash: se ignora.
    }
  }

  Future<void> _disparar() async {
    final cam = _cam;
    if (cam == null || _tomando) return;
    setState(() => _tomando = true);
    try {
      final archivo = await cam.takePicture();
      final hora = DateTime.now();
      final bytes = await archivo.readAsBytes();
      final calidad = await evaluarFoto(bytes);
      if (!mounted) return;
      final usar = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => _RevisionFoto(
            bytes: bytes,
            calidad: calidad,
            angulo: _angulo,
            hora: hora,
            gps: _gps,
          ),
        ),
      );
      if (usar != true || !mounted) return;
      Navigator.of(context).pop(_armarFoto(bytes, hora, calidad));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo tomar la foto.')),
        );
      }
    } finally {
      if (mounted) setState(() => _tomando = false);
    }
  }

  CasePhoto _armarFoto(Uint8List bytes, DateTime hora, CalidadFoto calidad) {
    final u = _gps?.ubicacion;
    return CasePhoto(
      angle: _angulo,
      timestamp: hora,
      latitude: u?.latitud ?? widget.args.latitudRespaldo ?? 0,
      longitude: u?.longitud ?? widget.args.longitudRespaldo ?? 0,
      accuracy: u?.precision ?? 0,
      gpsDelTelefono: u != null,
      image: bytes,
      avisosCalidad: [for (final p in calidad.problemas) p.titulo],
    );
  }

  Future<void> _verGuia3d() async {
    final foto = await Navigator.of(context).pushNamed<CasePhoto>(
      Routes.guiaCarro,
      arguments: CarScanArgs(
        angle: _angulo,
        latitude: widget.args.latitudRespaldo ?? 0,
        longitude: widget.args.longitudRespaldo ?? 0,
      ),
    );
    if (foto != null && mounted) Navigator.of(context).pop(foto);
  }

  @override
  Widget build(BuildContext context) {
    final text = context.textos;
    final requeridos = PhotoAngle.requiredAngles;
    final paso = requeridos.indexOf(_angulo) + 1;
    return Scaffold(
      backgroundColor: ColoresVisor.fondo,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Cerrar',
                    icon: const Icon(Icons.close, color: ColoresVisor.texto),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          _angulo.label,
                          textAlign: TextAlign.center,
                          style: text.titleMedium?.copyWith(
                            color: ColoresVisor.texto,
                          ),
                        ),
                        Text(
                          paso > 0
                              ? 'Foto obligatoria $paso de ${requeridos.length}'
                              : 'Foto opcional',
                          style: text.bodySmall?.copyWith(
                            color: ColoresVisor.textoSuave,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ver la zona en el modelo 3D',
                    icon: const Icon(
                      Icons.view_in_ar,
                      color: ColoresVisor.texto,
                    ),
                    onPressed: _verGuia3d,
                  ),
                  IconButton(
                    tooltip: _flash ? 'Apagar luz' : 'Encender luz',
                    icon: Icon(
                      _flash ? Icons.flash_on : Icons.flash_off,
                      color: ColoresVisor.texto,
                    ),
                    onPressed: _alternarFlash,
                  ),
                ],
              ),
            ),
            Expanded(child: _visor(text)),
            _ListaObligatorias(actual: _angulo, tomadas: widget.args.tomadas),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: AnimatedScale(
                scale: _tomando ? 0.96 : 1,
                duration: AppMotion.resolve(context, AppMotion.fast),
                curve: AppMotion.standard,
                child: _Disparador(
                  listo: _cam != null && !_tomando,
                  ocupado: _tomando,
                  onTap: _disparar,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _visor(TextTheme text) {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.no_photography_outlined,
                color: ColoresVisor.texto,
                size: 48,
              ),
              AppSpacing.gapMd,
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: ColoresVisor.texto),
              ),
              AppSpacing.gapLg,
              FilledButton.icon(
                onPressed: _iniciarCamara,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }
    final cam = _cam;
    if (cam == null || !cam.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: ColoresVisor.texto),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: CameraPreview(
            cam,
            child: CustomPaint(painter: GuiaPainter(_angulo)),
          ),
        ),
        Positioned(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: AppSpacing.sm,
          child: _Etiqueta(
            icono: Icons.lightbulb_outline,
            texto: instruccionPara(_angulo),
          ),
        ),
        Positioned(
          left: AppSpacing.lg,
          bottom: AppSpacing.sm,
          child: _Etiqueta(
            icono: _gps?.ubicacion != null
                ? Icons.gps_fixed
                : Icons.gps_not_fixed,
            texto: switch (_gps) {
              null => 'Buscando GPS…',
              LecturaGps(ubicacion: final u?) =>
                'GPS ±${u.precision.round()} m',
              LecturaGps(motivo: final m) => m ?? 'Sin GPS',
            },
          ),
        ),
      ],
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: const BoxDecoration(
        color: ColoresVisor.velo,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 16, color: ColoresVisor.guia),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              texto,
              style: context.textos.bodySmall?.copyWith(
                color: ColoresVisor.texto,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fila con las fotos obligatorias: hechas (✓), actual (resaltada) y
/// pendientes. Ley de Zeigarnik: ver lo que falta motiva a terminar.
class _ListaObligatorias extends StatelessWidget {
  const _ListaObligatorias({required this.actual, required this.tomadas});

  final PhotoAngle actual;
  final Set<PhotoAngle> tomadas;

  @override
  Widget build(BuildContext context) {
    final text = context.textos;
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        children: [
          for (final a in PhotoAngle.requiredAngles)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.pillAll,
                  color: a == actual ? ColoresVisor.guia : ColoresVisor.panel,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tomadas.contains(a)
                          ? Icons.check_circle
                          : a == actual
                          ? Icons.photo_camera
                          : Icons.radio_button_unchecked,
                      size: 16,
                      color: a == actual
                          ? ColoresVisor.fondo
                          : tomadas.contains(a)
                          ? ColoresVisor.guia
                          : ColoresVisor.textoSuave,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      a.label,
                      style: text.labelMedium?.copyWith(
                        color: a == actual
                            ? ColoresVisor.fondo
                            : ColoresVisor.texto,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Disparador extends StatelessWidget {
  const _Disparador({
    required this.listo,
    required this.ocupado,
    required this.onTap,
  });

  final bool listo;
  final bool ocupado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Tomar foto',
      child: GestureDetector(
        onTap: listo ? onTap : null,
        child: Container(
          width: 76,
          height: 76,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: ColoresVisor.texto, width: 4),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: listo ? ColoresVisor.texto : ColoresVisor.apagado,
            ),
            child: ocupado
                ? const Padding(
                    padding: EdgeInsets.all(18),
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: ColoresVisor.fondo,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// Revisión de la foto recién tomada: muestra el resultado del control de
/// calidad y los datos que se guardarán. Devuelve true para usarla.
class _RevisionFoto extends StatelessWidget {
  const _RevisionFoto({
    required this.bytes,
    required this.calidad,
    required this.angulo,
    required this.hora,
    required this.gps,
  });

  final Uint8List bytes;
  final CalidadFoto calidad;
  final PhotoAngle angulo;
  final DateTime hora;
  final LecturaGps? gps;

  @override
  Widget build(BuildContext context) {
    final text = context.textos;
    final ok = calidad.aceptable;
    final u = gps?.ubicacion;
    return Scaffold(
      backgroundColor: ColoresVisor.fondo,
      appBar: AppBar(
        backgroundColor: ColoresVisor.fondo,
        foregroundColor: ColoresVisor.texto,
        title: Text(
          ok ? 'Foto lista' : 'Revisa la foto',
          style: text.titleLarge?.copyWith(color: ColoresVisor.texto),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            ClipRRect(
              borderRadius: AppRadius.mdAll,
              child: Image.memory(bytes, fit: BoxFit.contain),
            ),
            AppSpacing.gapLg,
            if (ok)
              const _LineaRevision(
                ok: true,
                titulo: 'Buena luz y nitidez',
                detalle: 'La foto pasó el control de calidad.',
              )
            else
              for (final p in calidad.problemas)
                _LineaRevision(ok: false, titulo: p.titulo, detalle: p.consejo),
            _LineaRevision(
              ok: true,
              titulo: angulo.label,
              detalle: 'Tomada a las ${formatTime(hora)}',
            ),
            _LineaRevision(
              ok: u != null,
              titulo: u != null ? 'Ubicación GPS guardada' : 'Sin GPS',
              detalle: u != null
                  ? '${formatCoords(u.latitud, u.longitud)} (±${u.precision.round()} m)'
                  : '${gps?.motivo ?? 'Buscando señal'}. Se usará la '
                        'ubicación del reporte.',
            ),
            AppSpacing.gapXl,
            if (ok) ...[
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, true),
                icon: const Icon(Icons.check),
                label: const Text('Usar foto'),
              ),
              AppSpacing.gapSm,
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context, false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: ColoresVisor.texto,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Repetir'),
              ),
            ] else ...[
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, false),
                icon: const Icon(Icons.refresh),
                label: const Text('Repetir foto'),
              ),
              AppSpacing.gapSm,
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(
                  foregroundColor: ColoresVisor.textoSuave,
                ),
                child: const Text('Usar igual (el perito verá el aviso)'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LineaRevision extends StatelessWidget {
  const _LineaRevision({
    required this.ok,
    required this.titulo,
    required this.detalle,
  });

  final bool ok;
  final String titulo;
  final String detalle;

  @override
  Widget build(BuildContext context) {
    final text = context.textos;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            ok ? Icons.check_circle : Icons.error_outline,
            color: ok ? ColoresVisor.guia : context.estados.rellenoModerado,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: text.titleSmall?.copyWith(color: ColoresVisor.texto),
                ),
                Text(
                  detalle,
                  style: text.bodySmall?.copyWith(
                    color: ColoresVisor.textoSuave,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Silueta que se dibuja sobre la cámara según el paso.
class GuiaPainter extends CustomPainter {
  GuiaPainter(this.angulo);

  final PhotoAngle angulo;

  @override
  void paint(Canvas canvas, Size size) {
    final trazo = Paint()
      ..color = ColoresVisor.guia
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    switch (angulo) {
      case PhotoAngle.lateralIzq || PhotoAngle.lateralDer:
        _lateral(canvas, size, trazo);
      case PhotoAngle.frontal || PhotoAngle.trasera:
        _frente(canvas, size, trazo);
      case PhotoAngle.detalle1 || PhotoAngle.detalle2:
        _detalle(canvas, size, trazo);
      case PhotoAngle.vinPlaca:
        _placa(canvas, size, trazo);
      case PhotoAngle.contexto:
        _panoramica(canvas, size, trazo);
    }
  }

  void _lateral(Canvas c, Size s, Paint p) {
    final w = s.width * 0.86;
    final h = w * 0.38;
    final l = (s.width - w) / 2;
    final t = s.height * 0.5 - h / 2;
    final cuerpo = Path()
      ..moveTo(l, t + h * 0.75)
      ..lineTo(l, t + h * 0.45)
      ..quadraticBezierTo(
        l + w * 0.02,
        t + h * 0.35,
        l + w * 0.15,
        t + h * 0.32,
      )
      ..lineTo(l + w * 0.3, t + h * 0.05)
      ..lineTo(l + w * 0.68, t + h * 0.05)
      ..lineTo(l + w * 0.82, t + h * 0.32)
      ..quadraticBezierTo(l + w, t + h * 0.38, l + w, t + h * 0.55)
      ..lineTo(l + w, t + h * 0.75)
      ..close();
    c.drawPath(cuerpo, p);
    c.drawCircle(Offset(l + w * 0.22, t + h * 0.78), h * 0.17, p);
    c.drawCircle(Offset(l + w * 0.78, t + h * 0.78), h * 0.17, p);
  }

  void _frente(Canvas c, Size s, Paint p) {
    final w = s.width * 0.7;
    final h = w * 0.62;
    final l = (s.width - w) / 2;
    final t = s.height * 0.5 - h / 2;
    final techo = Path()
      ..moveTo(l + w * 0.2, t + h * 0.38)
      ..lineTo(l + w * 0.3, t)
      ..lineTo(l + w * 0.7, t)
      ..lineTo(l + w * 0.8, t + h * 0.38);
    c.drawPath(techo, p);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(l, t + h * 0.38, w, h * 0.42),
        const Radius.circular(14),
      ),
      p,
    );
    // Faros y ruedas.
    c.drawOval(Rect.fromLTWH(l + w * 0.06, t + h * 0.48, w * 0.16, h * 0.1), p);
    c.drawOval(Rect.fromLTWH(l + w * 0.78, t + h * 0.48, w * 0.16, h * 0.1), p);
    c.drawRect(Rect.fromLTWH(l + w * 0.05, t + h * 0.8, w * 0.14, h * 0.18), p);
    c.drawRect(Rect.fromLTWH(l + w * 0.81, t + h * 0.8, w * 0.14, h * 0.18), p);
  }

  void _detalle(Canvas c, Size s, Paint p) {
    final lado = s.shortestSide * 0.62;
    final r = Rect.fromCenter(
      center: s.center(Offset.zero),
      width: lado,
      height: lado,
    );
    _esquinas(c, r, p);
    c.drawCircle(r.center, lado * 0.12, p);
    c.drawLine(
      r.center.translate(-lado * 0.2, 0),
      r.center.translate(lado * 0.2, 0),
      p,
    );
    c.drawLine(
      r.center.translate(0, -lado * 0.2),
      r.center.translate(0, lado * 0.2),
      p,
    );
  }

  void _placa(Canvas c, Size s, Paint p) {
    final w = s.width * 0.72;
    final r = Rect.fromCenter(
      center: s.center(Offset.zero),
      width: w,
      height: w * 0.36,
    );
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(8)), p);
    c.drawLine(
      Offset(r.left, r.top + r.height * 0.24),
      Offset(r.right, r.top + r.height * 0.24),
      p..strokeWidth = 1.5,
    );
  }

  void _panoramica(Canvas c, Size s, Paint p) {
    final fino = Paint()
      ..color = ColoresVisor.textoMedio
      ..strokeWidth = 1;
    for (var i = 1; i < 3; i++) {
      c.drawLine(
        Offset(s.width * i / 3, 0),
        Offset(s.width * i / 3, s.height),
        fino,
      );
      c.drawLine(
        Offset(0, s.height * i / 3),
        Offset(s.width, s.height * i / 3),
        fino,
      );
    }
    _esquinas(c, (Offset.zero & s).deflate(12), p);
  }

  void _esquinas(Canvas c, Rect r, Paint p) {
    const k = 28.0;
    for (final (o, dx, dy) in [
      (r.topLeft, 1.0, 1.0),
      (r.topRight, -1.0, 1.0),
      (r.bottomLeft, 1.0, -1.0),
      (r.bottomRight, -1.0, -1.0),
    ]) {
      c.drawLine(o, o + Offset(k * dx, 0), p);
      c.drawLine(o, o + Offset(0, k * dy), p);
    }
  }

  @override
  bool shouldRepaint(GuiaPainter old) => old.angulo != angulo;
}
