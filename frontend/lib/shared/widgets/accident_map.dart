import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';

/// Mapa del siniestro con teselas reales de OpenStreetMap.
///
/// Leyes aplicadas:
/// - Von Restorff: las teselas se desaturan y el marcador queda como único
///   elemento saturado de la tarjeta; el ojo va directo a la ubicación.
/// - Región común: dirección y coordenadas viven dentro del mismo borde
///   redondeado que el mapa, sin cajas flotantes sueltas.
/// - Fitts: los botones de zoom son de 48dp aunque el ícono sea menor.
class AccidentMap extends StatefulWidget {
  const AccidentMap({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.address,
    this.height = 190,
    this.accuracyMeters,
  });

  final double latitude;
  final double longitude;
  final String address;
  final double height;
  final double? accuracyMeters;

  @override
  State<AccidentMap> createState() => _AccidentMapState();
}

class _AccidentMapState extends State<AccidentMap> {
  final _map = MapController();
  final _tilesFailed = ValueNotifier(false);

  LatLng get _point => LatLng(widget.latitude, widget.longitude);

  @override
  void dispose() {
    _map.dispose();
    _tilesFailed.dispose();
    super.dispose();
  }

  void _zoomBy(double delta) {
    final camera = _map.camera;
    _map.move(camera.center, (camera.zoom + delta).clamp(3.0, 18.5));
  }

  Future<void> _copyCoords() async {
    await Clipboard.setData(
      ClipboardData(text: formatCoords(widget.latitude, widget.longitude)),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Coordenadas copiadas')));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final accuracy = widget.accuracyMeters;

    return ClipRRect(
      borderRadius: AppRadius.lgAll,
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            Positioned.fill(
              child: FlutterMap(
                mapController: _map,
                options: MapOptions(
                  initialCenter: _point,
                  initialZoom: 16,
                  minZoom: 3,
                  maxZoom: 18.5,
                  backgroundColor: AppColors.surfaceMuted,
                  interactionOptions: const InteractionOptions(
                    flags:
                        InteractiveFlag.drag |
                        InteractiveFlag.pinchZoom |
                        InteractiveFlag.doubleTapZoom,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'app.claimar',
                    maxNativeZoom: 19,
                    tileBuilder: (context, tileWidget, tile) =>
                        ColorFiltered(colorFilter: _mapTone, child: tileWidget),
                    errorTileCallback: (_, _, _) => _tilesFailed.value = true,
                  ),
                  if (accuracy != null)
                    CircleLayer(
                      circles: [
                        CircleMarker(
                          point: _point,
                          radius: accuracy,
                          useRadiusInMeter: true,
                          color: AppColors.primary.withValues(alpha: 0.10),
                          borderColor: AppColors.primary.withValues(
                            alpha: 0.45,
                          ),
                          borderStrokeWidth: 2,
                        ),
                      ],
                    ),
                  MarkerLayer(
                    markers: [Marker(point: _point, child: const _CarPin())],
                  ),
                ],
              ),
            ),
            Positioned(
              right: AppSpacing.sm,
              top: AppSpacing.sm,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.82),
                  borderRadius: AppRadius.smAll,
                ),
                child: Text(
                  '© OpenStreetMap contributors',
                  style: text.labelSmall?.copyWith(
                    color: AppColors.inkMuted,
                    fontSize: 9,
                  ),
                ),
              ),
            ),
            Positioned(
              left: AppSpacing.sm,
              top: AppSpacing.sm,
              child: _glass(
                child: ValueListenableBuilder<bool>(
                  valueListenable: _tilesFailed,
                  builder: (context, failed, _) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        failed ? Icons.cloud_off : Icons.gps_fixed,
                        size: 14,
                        color: failed ? AppColors.warning : AppColors.success,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        failed
                            ? 'Sin conexión · mapa sin teselas'
                            : accuracy == null
                            ? 'Ubicación del siniestro'
                            : 'GPS ±${accuracy.round()} m',
                        style: text.labelMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: AppSpacing.sm,
              top: 32,
              child: Column(
                children: [
                  _ZoomButton(icon: Icons.add, onTap: () => _zoomBy(1)),
                  const SizedBox(height: AppSpacing.xs),
                  _ZoomButton(icon: Icons.remove, onTap: () => _zoomBy(-1)),
                ],
              ),
            ),
            Positioned(
              left: AppSpacing.sm,
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: _glass(
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            formatCoords(widget.latitude, widget.longitude),
                            style: text.labelSmall?.copyWith(
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _copyCoords,
                      tooltip: 'Copiar coordenadas',
                      iconSize: 18,
                      icon: const Icon(Icons.copy, color: AppColors.inkMuted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glass({required Widget child}) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      color: AppColors.surface.withValues(alpha: 0.94),
      borderRadius: AppRadius.mdAll,
      border: Border.all(color: AppColors.border),
      boxShadow: [
        BoxShadow(
          color: AppColors.ink.withValues(alpha: 0.10),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

/// Desaturación leve: OSM conserva su lectura (calles, parques) pero deja de
/// competir con el marcador. Saturación 0.55 + brillo 8.
const _mapTone = ColorFilter.matrix(<double>[
  0.646, 0.322, 0.032, 0, 8, //
  0.096, 0.872, 0.032, 0, 8, //
  0.096, 0.322, 0.582, 0, 8, //
  0, 0, 0, 1, 0, //
]);

class _CarPin extends StatelessWidget {
  const _CarPin();

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.primary,
      border: Border.all(color: AppColors.surface, width: 3),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.40),
          blurRadius: 12,
          spreadRadius: 2,
        ),
      ],
    ),
    child: const Icon(
      Icons.directions_car_filled,
      size: 19,
      color: AppColors.surface,
    ),
  );
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface.withValues(alpha: 0.94),
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
    elevation: 1,
    child: InkWell(
      onTap: onTap,
      borderRadius: AppRadius.smAll,
      child: SizedBox(
        width: AppTouch.min,
        height: AppTouch.min,
        child: Icon(icon, size: 20, color: AppColors.ink),
      ),
    ),
  );
}
