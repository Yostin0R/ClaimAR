import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/formatters.dart';
import '../../shared/data/mock_repository.dart';
import '../../shared/models/models.dart';
import '../../shared/widgets/common_widgets.dart';
import '../case_detalle/case_detail_screen.dart';

class CasesListScreen extends StatefulWidget {
  const CasesListScreen({super.key});

  @override
  State<CasesListScreen> createState() => _CasesListScreenState();
}

class _CasesListScreenState extends State<CasesListScreen> {
  final _repo = MockRepository.instance;
  CaseStatus? _filter;
  String _query = '';
  bool _openingDetail = false;

  Future<void> _openDetail(ClaimCase item) async {
    if (_openingDetail) return;
    _openingDetail = true;
    final wasFavorite = item.favorite;
    try {
      final updated = await Navigator.of(context).push<ClaimCase>(
        MaterialPageRoute(builder: (_) => CaseDetailScreen(item: item)),
      );
      if (!mounted || !context.mounted) return;
      // El gesto del sistema puede devolver null; el caso sigue en memoria.
      final current = updated ?? _repo.caseById(item.id);
      if (current == null) return;
      setState(() {});
      if (current.favorite != wasFavorite) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              current.favorite
                  ? 'Caso añadido a favoritos'
                  : 'Caso quitado de favoritos',
            ),
          ),
        );
      }
    } finally {
      _openingDetail = false;
    }
  }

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
          return RefreshIndicator(
            onRefresh: () =>
                Future<void>.delayed(const Duration(milliseconds: 900)),
            child: items.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 120),
                      Icon(Icons.inbox_outlined, size: 56, color: Colors.grey),
                      SizedBox(height: 8),
                      Center(child: Text('No hay casos con este filtro')),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
                    itemCount: items.length,
                    itemBuilder: (context, i) => _CaseCard(
                      item: items[i],
                      onTap: () => _openDetail(items[i]),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _CaseCard extends StatelessWidget {
  const _CaseCard({required this.item, required this.onTap});

  final ClaimCase item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                    Row(
                      children: [
                        Text(
                          item.vehicle.plate,
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.caseNumber,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall,
                          ),
                        ),
                        SyncIcon(synced: item.synced),
                        if (item.favorite)
                          const Icon(Icons.star, semanticLabel: 'Favorito'),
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
