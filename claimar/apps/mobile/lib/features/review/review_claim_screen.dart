import 'package:flutter/material.dart';

import '../../design_system/theme/tema_app.dart';
import '../../app/router/app_router.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/formatters.dart';
import '../../shared/models/mock_repository.dart';
import '../../shared/models/models.dart';
import '../../shared/widgets/common_widgets.dart';

/// El inspector revisa un reclamo de autoinspección: confirma o rectifica
/// la severidad y la cobertura sugeridas por la IA y decide si hace falta
/// una visita presencial.
class ReviewClaimScreen extends StatefulWidget {
  const ReviewClaimScreen({super.key, required this.caseId});

  final String caseId;

  @override
  State<ReviewClaimScreen> createState() => _ReviewClaimScreenState();
}

class _ReviewClaimScreenState extends State<ReviewClaimScreen> {
  final _repo = MockRepository.instance;
  late final ClaimCase _case = _repo.caseById(widget.caseId)!;
  final _notes = TextEditingController();

  bool _confirm = true;
  late Severity _severity = _case.severityIa ?? Severity.leve;
  late CoverageSuggestion _coverage =
      _case.coverageIa ?? CoverageSuggestion.requiereRevision;
  bool _visit = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_confirm && _notes.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Explica en la nota por qué rectificas a la IA'),
        ),
      );
      return;
    }
    _repo.submitReview(
      _case,
      confirmed: _confirm,
      severity: _confirm ? (_case.severityIa ?? _severity) : _severity,
      coverage: _confirm ? (_case.coverageIa ?? _coverage) : _coverage,
      notes: _notes.text.trim(),
      requiresVisit: _visit,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _visit
              ? 'Visita presencial programada'
              : 'Revisión guardada. Se notificó al asegurado.',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = _case;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Revisar ${c.vehicle.plate}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pushNamed(
              context,
              Routes.detalleCaso,
              arguments: c.id,
            ),
            child: const Text('Ver informe'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${c.caseNumber} · ${c.vehicle.description}',
                      style: text.titleSmall,
                    ),
                    Text(
                      '${c.accidentType.label} · ${formatDateTime(c.accidentDateTime)}',
                    ),
                    Text(c.address, style: text.bodySmall),
                    const SizedBox(height: 8),
                    Text('Relato del asegurado', style: text.labelMedium),
                    Text('"${c.description}"'),
                  ],
                ),
              ),
            ),
            SectionTitle(
              'Fotos del asegurado',
              trailing: Text('${c.photos.length}'),
            ),
            SizedBox(
              height: 76,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final p in c.photos)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: SizedBox(
                        width: 76,
                        child: PhotoThumb(angle: p.angle, photo: p),
                      ),
                    ),
                ],
              ),
            ),
            const SectionTitle('Análisis de la IA'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        SeverityBadge(
                          severity: c.severityIa,
                          confidence: c.severityConfidence,
                        ),
                        if (c.coverageIa != null)
                          CoverageBadge(coverage: c.coverageIa!),
                      ],
                    ),
                    if (c.coverageReason != null) ...[
                      const SizedBox(height: 8),
                      Text(c.coverageReason!),
                    ],
                    const SizedBox(height: 8),
                    for (final d in c.damages)
                      Text(
                        '• ${d.part.label}: ${d.severity.label} '
                        '(${percent(d.confidence)})',
                      ),
                    for (final f in c.fraudFlags)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber,
                              size: 18,
                              color: context.estados.peligro,
                            ),
                            const SizedBox(width: 6),
                            Expanded(child: Text(fraudFlagLabels[f] ?? f)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SectionTitle('Tu decisión'),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.check),
                  label: Text('Confirmar IA'),
                ),
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.edit),
                  label: Text('Rectificar'),
                ),
              ],
              selected: {_confirm},
              onSelectionChanged: (s) => setState(() => _confirm = s.first),
            ),
            if (!_confirm) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<Severity>(
                initialValue: _severity,
                decoration: const InputDecoration(labelText: 'Severidad'),
                items: [
                  for (final s in Severity.values)
                    DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: (v) => setState(() => _severity = v ?? _severity),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<CoverageSuggestion>(
                initialValue: _coverage,
                decoration: const InputDecoration(labelText: 'Cobertura'),
                items: [
                  for (final cv in CoverageSuggestion.values)
                    DropdownMenuItem(value: cv, child: Text(cv.label)),
                ],
                onChanged: (v) => setState(() => _coverage = v ?? _coverage),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: _confirm
                    ? 'Nota para el asegurado (opcional)'
                    : 'Motivo de la rectificación',
                alignLabelWithHint: true,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Requiere visita presencial'),
              subtitle: const Text('Pasa a inspección en campo'),
              value: _visit,
              onChanged: (v) => setState(() => _visit = v),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.send),
              label: const Text('Guardar revisión'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'La aprobación final del reclamo y el monto de indemnización '
              'los define el ajustador.',
              style: text.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
