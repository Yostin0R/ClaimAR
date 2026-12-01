import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../shared/data/mock_repository.dart';
import '../../shared/models/models.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/stitch_widgets.dart';

/// Lista de reclamos/casos (Stitch: "Mis reclamos · Asegurado").
///
/// Para el asegurado es su inicio: saludo, póliza activa y la llamada a
/// reportar. Para el personal interno es la lista con búsqueda.
class CasesListScreen extends StatefulWidget {
  const CasesListScreen({super.key});

  @override
  State<CasesListScreen> createState() => _CasesListScreenState();
}

class _CasesListScreenState extends State<CasesListScreen> {
  final _repo = MockRepository.instance;
  CaseStatus? _filter;
  String _query = '';

  static const _filters = [
    CaseStatus.asignado,
    CaseStatus.enProgreso,
    CaseStatus.pendienteRevision,
    CaseStatus.visitaProgramada,
    CaseStatus.revisado,
  ];

  List<ClaimCase> get _visible {
    final q = _query.trim().toLowerCase();
    return _repo.visibleCases.where((c) {
      if (_filter != null && c.status != _filter) return false;
      if (q.isEmpty) return true;
      return c.vehicle.plate.toLowerCase().contains(q) ||
          c.caseNumber.toLowerCase().contains(q) ||
          c.vehicle.description.toLowerCase().contains(q);
    }).toList();
  }

  void _report() => Navigator.pushNamed(context, Routes.nuevoCaso);

  @override
  Widget build(BuildContext context) {
    final isInspector = _repo.currentUser?.role == UserRole.inspector;
    final isAsegurado = _repo.isAsegurado;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Row(
          children: [
            const BrandMark(size: 40),
            const SizedBox(width: AppSpacing.md),
            BrandTitle(subtitle: isAsegurado ? 'Asegurados' : 'Forense'),
          ],
        ),
      ),
      // El asegurado tiene la llamada naranja en el contenido (una sola
      // acción primaria, ley de Von Restorff); el inspector mantiene el FAB.
      floatingActionButton: isInspector
          ? FloatingActionButton.extended(
              onPressed: _report,
              icon: const Icon(Icons.add_a_photo),
              label: const Text('Nuevo siniestro'),
            )
          : null,
      body: ListenableBuilder(
        listenable: _repo,
        builder: (context, _) {
          final items = _visible;
          return RefreshIndicator(
            onRefresh: () =>
                Future<void>.delayed(const Duration(milliseconds: 900)),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                96,
              ),
              children: [
                if (isAsegurado) ...[
                  _Greeting(name: _repo.currentUser?.fullName ?? ''),
                  AppSpacing.gapMd,
                  for (final p in _repo.myPolicies.take(1))
                    _PolicyStrip(policy: p),
                  AppSpacing.gapMd,
                  _ReportCallout(onTap: _report),
                  AppSpacing.gapLg,
                ] else ...[
                  SearchBar(
                    hintText: 'Buscar por placa o número de caso',
                    leading: const Icon(Icons.search),
                    elevation: const WidgetStatePropertyAll(0),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  AppSpacing.gapMd,
                ],
                _FilterChips(
                  filters: _filters,
                  selected: _filter,
                  countOf: (s) => _repo.visibleCases
                      .where((c) => s == null || c.status == s)
                      .length,
                  onSelected: (s) => setState(() => _filter = s),
                ),
                AppSpacing.gapMd,
                if (items.isEmpty)
                  const _EmptyState()
                else
                  for (final c in items) ...[
                    _ClaimCard(item: c),
                    AppSpacing.gapMd,
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bienvenido de vuelta',
          style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        Text('Hola, $name', style: text.headlineSmall),
      ],
    );
  }
}

class _PolicyStrip extends StatelessWidget {
  const _PolicyStrip({required this.policy});

  final Policy policy;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 10, color: AppColors.successFill),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Póliza ${policy.plan}', style: text.titleSmall),
                Text(
                  'Nº ${policy.number} · ${policy.vehicle.plate}',
                  style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
          const Pill(label: 'Activa', color: AppColors.success),
        ],
      ),
    );
  }
}

/// Llamada a reportar (Stitch: tarjeta naranja "¿Tuviste un incidente?").
class _ReportCallout extends StatelessWidget {
  const _ReportCallout({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: AppSpacing.card,
      decoration: const BoxDecoration(
        borderRadius: AppRadius.lgAll,
        gradient: LinearGradient(
          colors: [AppColors.emergency, Color(0xFFC2410C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AUTOINSPECCIÓN EN MENOS DE 5 MIN',
            style: text.labelSmall?.copyWith(color: Colors.white),
          ),
          AppSpacing.gapXs,
          Text(
            '¿Tuviste un incidente vehicular?',
            style: text.titleLarge?.copyWith(color: Colors.white),
          ),
          Text(
            'Guía paso a paso con fotos y análisis de daños.',
            style: text.bodyMedium?.copyWith(color: Colors.white),
          ),
          AppSpacing.gapMd,
          FilledButton.icon(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.emergency,
              minimumSize: const Size.fromHeight(AppTouch.min),
            ),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('Reportar nuevo siniestro'),
          ),
        ],
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.filters,
    required this.selected,
    required this.countOf,
    required this.onSelected,
  });

  final List<CaseStatus> filters;
  final CaseStatus? selected;
  final int Function(CaseStatus?) countOf;
  final ValueChanged<CaseStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, CaseStatus? s) => Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: ChoiceChip(
        label: Text('$label ${countOf(s)}'),
        selected: selected == s,
        onSelected: (_) => onSelected(s),
      ),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          chip('Todos', null),
          for (final s in filters)
            if (countOf(s) > 0) chip(s.label, s),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.huge),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined, size: 56, color: AppColors.inkMuted),
          AppSpacing.gapSm,
          Text(
            'No hay reclamos con este filtro',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

/// Paso del proceso según el estado (Stitch: "Paso 3 de 4").
int claimStep(ClaimCase c) => switch (c.status) {
  CaseStatus.asignado => 0,
  CaseStatus.enProgreso => 1,
  CaseStatus.pendienteRevision => c.hasAnalysis ? 2 : 1,
  CaseStatus.visitaProgramada => 2,
  CaseStatus.revisado => 3,
  CaseStatus.cerrado || CaseStatus.cancelado => 4,
};

const claimSteps = ['Ingreso', 'Análisis IA', 'Perito', 'Resolución'];

class _ClaimCard extends StatelessWidget {
  const _ClaimCard({required this.item});

  final ClaimCase item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sev = item.effectiveSeverity;
    final cov = item.effectiveCoverage;
    void open() =>
        Navigator.pushNamed(context, Routes.detalleCaso, arguments: item.id);
    return Card(
      child: InkWell(
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Acento superior con el color de la severidad (Semejanza).
            Container(height: 4, color: sev?.fill ?? AppColors.border),
            Padding(
              padding: AppSpacing.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.caseNumber, style: text.titleMedium),
                            Text(
                              'Placa ${item.vehicle.plate} · '
                              '${formatDateTime(item.accidentDateTime)}',
                              style: text.bodySmall?.copyWith(
                                color: AppColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Pill(label: item.status.label, color: item.status.color),
                    ],
                  ),
                  AppSpacing.gapXs,
                  Text(
                    '${item.vehicle.description} · ${item.accidentType.label}',
                    style: text.bodyMedium,
                  ),
                  AppSpacing.gapMd,
                  Row(
                    children: [
                      Expanded(
                        child: MetricTile(
                          label: 'Severidad IA',
                          icon: Icons.warning_amber_rounded,
                          value: sev?.label ?? 'Pendiente',
                          color: sev?.color ?? AppColors.inkMuted,
                          caption:
                              item.review == null &&
                                  item.severityConfidence != null
                              ? '${percent(item.severityConfidence!)} conf.'
                              : item.review != null
                              ? 'Validado por perito'
                              : null,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: MetricTile(
                          label: 'Diagnóstico póliza',
                          icon: Icons.verified_user_outlined,
                          value: cov == null
                              ? 'Pendiente'
                              : cov.label.replaceFirst('Probablemente ', ''),
                          color: cov?.color ?? AppColors.inkMuted,
                          caption: cov == null
                              ? null
                              : item.review == null
                              ? 'Sugerencia IA'
                              : 'Validado por perito',
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gapMd,
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Paso ${(claimStep(item) + 1).clamp(1, 4)} de 4',
                          style: text.titleSmall,
                        ),
                      ),
                      if (!item.synced)
                        const Pill(
                          label: 'Sin sincronizar',
                          color: AppColors.warning,
                          icon: Icons.cloud_upload_outlined,
                        ),
                    ],
                  ),
                  AppSpacing.gapSm,
                  StepProgress(steps: claimSteps, current: claimStep(item)),
                  AppSpacing.gapMd,
                  FilledButton.icon(
                    onPressed: open,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(AppTouch.min),
                    ),
                    icon: const Icon(Icons.timeline),
                    label: const Text('Ver seguimiento'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
