import 'package:flutter/material.dart';

import '../../app/router/app_router.dart';
import '../../core/constants/enums.dart';
import '../../design_system/theme/tema_app.dart';
import '../../design_system/theme/app_spacing.dart';
import '../../shared/models/mock_repository.dart';
import '../../shared/models/models.dart';
import '../../shared/widgets/common_widgets.dart';

/// Mis pólizas (pestaña "Pólizas" de la navegación de Stitch).
///
/// El asegurado ve qué cubre cada póliza antes de reportar, así entiende la
/// sugerencia de cobertura de la IA (ley de Tesler: la complejidad de la
/// póliza la absorbe la app, no la persona).
class PoliciesScreen extends StatelessWidget {
  const PoliciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = MockRepository.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Mis pólizas')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            final policies = repo.myPolicies;
            if (policies.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Text(
                    'No tienes pólizas registradas. Comunícate con tu aseguradora.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: policies.length,
              separatorBuilder: (_, _) => AppSpacing.gapMd,
              itemBuilder: (context, i) => _PolicyCard(policy: policies[i]),
            );
          },
        ),
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({required this.policy});

  final Policy policy;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final v = policy.vehicle;
    final notCovered = AccidentType.values
        .where((t) => !policy.coveredTypes.contains(t))
        .toList();
    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Póliza ${policy.plan}', style: text.titleMedium),
                      Text(
                        'Nº ${policy.number}',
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
            AppSpacing.gapMd,
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: context.colores.surfaceContainerLow,
                borderRadius: AppRadius.mdAll,
              ),
              child: Row(
                children: [
                  Icon(Icons.directions_car, color: context.colores.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      '${v.description} · ${v.color}\nPlaca ${v.plate}',
                      style: text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SectionTitle('Cubre'),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final t in policy.coveredTypes)
                  Pill(
                    label: t.label,
                    color: context.estados.exito,
                    icon: Icons.check,
                  ),
              ],
            ),
            if (notCovered.isNotEmpty) ...[
              const SectionTitle('No cubre'),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final t in notCovered)
                    Pill(
                      label: t.label,
                      color: context.estados.peligro,
                      icon: Icons.close,
                    ),
                ],
              ),
            ],
            if (policy.exclusions.isNotEmpty) ...[
              const SectionTitle('Exclusiones'),
              for (final e in policy.exclusions)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Row(
                    children: [
                      Icon(
                        Icons.remove_circle_outline,
                        size: 16,
                        color: context.colores.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: Text(e, style: text.bodyMedium)),
                    ],
                  ),
                ),
            ],
            AppSpacing.gapLg,
            OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, Routes.nuevoCaso),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(AppTouch.min),
              ),
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Reportar siniestro'),
            ),
          ],
        ),
      ),
    );
  }
}
