import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/utils/formatters.dart';
import '../../shared/data/mock_repository.dart';
import '../../shared/models/models.dart';
import '../../shared/widgets/common_widgets.dart';

/// Bandeja del inspector: reclamos reportados por asegurados que esperan
/// revisión, ordenados por prioridad (severidad, alertas, cobertura dudosa).
class ReviewInboxScreen extends StatelessWidget {
  const ReviewInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = MockRepository.instance;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Por revisar')),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          final items = repo.pendingReviews;
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.task_alt, size: 56, color: scheme.tertiary),
                  const SizedBox(height: 8),
                  const Text('No hay reclamos pendientes de revisión'),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: Text(
                  '${items.length} reclamo(s) enviados por asegurados. '
                  'Revisa el análisis de la IA y confírmalo o rectifícalo.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              for (final c in items) _ReviewCard(item: c),
            ],
          );
        },
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.item});

  final ClaimCase item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, Routes.revisar, arguments: item.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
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
                  Expanded(child: Text(item.caseNumber, style: text.bodySmall)),
                  Text(timeAgo(item.accidentDateTime), style: text.bodySmall),
                ],
              ),
              Text('${item.vehicle.description} · ${item.accidentType.label}'),
              Text(
                'Reportado por ${item.reportedByName ?? 'asegurado'}',
                style: text.bodySmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  SeverityBadge(
                    severity: item.severityIa,
                    confidence: item.severityConfidence,
                  ),
                  if (item.coverageIa != null)
                    CoverageBadge(coverage: item.coverageIa!),
                  if (item.fraudFlags.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.warning_amber,
                          size: 16,
                          color: scheme.secondary,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${item.fraudFlags.length} alerta(s)',
                          style: text.labelSmall?.copyWith(
                            color: scheme.secondary,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    Routes.revisar,
                    arguments: item.id,
                  ),
                  icon: const Icon(Icons.rate_review_outlined),
                  label: const Text('Revisar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
