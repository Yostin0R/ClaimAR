import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/formatters.dart';
import '../../shared/data/mock_repository.dart';
import '../../shared/models/models.dart';
import '../../shared/widgets/common_widgets.dart';

class CasesListScreen extends StatefulWidget {
  const CasesListScreen({super.key});

  @override
  State<CasesListScreen> createState() => _CasesListScreenState();
}

class _CasesListScreenState extends State<CasesListScreen> {
  final _repo = MockRepository.instance;
  CaseStatus? _filter;
  String _query = '';
  String? _selectedCaseId;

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

  @override
  Widget build(BuildContext context) {
    debugPrint('BUILD CasesListScreen');
    final isInspector = _repo.currentUser?.role == UserRole.inspector;
    final isAsegurado = _repo.isAsegurado;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isAsegurado
              ? 'Mis reclamos'
              : isInspector
              ? 'Mis casos'
              : 'Casos',
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(112),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SearchBar(
                  hintText: 'Buscar por placa o número de caso',
                  leading: const Icon(Icons.search),
                  elevation: const WidgetStatePropertyAll(0),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: const Text('Todos'),
                        selected: _filter == null,
                        onSelected: (_) => setState(() => _filter = null),
                      ),
                    ),
                    for (final s in _filters)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(s.label),
                          selected: _filter == s,
                          onSelected: (_) => setState(() => _filter = s),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: isInspector || isAsegurado
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.pushNamed(context, Routes.nuevoCaso),
              icon: const Icon(Icons.add_a_photo),
              label: Text(
                isAsegurado ? 'Reportar siniestro' : 'Nuevo siniestro',
              ),
            )
          : null,
      body: ListenableBuilder(
        listenable: _repo,
        builder: (context, _) {
          final items = _visible;
          return LayoutBuilder(
            builder: (context, constraints) {
              // 840 dp deja espacio para una lista de 360 dp y su detalle sin
              // comprimir el texto ni las acciones de cada panel.
              if (constraints.maxWidth < 840) {
                return _CasesList(
                  items: items,
                  selectedCaseId: _selectedCaseId,
                );
              }
              final selected = items.where(
                (item) => item.id == _selectedCaseId,
              );
              final selectedCase = selected.isEmpty
                  ? items.firstOrNull
                  : selected.first;
              return Row(
                children: [
                  SizedBox(
                    width: 360,
                    child: _CasesList(
                      items: items,
                      selectedCaseId: _selectedCaseId,
                      onSelect: (item) =>
                          setState(() => _selectedCaseId = item.id),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: selectedCase == null
                        ? const Center(child: Text('Selecciona un caso'))
                        : _CaseDetailPanel(item: selectedCase),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _CasesList extends StatelessWidget {
  const _CasesList({
    required this.items,
    required this.selectedCaseId,
    this.onSelect,
  });

  final List<ClaimCase> items;
  final String? selectedCaseId;
  final ValueChanged<ClaimCase>? onSelect;

  @override
  Widget build(BuildContext context) {
    debugPrint('BUILD CasesList');
    return RefreshIndicator(
      onRefresh: () => Future<void>.delayed(const Duration(milliseconds: 900)),
      child: items.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 120),
                Icon(
                  Icons.inbox_outlined,
                  size: 56,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                const Center(child: Text('No hay casos con este filtro')),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
              itemCount: items.length,
              itemBuilder: (context, i) => _CaseCard(
                item: items[i],
                selected: items[i].id == selectedCaseId,
                onSelect: onSelect,
              ),
            ),
    );
  }
}

class _CaseCard extends StatelessWidget {
  const _CaseCard({required this.item, this.selected = false, this.onSelect});

  final ClaimCase item;
  final bool selected;
  final ValueChanged<ClaimCase>? onSelect;

  @override
  Widget build(BuildContext context) {
    debugPrint('BUILD CaseCard ${item.id}');
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      color: selected ? scheme.secondaryContainer : null,
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onSelect == null
            ? () => Navigator.pushNamed(
                context,
                Routes.detalleCaso,
                arguments: item.id,
              )
            : () => onSelect!(item),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: scheme.primaryContainer,
                child: Icon(
                  item.accidentType.icon,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          item.vehicle.plate,
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          item.caseNumber,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                        SyncIcon(synced: item.synced),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.vehicle.description} · ${item.accidentType.label}',
                      style: text.bodyMedium,
                    ),
                    Text(
                      '${formatDateTime(item.accidentDateTime)} · ${item.address}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusChip(status: item.status),
                        SeverityBadge(
                          severity: item.effectiveSeverity,
                          confidence: item.review == null
                              ? item.severityConfidence
                              : null,
                        ),
                        if (item.effectiveCoverage != null)
                          CoverageBadge(coverage: item.effectiveCoverage!),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CaseDetailPanel extends StatelessWidget {
  const _CaseDetailPanel({required this.item});

  final ClaimCase item;

  @override
  Widget build(BuildContext context) {
    debugPrint('BUILD CaseDetailPanel ${item.id}');
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.vehicle.plate, style: text.headlineSmall),
              const SizedBox(height: 8),
              Text(item.caseNumber, style: text.titleMedium),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  StatusChip(status: item.status),
                  SeverityBadge(
                    severity: item.effectiveSeverity,
                    confidence: item.review == null
                        ? item.severityConfidence
                        : null,
                  ),
                  if (item.effectiveCoverage != null)
                    CoverageBadge(coverage: item.effectiveCoverage!),
                ],
              ),
              const SizedBox(height: 24),
              Text(item.vehicle.description, style: text.titleLarge),
              const SizedBox(height: 8),
              Text('${item.accidentType.label} · ${item.address}'),
              const SizedBox(height: 8),
              Text(formatDateTime(item.accidentDateTime)),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  Routes.detalleCaso,
                  arguments: item.id,
                ),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Abrir informe completo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
