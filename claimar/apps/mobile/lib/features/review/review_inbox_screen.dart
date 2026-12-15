import 'package:flutter/material.dart';

import '../../app/router/app_router.dart';
import '../../core/constants/enums.dart';
import '../../design_system/theme/tema_app.dart';
import '../../design_system/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../shared/models/mock_repository.dart';
import '../../shared/models/models.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/stitch_widgets.dart';

/// Bandeja del perito inspector (Stitch: "Bandeja de revisión · Perito").
///
/// Reclamos de autoinspección que esperan revisión, ordenados por prioridad
/// (severidad, alertas, cobertura dudosa).
class ReviewInboxScreen extends StatefulWidget {
  const ReviewInboxScreen({super.key});

  @override
  State<ReviewInboxScreen> createState() => _ReviewInboxScreenState();
}

enum _Filter { todos, urgentes, alertas }

class _ReviewInboxScreenState extends State<ReviewInboxScreen> {
  final _repo = MockRepository.instance;
  _Filter _filter = _Filter.todos;
  String _query = '';

  bool _isUrgent(ClaimCase c) => (c.severityIa?.level ?? 0) >= 3;

  List<ClaimCase> _apply(List<ClaimCase> all) {
    final q = _query.trim().toLowerCase();
    return all.where((c) {
      if (_filter == _Filter.urgentes && !_isUrgent(c)) return false;
      if (_filter == _Filter.alertas && c.fraudFlags.isEmpty) return false;
      if (q.isEmpty) return true;
      return c.vehicle.plate.toLowerCase().contains(q) ||
          c.caseNumber.toLowerCase().contains(q) ||
          c.vehicle.vin.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: const Row(
          children: [
            BrandMark(size: 40),
            SizedBox(width: AppSpacing.md),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: BrandTitle(subtitle: 'Forense'),
              ),
            ),
          ],
        ),
        actions: [
          ListenableBuilder(
            listenable: _repo,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.only(right: AppSpacing.lg),
              child: _repo.offlineMode
                  ? Pill(label: 'OFFLINE', color: context.estados.aviso)
                  : Pill(label: 'ONLINE', color: context.estados.exito),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _repo,
          builder: (context, _) {
            final all = _repo.pendingReviews;
            final items = _apply(all);
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                _InspectorHeader(
                  name: _repo.currentUser?.fullName ?? 'Perito',
                  pending: all.length,
                  alerts: all.where((c) => c.fraudFlags.isNotEmpty).length,
                  syncPercent: _repo.cases.isEmpty
                      ? 1
                      : _repo.cases.where((c) => c.synced).length /
                            _repo.cases.length,
                ),
                AppSpacing.gapMd,
                SearchBar(
                  hintText: 'Buscar por VIN, placa o siniestro',
                  leading: const Icon(Icons.search),
                  elevation: const WidgetStatePropertyAll(0),
                  onChanged: (v) => setState(() => _query = v),
                ),
                AppSpacing.gapMd,
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _chip('Todos (${all.length})', _Filter.todos),
                      _chip(
                        'Urgente / Grave (${all.where(_isUrgent).length})',
                        _Filter.urgentes,
                      ),
                      _chip(
                        'Alertas (${all.where((c) => c.fraudFlags.isNotEmpty).length})',
                        _Filter.alertas,
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapMd,
                if (items.isEmpty)
                  const _Empty()
                else
                  for (final c in items) ...[
                    _ReviewCard(item: c),
                    AppSpacing.gapMd,
                  ],
                const _FieldInspectionCard(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _chip(String label, _Filter f) => Padding(
    padding: const EdgeInsets.only(right: AppSpacing.sm),
    child: ChoiceChip(
      label: Text(label),
      selected: _filter == f,
      onSelected: (_) => setState(() => _filter = f),
    ),
  );
}

class _InspectorHeader extends StatelessWidget {
  const _InspectorHeader({
    required this.name,
    required this.pending,
    required this.alerts,
    required this.syncPercent,
  });

  final String name;
  final int pending;
  final int alerts;
  final double syncPercent;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: AppSpacing.card,
      decoration: BoxDecoration(
        color: context.colores.surfaceContainerLow,
        borderRadius: AppRadius.lgAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GUARDIÁN FORENSE ACTIVO',
            style: text.labelSmall?.copyWith(color: context.estados.exito),
          ),
          Text(name, style: text.headlineSmall),
          Text(
            'Perito inspector',
            style: text.bodySmall?.copyWith(
              color: context.colores.onSurfaceVariant,
            ),
          ),
          AppSpacing.gapMd,
          // Ley de Miller: tres indicadores, no más.
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: 'Por validar',
                  value: '$pending',
                  color: context.colores.primary,
                  icon: Icons.pending_actions,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: MetricTile(
                  label: 'Alertas',
                  value: '$alerts',
                  color: context.estados.peligro,
                  icon: Icons.gpp_maybe_outlined,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: MetricTile(
                  label: 'Sync',
                  value: percent(syncPercent),
                  color: context.estados.exito,
                  icon: Icons.cloud_done_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.item});

  final ClaimCase item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sev = item.severityIa;
    final cov = item.coverageIa;
    final hasAlert = item.fraudFlags.isNotEmpty;
    void review() =>
        Navigator.pushNamed(context, Routes.revisar, arguments: item.id);
    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: context.colores.primary,
                    borderRadius: AppRadius.smAll,
                  ),
                  child: Text(
                    item.caseNumber,
                    style: text.labelMedium?.copyWith(
                      color: context.colores.onPrimary,
                    ),
                  ),
                ),
                Text(
                  'Recibido ${timeAgo(item.accidentDateTime)}',
                  style: text.bodySmall?.copyWith(
                    color: context.colores.onSurfaceVariant,
                  ),
                ),
                if (hasAlert)
                  Pill(
                    label: 'Alerta de fraude',
                    color: context.estados.peligro,
                    icon: Icons.gpp_maybe_outlined,
                  )
                else if (sev != null)
                  Pill(
                    label:
                        '${sev.label} (${percent(item.severityConfidence ?? 0)})',
                    color: context.estados.severidad(sev),
                    icon: Icons.warning_amber_rounded,
                  ),
              ],
            ),
            AppSpacing.gapSm,
            Wrap(
              spacing: AppSpacing.md,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(item.vehicle.plate, style: text.headlineSmall),
                Text(
                  item.vehicle.description,
                  style: text.bodyMedium?.copyWith(
                    color: context.colores.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Text(
              '${item.accidentType.label} · ${item.reportedByName ?? 'Asegurado'}',
              style: text.bodySmall?.copyWith(
                color: context.colores.onSurfaceVariant,
              ),
            ),
            AppSpacing.gapMd,
            Row(
              children: [
                SizedBox(
                  width: 96,
                  height: 72,
                  child: PhotoThumb(
                    angle: PhotoAngle.detalle1,
                    photo: item.photoFor(PhotoAngle.detalle1),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: MetricTile(
                    label: 'Sugerencia IA',
                    value: cov?.label ?? 'Pendiente',
                    color:
                        (cov == null ? null : context.estados.cobertura(cov)) ??
                        context.colores.onSurfaceVariant,
                    caption: '${item.photos.length}/7 ángulos',
                  ),
                ),
              ],
            ),
            if (item.damages.isNotEmpty) ...[
              AppSpacing.gapMd,
              Text(
                'DAÑOS DETECTADOS (VISIÓN COMPUTACIONAL)',
                style: text.labelSmall?.copyWith(
                  color: context.colores.onSurfaceVariant,
                ),
              ),
              AppSpacing.gapXs,
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final d in item.damages)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: context.estados.relleno(d.severity),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            '${d.part.label} ${percent(d.confidence)}',
                            style: text.bodySmall,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
            if (hasAlert) ...[
              AppSpacing.gapMd,
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: context.estados.peligroSuave,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final f in item.fraudFlags)
                      Text(
                        fraudFlagLabels[f] ?? f,
                        style: text.bodySmall?.copyWith(
                          color: context.estados.peligro,
                        ),
                      ),
                  ],
                ),
              ),
            ],
            AppSpacing.gapMd,
            // Una acción primaria (revisar) y una secundaria (AR).
            // LayoutBuilder: se mide el ancho real de la tarjeta, no el de la
            // pantalla. Bajo 420 dp los dos botones no caben lado a lado sin
            // cortar el texto (y menos con la letra grande), así que se
            // apilan; desde 420 van en fila.
            LayoutBuilder(
              builder: (context, c) {
                final revisar = FilledButton.icon(
                  onPressed: review,
                  icon: const Icon(Icons.gavel),
                  label: const Text('Revisar y dictaminar'),
                );
                final ar = FilledButton.tonalIcon(
                  onPressed: item.damages.isEmpty
                      ? null
                      : () => Navigator.pushNamed(
                          context,
                          Routes.ar,
                          arguments: item.id,
                        ),
                  icon: const Icon(Icons.view_in_ar),
                  label: const Text('Inspeccionar AR'),
                );
                if (c.maxWidth < 420) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [revisar, AppSpacing.gapSm, ar],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: revisar),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: ar),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Acceso a la inspección en campo (Fase 2).
class _FieldInspectionCard extends StatelessWidget {
  const _FieldInspectionCard();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: AppSpacing.card,
      decoration: BoxDecoration(
        color: context.colores.primary,
        borderRadius: AppRadius.lgAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'MODO FORENSE TERRENO',
            style: text.labelSmall?.copyWith(
              color: context.colores.secondaryContainer,
            ),
          ),
          AppSpacing.gapXs,
          Text(
            'Iniciar inspección presencial',
            style: text.titleLarge?.copyWith(color: context.colores.onPrimary),
          ),
          Text(
            'Captura guiada en el lugar, también sin conexión.',
            style: text.bodyMedium?.copyWith(
              color: context.colores.secondaryContainer,
            ),
          ),
          AppSpacing.gapMd,
          FilledButton.icon(
            onPressed: () => Navigator.pushNamed(context, Routes.nuevoCaso),
            style: FilledButton.styleFrom(
              backgroundColor: context.estados.emergencia,
              foregroundColor: context.estados.sobreEmergencia,
            ),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('Cámara guiada'),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Column(
        children: [
          Icon(Icons.task_alt, size: 56, color: context.estados.exito),
          AppSpacing.gapSm,
          Text(
            'No hay reclamos pendientes con este filtro',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
