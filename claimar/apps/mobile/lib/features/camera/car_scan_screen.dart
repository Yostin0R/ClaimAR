import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../design_system/theme/tema_app.dart';
import '../../app/router/app_router.dart';
import '../../core/constants/enums.dart';
import '../../design_system/theme/app_spacing.dart';
import '../../shared/models/models.dart';
import '../../design_system/motion/app_motion.dart';
import 'guided_camera_screen.dart';

/// Argumentos de la guía: ángulo pedido y ubicación del siniestro, para que la
/// foto quede sellada con las coordenadas reales del caso.
class CarScanArgs {
  const CarScanArgs({
    required this.angle,
    required this.latitude,
    required this.longitude,
    this.accuracy = 8,
  });

  final PhotoAngle angle;
  final double latitude;
  final double longitude;
  final double accuracy;
}

/// Zona del vehículo que hay que fotografiar para un ángulo dado.
///
/// [zone] está en coordenadas normalizadas (0..1) sobre el visor 3D y es la
/// guía verde que se pinta encima del modelo. [theta]/[phi] orientan la cámara
/// del modelo para que la parte a fotografiar quede al frente.
class CarScanTarget {
  const CarScanTarget({
    required this.theta,
    required this.phi,
    required this.zone,
    required this.hint,
  });

  final double theta;
  final double phi;
  final Rect zone;
  final String hint;

  String get cameraOrbit => '${theta.round()}deg ${phi.round()}deg auto';
}

/// Mapeo ángulo → parte visible del auto. Es una función pura para poder
/// probarla sin montar el visor.
// Leyes: Von Restorff (la marca blanca/verde es lo único saturado) + Región
// común (la guía vive sobre el auto, no en un panel aparte).
CarScanTarget carScanTargetFor(PhotoAngle angle) => switch (angle) {
  PhotoAngle.frontal => const CarScanTarget(
    theta: 0,
    phi: 66,
    zone: Rect.fromLTRB(0.22, 0.58, 0.78, 0.86),
    hint: 'Encuadra el paragolpes, el capó y los faros',
  ),
  PhotoAngle.trasera => const CarScanTarget(
    theta: 180,
    phi: 66,
    zone: Rect.fromLTRB(0.22, 0.58, 0.78, 0.86),
    hint: 'Encuadra el paragolpes y las luces traseras',
  ),
  PhotoAngle.lateralIzq => const CarScanTarget(
    theta: 270,
    phi: 68,
    zone: Rect.fromLTRB(0.20, 0.30, 0.80, 0.84),
    hint: 'Recorre las puertas del lado izquierdo',
  ),
  PhotoAngle.lateralDer => const CarScanTarget(
    theta: 90,
    phi: 68,
    zone: Rect.fromLTRB(0.20, 0.30, 0.80, 0.84),
    hint: 'Recorre las puertas del lado derecho',
  ),
  PhotoAngle.detalle1 => const CarScanTarget(
    theta: 315,
    phi: 70,
    zone: Rect.fromLTRB(0.32, 0.36, 0.68, 0.66),
    hint: 'Acércate al daño principal',
  ),
  PhotoAngle.detalle2 => const CarScanTarget(
    theta: 45,
    phi: 70,
    zone: Rect.fromLTRB(0.38, 0.38, 0.74, 0.68),
    hint: 'Acércate al segundo daño o a otro ángulo',
  ),
  PhotoAngle.vinPlaca => const CarScanTarget(
    theta: 12,
    phi: 78,
    zone: Rect.fromLTRB(0.38, 0.46, 0.66, 0.68),
    hint: 'Enfoca el VIN en el parabrisas o la placa',
  ),
  PhotoAngle.contexto => const CarScanTarget(
    theta: 135,
    phi: 48,
    zone: Rect.fromLTRB(0.14, 0.20, 0.86, 0.84),
    hint: 'Aleja la cámara: auto, vía y señalización',
  ),
};

/// Extrae el PNG de la cadena que devuelve `model-viewer.toDataURL()`.
///
/// El WebView entrega el resultado como JSON (`"data:image/png;base64,..."`)
/// o como texto plano, según plataforma. Devuelve `null` si no es un PNG.
Uint8List? decodeModelViewerDataUrl(String raw) {
  var s = raw.trim();
  if (s.startsWith('"')) {
    try {
      final decoded = jsonDecode(s);
      if (decoded is! String) return null;
      s = decoded;
    } on FormatException {
      return null;
    }
  }
  const prefix = 'data:image/png;base64,';
  if (!s.startsWith(prefix)) return null;
  try {
    return base64Decode(s.substring(prefix.length));
  } on FormatException {
    return null;
  }
}

/// Guía de captura: el auto se muestra en verde y la foto se toma del propio
/// render 3D, sin abrir la cámara del teléfono.
///
/// Leyes: Doherty (el destello confirma al instante), Peak-End (confirmación
/// antes de usar la foto) y Fitts (obturador de 76 dp).
class CarScanScreen extends StatefulWidget {
  const CarScanScreen({super.key, required this.args});

  final CarScanArgs args;

  @override
  State<CarScanScreen> createState() => _CarScanScreenState();
}

class _CarScanScreenState extends State<CarScanScreen>
    with TickerProviderStateMixin {
  late final CarScanTarget _target = carScanTargetFor(widget.args.angle);

  /// Barrido de escaneo: entra una vez y se repite al pedir "reescanear".
  late final AnimationController _scan = AnimationController(
    vsync: this,
    duration: AppMotion.shimmer,
  )..forward();

  /// Pulso de la zona objetivo: Doherty (feedback < 400 ms) sin marear.
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppMotion.shimmer,
  )..repeat(reverse: true);

  /// Destello del obturador; arranca en 1 para quedar invisible en reposo.
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: AppMotion.normal,
    value: 1,
  );

  WebViewController? _web;
  bool _painted = false;
  bool _capturing = false;
  Uint8List? _shot;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _scan.stop();
      _scan.value = 1;
      _pulse.stop();
      _pulse.value = 0.0;
    } else {
      if (_scan.value == 0) _scan.forward();
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _scan.dispose();
    _pulse.dispose();
    _flash.dispose();
    super.dispose();
  }

  /// Pinta el modelo de verde en cuanto `model-viewer` expone la escena.
  Future<void> _paintGreen(WebViewController controller) async {
    for (var attempt = 0; attempt < 240; attempt++) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      try {
        final result = await controller.runJavaScriptReturningResult(_greenJs);
        if ('$result' == 'true' || '$result' == '"true"') {
          if (mounted) setState(() => _painted = true);
          return;
        }
      } catch (_) {
        // El visor todavía no cargó el modelo; se reintenta.
      }
    }
  }

  Future<void> _capture() async {
    final controller = _web;
    if (controller == null || _capturing) return;
    setState(() => _capturing = true);
    _flash.forward(from: 0);
    try {
      final raw = await controller.runJavaScriptReturningResult(_shotJs);
      final png = decodeModelViewerDataUrl(raw is String ? raw : '$raw');
      if (png == null) throw const FormatException('dataURL inválida');
      final flat = await _darken(png);
      if (!mounted) return;
      setState(() => _shot = flat ?? png);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo capturar el auto. Inténtalo otra vez.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  /// Aplana la transparencia del render sobre el fondo del visor.
  Future<Uint8List?> _darken(Uint8List png) async {
    ui.Image? source;
    ui.Image? out;
    try {
      final codec = await ui.instantiateImageCodec(png);
      source = (await codec.getNextFrame()).image;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final size = Size(source.width.toDouble(), source.height.toDouble());
      canvas.drawRect(Offset.zero & size, Paint()..color = ColoresVisor.fondo);
      canvas.drawImage(source, Offset.zero, Paint());
      out = await recorder.endRecording().toImage(source.width, source.height);
      final bytes = await out.toByteData(format: ui.ImageByteFormat.png);
      return bytes?.buffer.asUint8List();
    } catch (_) {
      return null;
    } finally {
      source?.dispose();
      out?.dispose();
    }
  }

  void _useShot() {
    final image = _shot;
    if (image == null) return;
    Navigator.of(context).pop(
      CasePhoto(
        angle: widget.args.angle,
        timestamp: DateTime.now(),
        latitude: widget.args.latitude,
        longitude: widget.args.longitude,
        accuracy: widget.args.accuracy,
        image: image,
      ),
    );
  }

  Future<void> _openCamera() async {
    final photo = await Navigator.of(context).pushNamed<CasePhoto>(
      Routes.camara,
      arguments: CapturaArgs(
        angulo: widget.args.angle,
        latitudRespaldo: widget.args.latitude,
        longitudRespaldo: widget.args.longitude,
      ),
    );
    if (!mounted || photo == null) return;
    Navigator.of(context).pop(photo);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final a = widget.args.angle;

    if (_shot != null) return _preview(text);

    return Scaffold(
      backgroundColor: ColoresVisor.fondo,
      appBar: AppBar(
        backgroundColor: ColoresVisor.transparente,
        foregroundColor: ColoresVisor.texto,
        title: const Text('Guía de captura'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: Center(
              child: Text(
                a.required ? 'Obligatoria' : 'Opcional',
                style: text.labelMedium?.copyWith(
                  color: ColoresVisor.textoSuave,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final h = constraints.maxHeight;
                  final zone = Rect.fromLTRB(
                    _target.zone.left * w,
                    _target.zone.top * h,
                    _target.zone.right * w,
                    _target.zone.bottom * h,
                  );
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: ModelViewer(
                          src: 'assets/models/carro.glb',
                          alt: 'Vehículo a inspeccionar, marcado en verde',
                          backgroundColor: ColoresVisor.fondo,
                          cameraOrbit: _target.cameraOrbit,
                          cameraControls: true,
                          disableTap: true,
                          disablePan: true,
                          autoRotate: false,
                          loading: Loading.eager,
                          interactionPrompt: InteractionPrompt.none,
                          shadowIntensity: 0.6,
                          exposure: 1.1,
                          onWebViewCreated: (controller) {
                            _web = controller;
                            unawaited(_paintGreen(controller));
                          },
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedBuilder(
                            animation: Listenable.merge([_scan, _pulse]),
                            builder: (context, _) => CustomPaint(
                              painter: _ScanPainter(
                                zone: zone,
                                sweep: _scan.value,
                                pulse: _pulse.value,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedBuilder(
                            animation: _flash,
                            builder: (context, _) => Opacity(
                              opacity: (1 - _flash.value) * 0.85,
                              child: const ColoredBox(
                                color: ColoresVisor.texto,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: AppSpacing.lg,
                        top: AppSpacing.sm,
                        child: ListenableBuilder(
                          listenable: _scan,
                          builder: (context, _) => _badge(
                            icon: Icons.center_focus_strong,
                            label: _scan.isAnimating
                                ? 'Escaneando el vehículo…'
                                : 'Zona a fotografiar',
                          ),
                        ),
                      ),
                      Positioned(
                        left: (zone.left + zone.right) / 2 - 74,
                        top: (zone.top - 44)
                            .clamp(AppSpacing.huge + 8, h - 8)
                            .toDouble(),
                        child: SizedBox(
                          width: 148,
                          child: Center(
                            child: _badge(
                              icon: a.icon,
                              label: a.label,
                              strong: true,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
              ),
              decoration: const BoxDecoration(
                color: ColoresVisor.panel,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppRadius.lg),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          a.label,
                          style: text.titleLarge?.copyWith(
                            color: ColoresVisor.texto,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          _scan.forward(from: 0);
                          if (!_painted && _web != null) {
                            unawaited(_paintGreen(_web!));
                          }
                        },
                        tooltip: 'Reescanear',
                        icon: const Icon(
                          Icons.refresh,
                          color: ColoresVisor.texto,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    _target.hint,
                    style: text.bodyMedium?.copyWith(
                      color: ColoresVisor.textoSuave,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _web == null
                                  ? 'La captura del auto 3D requiere la app móvil.'
                                  : 'Toca el obturador: la foto se toma de esta '
                                        'vista en verde.',
                              style: text.bodySmall?.copyWith(
                                color: ColoresVisor.textoSuave,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            TextButton.icon(
                              onPressed: _openCamera,
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                foregroundColor: ColoresVisor.guia,
                                minimumSize: const Size(0, AppTouch.min),
                                alignment: Alignment.centerLeft,
                              ),
                              icon: const Icon(Icons.photo_library_outlined),
                              label: const Text('Usar cámara real o galería'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      _shutter(),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _preview(TextTheme text) {
    final image = _shot!;
    return Scaffold(
      backgroundColor: ColoresVisor.fondo,
      appBar: AppBar(
        backgroundColor: ColoresVisor.transparente,
        foregroundColor: ColoresVisor.texto,
        title: const Text('Confirmar foto'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Center(
                  child: ClipRRect(
                    borderRadius: AppRadius.lgAll,
                    child: Image.memory(
                      image,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
              ),
              decoration: const BoxDecoration(
                color: ColoresVisor.panel,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppRadius.lg),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.args.angle.label} · foto del vehículo en verde',
                    style: text.titleMedium?.copyWith(
                      color: ColoresVisor.texto,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Revísala antes de usarla. Si el encuadre no sirve, repite.',
                    style: text.bodySmall?.copyWith(
                      color: ColoresVisor.textoSuave,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            _scan.forward(from: 0);
                            setState(() => _shot = null);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: ColoresVisor.texto,
                            side: const BorderSide(
                              color: ColoresVisor.textoTenue,
                            ),
                          ),
                          icon: const Icon(Icons.replay),
                          label: const Text('Repetir'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _useShot,
                          style: FilledButton.styleFrom(
                            backgroundColor: ColoresVisor.guia,
                            foregroundColor: ColoresVisor.fondo,
                          ),
                          icon: const Icon(Icons.check),
                          label: const Text('Usar foto'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shutter() {
    final ready = _web != null && !_capturing;
    return Semantics(
      button: true,
      label: 'Tomar foto del vehículo',
      child: Tooltip(
        message: 'Tomar foto',
        child: Material(
          color: ColoresVisor.transparente,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: ready ? _capture : null,
            child: Container(
              width: 76,
              height: 76,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ColoresVisor.texto, width: 3),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ready ? ColoresVisor.guia : ColoresVisor.apagado,
                ),
                child: Center(
                  child: _capturing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: ColoresVisor.fondo,
                          ),
                        )
                      : const Icon(
                          Icons.photo_camera,
                          color: ColoresVisor.fondo,
                          size: 30,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _badge({
    required IconData icon,
    required String label,
    bool strong = false,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: strong ? ColoresVisor.guia : ColoresVisor.velo,
      borderRadius: AppRadius.pillAll,
      border: Border.all(
        color: ColoresVisor.guia.withValues(alpha: strong ? 1 : 0.6),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 15,
          color: strong ? ColoresVisor.fondo : ColoresVisor.guia,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: strong ? ColoresVisor.fondo : ColoresVisor.guia,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Pinta el único material del GLB de verde mate y quita la textura.
/// Devuelve `true` cuando la escena ya existía; si no, se reintenta.
const _greenJs = '''
(() => {
 try {
  const mv = document.querySelector('model-viewer');
  if (!mv || !mv.model) return false;
  const mats = mv.model.materials;
  if (!mats || !mats.length) return false;
  mats.forEach((m) => {
    const pbr = m.pbrMetallicRoughness;
    if (pbr && pbr.baseColorTexture) pbr.baseColorTexture.setTexture(null);
    if (pbr && pbr.setBaseColorFactor) pbr.setBaseColorFactor([0.18, 0.56, 0.36, 1]);
    if (m.setEmissiveFactor) m.setEmissiveFactor([0.04, 0.12, 0.07]);
  });
  return true;
 } catch (e) { return 'EX:' + (e && e.message ? e.message : String(e)); }
})()
''';

const _shotJs = "document.querySelector('model-viewer').toDataURL('image/png')";

class _ScanPainter extends CustomPainter {
  _ScanPainter({required this.zone, required this.sweep, required this.pulse});

  final Rect zone;
  final double sweep;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(zone, const Radius.circular(10));

    // Relleno tenue: la zona se lee sin tapar el daño.
    canvas.drawRRect(
      rr,
      Paint()..color = ColoresVisor.guia.withValues(alpha: 0.10 + 0.10 * pulse),
    );

    // Borde blanco + esquinas tipo visor sobre el auto ya verde.
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = ColoresVisor.textoMedio,
    );
    final corner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..color = ColoresVisor.texto;
    const c = 18.0;
    for (final (p, dx, dy) in [
      (zone.topLeft, 1.0, 1.0),
      (zone.topRight, -1.0, 1.0),
      (zone.bottomLeft, 1.0, -1.0),
      (zone.bottomRight, -1.0, -1.0),
    ]) {
      canvas.drawLine(p, p + Offset(c * dx, 0), corner);
      canvas.drawLine(p, p + Offset(0, c * dy), corner);
      canvas.drawCircle(p, 2.2, Paint()..color = ColoresVisor.texto);
    }

    // Línea de barrido mientras se "escanea".
    if (sweep < 1) {
      final y = zone.top + zone.height * Curves.easeInOut.transform(sweep);
      canvas.drawRect(
        Rect.fromLTRB(zone.left, y - 24, zone.right, y),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ColoresVisor.guia.withValues(alpha: 0),
              ColoresVisor.guia.withValues(alpha: 0.18),
            ],
          ).createShader(Rect.fromLTRB(zone.left, y - 24, zone.right, y)),
      );
      canvas.drawLine(
        Offset(zone.left, y),
        Offset(zone.right, y),
        Paint()
          ..color = ColoresVisor.guia
          ..strokeWidth = 2
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
  }

  @override
  bool shouldRepaint(_ScanPainter old) =>
      old.sweep != sweep || old.pulse != pulse || old.zone != zone;
}
