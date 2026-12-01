import 'package:flutter/material.dart';

import '../../tema/tema_app.dart';
import '../../core/constants/enums.dart';
import '../../shared/models/models.dart';

/// Cámara guiada simulada: silueta del vehículo, ángulo actual y
/// validaciones (GPS, hora, orientación). Devuelve un [CasePhoto].
class GuidedCameraScreen extends StatefulWidget {
  const GuidedCameraScreen({super.key, required this.angle});

  final PhotoAngle angle;

  @override
  State<GuidedCameraScreen> createState() => _GuidedCameraScreenState();
}

class _GuidedCameraScreenState extends State<GuidedCameraScreen> {
  bool _gpsOk = false;
  bool _timeOk = false;
  bool _orientationOk = false;
  bool _flash = false;
  bool _flashOn = false;

  @override
  void initState() {
    super.initState();
    _runChecks();
  }

  Future<void> _runChecks() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _gpsOk = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => _timeOk = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _orientationOk = true);
  }

  bool get _ready => _gpsOk && _timeOk && _orientationOk;

  CasePhoto _photo({required bool gallery}) => CasePhoto(
    angle: widget.angle,
    timestamp: DateTime.now(),
    latitude: -3.99313,
    longitude: -79.20422,
    accuracy: gallery ? 35 : 8,
    fromGallery: gallery,
  );

  Future<void> _capture() async {
    setState(() => _flash = true);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;
    Navigator.pop(context, _photo(gallery: false));
  }

  Future<void> _fromGallery() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Foto de galería'),
        content: const Text(
          'Las fotos de galería se marcan para revisión porque sus metadatos '
          '(GPS y hora) no se verifican en el momento. ¿Continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Usar foto'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      Navigator.pop(context, _photo(gallery: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.angle;
    return Scaffold(
      backgroundColor: ColoresVisor.fondo,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // "Vista previa" simulada
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    ColoresVisor.panelClaro,
                    ColoresVisor.fondo,
                    ColoresVisor.panelClaro,
                  ],
                ),
              ),
            ),
            CustomPaint(painter: _SilhouettePainter(_ready)),
            SafeArea(
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: ColoresVisor.texto,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              a.label,
                              style: const TextStyle(
                                color: ColoresVisor.texto,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              a.description,
                              style: const TextStyle(
                                color: ColoresVisor.textoSuave,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          _flashOn ? Icons.flash_on : Icons.flash_off,
                          color: ColoresVisor.texto,
                        ),
                        onPressed: () => setState(() => _flashOn = !_flashOn),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _check('GPS ±8 m', _gpsOk),
                      _check('Hora verificada', _timeOk),
                      _check('Orientación', _orientationOk),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    _ready
                        ? 'Encuadra el vehículo dentro de la silueta'
                        : 'Validando sensores…',
                    style: const TextStyle(color: ColoresVisor.texto),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton.filledTonal(
                          iconSize: 28,
                          onPressed: _fromGallery,
                          icon: const Icon(Icons.photo_library_outlined),
                          tooltip: 'Galería',
                        ),
                        GestureDetector(
                          onTap: _ready ? _capture : null,
                          child: Container(
                            width: 78,
                            height: 78,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: ColoresVisor.texto,
                                width: 4,
                              ),
                            ),
                            padding: const EdgeInsets.all(5),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _ready
                                    ? ColoresVisor.texto
                                    : ColoresVisor.apagado,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 56),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: _flash ? 1 : 0,
                duration: const Duration(milliseconds: 120),
                child: const ColoredBox(color: ColoresVisor.texto),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _check(String label, bool ok) => Chip(
    visualDensity: VisualDensity.compact,
    backgroundColor: ColoresVisor.velo,
    side: BorderSide.none,
    avatar: ok
        ? const Icon(Icons.check_circle, color: ColoresVisor.guia, size: 18)
        : const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: ColoresVisor.texto,
            ),
          ),
    label: Text(
      label,
      style: const TextStyle(color: ColoresVisor.texto, fontSize: 12),
    ),
  );
}

/// Silueta lateral de un auto como guía de encuadre.
class _SilhouettePainter extends CustomPainter {
  _SilhouettePainter(this.ready);

  final bool ready;

  @override
  void paint(Canvas canvas, Size size) {
    final color = ready ? ColoresVisor.guia : ColoresVisor.textoSuave;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final w = size.width * 0.85;
    final h = w * 0.38;
    final left = (size.width - w) / 2;
    final top = size.height * 0.42 - h / 2;

    final body = Path()
      ..moveTo(left, top + h * 0.75)
      ..lineTo(left, top + h * 0.45)
      ..quadraticBezierTo(
        left + w * 0.02,
        top + h * 0.35,
        left + w * 0.15,
        top + h * 0.32,
      )
      ..lineTo(left + w * 0.3, top + h * 0.05)
      ..lineTo(left + w * 0.68, top + h * 0.05)
      ..lineTo(left + w * 0.82, top + h * 0.32)
      ..quadraticBezierTo(left + w, top + h * 0.38, left + w, top + h * 0.55)
      ..lineTo(left + w, top + h * 0.75)
      ..close();
    canvas.drawPath(body, paint);
    canvas.drawCircle(Offset(left + w * 0.22, top + h * 0.78), h * 0.17, paint);
    canvas.drawCircle(Offset(left + w * 0.78, top + h * 0.78), h * 0.17, paint);

    // Marco de encuadre con esquinas
    final frame = Rect.fromLTWH(left - 12, top - 24, w + 24, h + 60);
    const c = 28.0;
    final corner = Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    for (final p in [
      [frame.topLeft, const Offset(c, 0), const Offset(0, c)],
      [frame.topRight, const Offset(-c, 0), const Offset(0, c)],
      [frame.bottomLeft, const Offset(c, 0), const Offset(0, -c)],
      [frame.bottomRight, const Offset(-c, 0), const Offset(0, -c)],
    ]) {
      canvas.drawLine(p[0], p[0] + p[1], corner);
      canvas.drawLine(p[0], p[0] + p[2], corner);
    }
  }

  @override
  bool shouldRepaint(_SilhouettePainter old) => old.ready != ready;
}
