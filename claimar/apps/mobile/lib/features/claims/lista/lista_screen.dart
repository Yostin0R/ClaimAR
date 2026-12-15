import 'package:flutter/material.dart';

import '../../../app/router/app_router.dart';
import '../../../core/constants/enums.dart';
import '../../../design_system/theme/tema_app.dart';
import '../../../design_system/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/mock_repository.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../shared/widgets/stitch_widgets.dart';
import '../detalle/detalle_screen.dart';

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

  /// Caso abierto en el panel de detalle (solo en ventanas anchas). Vive
  /// en el State, así la selección se conserva al girar el teléfono.
  String? _selectedId;

  /// Ancho desde el que se muestra lista y detalle lado a lado.
  ///
  /// Herramienta: `LayoutBuilder`, porque importa el espacio que recibe
  /// esta pantalla (en tableta ya le restó el riel de navegación), no el
  /// de la ventana. Umbral 840 dp: inicio de la clase "expandida" de
  /// Material 3; con menos, una lista de ~400 dp más el detalle dejaría
  /// el detalle por debajo de 400 dp y sus tarjetas se cortarían.
  static const anchoListaDetalle = 840.0;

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
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: BrandTitle(
                  subtitle: isAsegurado ? 'Asegurados' : 'Forense',
                ),
              ),
            ),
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
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final ancho = constraints.maxWidth >= anchoListaDetalle;
            final lista = _list(isAsegurado, ancho);
            if (!ancho) return lista;
            final sel = _selectedId == null
                ? null
                : _repo.caseById(_selectedId!);
            return Row(
              children: [
                SizedBox(width: constraints.maxWidth * 0.4, child: lista),
                const VerticalDivider(),
                Expanded(
                  child: sel == null
                      ? Center(
                          child: Text(
                            'Elige un reclamo para ver su detalle',
                            style: context.textos.bodyMedium,
                          ),
                        )
                      : CaseDetailScreen(key: ValueKey(sel.id), caseId: sel.id),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _list(bool isAsegurado, bool ancho) {
    return ListenableBuilder(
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
                  _ClaimCard(
                    item: c,
                    selected: ancho && c.id == _selectedId,
                    onOpen: ancho
                        ? () => setState(() => _selectedId = c.id)
                        : null,
                  ),
                  AppSpacing.gapMd,
                ],
            ],
          ),
        );
      },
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
          style: text.bodyMedium?.copyWith(
            color: context.colores.onSurfaceVariant,
          ),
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
      decoration: BoxDecoration(
        color: context.colores.surfaceContainerLow,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        children: [
          Icon(Icons.circle, size: 10, color: context.estados.rellenoLeve),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Póliza ${policy.plan}', style: text.titleSmall),
                Text(
                  'Nº ${policy.number} · ${policy.vehicle.plate}',
                  style: text.bodySmall?.copyWith(
                    color: context.colores.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Pill(label: 'Activa', color: context.estados.exito),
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
      decoration: BoxDecoration(
        borderRadius: AppRadius.lgAll,
        gradient: LinearGradient(
          colors: [context.colores.tertiary, context.estados.emergencia],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AUTOINSPECCIÓN EN MENOS DE 5 MIN',
            style: text.labelSmall?.copyWith(
              color: context.estados.sobreEmergencia,
            ),
          ),
          AppSpacing.gapXs,
          Text(
            '¿Tuviste un incidente vehicular?',
            style: text.titleLarge?.copyWith(
              color: context.estados.sobreEmergencia,
            ),
          ),
          Text(
            'Guía paso a paso con fotos y análisis de daños.',
            style: text.bodyMedium?.copyWith(
              color: context.estados.sobreEmergencia,
            ),
          ),
          AppSpacing.gapMd,
          FilledButton.icon(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: context.colores.surfaceContainerLowest,
              foregroundColor: context.estados.emergencia,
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
          Icon(
            Icons.inbox_outlined,
            size: 56,
            color: context.colores.onSurfaceVariant,
          ),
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
  const _ClaimCard({required this.item, this.selected = false, this.onOpen});

  final ClaimCase item;
  final bool selected;

  /// En ventanas anchas abre el detalle al lado en vez de navegar.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sev = item.effectiveSeverity;
    final cov = item.effectiveCoverage;
    void open() => onOpen != null
        ? onOpen!()
        : Navigator.pushNamed(context, Routes.detalleCaso, arguments: item.id);
    return Card(
      shape: selected
          ? RoundedRectangleBorder(
              borderRadius: AppRadius.mdAll,
              side: BorderSide(color: context.colores.secondary, width: 2),
            )
          : null,
      child: InkWell(
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Acento superior con el color de la severidad (Semejanza).
            Container(
              height: 4,
              color:
                  (sev == null ? null : context.estados.relleno(sev)) ??
                  context.colores.outlineVariant,
            ),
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
                                color: context.colores.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Pill(
                        label: item.status.label,
                        color: context.estados.estadoCaso(item.status),
                      ),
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
                          color:
                              (sev == null
                                  ? null
                                  : context.estados.severidad(sev)) ??
                              context.colores.onSurfaceVariant,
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
                          color:
                              (cov == null
                                  ? null
                                  : context.estados.cobertura(cov)) ??
                              context.colores.onSurfaceVariant,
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
                        Pill(
                          label: 'Sin sincronizar',
                          color: context.estados.aviso,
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
