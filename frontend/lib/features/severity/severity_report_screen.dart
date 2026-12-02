import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/formatters.dart';
import '../../shared/data/mock_repository.dart';
import '../../shared/models/models.dart';
import '../../shared/widgets/common_widgets.dart';

/// Reporte de severidad IA (Leve / Moderado / Grave / Pérdida total).
class SeverityReportScreen extends StatefulWidget {
  const SeverityReportScreen({super.key, required this.caseId});

  final String caseId;

  @override
  State<SeverityReportScreen> createState() => _SeverityReportScreenState();
}

class _SeverityReportScreenState extends State<SeverityReportScreen> {
  final _repo = MockRepository.instance;
  late final ClaimCase _case = _repo.caseById(widget.caseId)!;
  bool _analyzing = false;

  @override
  void initState() {
    super.initState();
    if (!_case.hasAnalysis) _analyze();
  }

  Future<void> _analyze() async {
    setState(() => _analyzing = true);
    await _repo.analyzeCase(_case);
    if (mounted) setState(() => _analyzing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _repo.isAsegurado
              ? 'Resultado preliminar'
              : 'Reporte IA · ${_case.vehicle.plate}',
        ),
      ),
      body: _analyzing || !_case.hasAnalysis
          ? _AnalyzingView(photos: _case.photos.length)
          : _report(context),
    );
  }

  Widget _report(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text('Severidad general estimada', style: text.titleSmall),
                const SizedBox(height: 12),
                SeverityGauge(
                  severity: _case.severityIa!,
                  confidence: _case.severityConfidence!,
                  size: 220,
                ),
                const SizedBox(height: 8),
                Text(
                  '${_case.caseNumber} · ${_case.photos.length} fotos analizadas',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SectionTitle('Cobertura'),
        CoverageCard(item: _case, preliminary: _repo.isAsegurado),
        const SectionTitle('Daños detectados por parte'),
        for (final d in _case.damages) _DamageTile(damage: d),
        if (_case.fraudFlags.isNotEmpty && !_repo.isAsegurado) ...[
          const SectionTitle('Alertas para el ajustador'),
          Card(
            color: scheme.secondaryContainer,
            child: Column(
              children: [
                for (final f in _case.fraudFlags)
                  ListTile(
                    leading: Icon(Icons.warning_amber, color: scheme.secondary),
                    title: Text(fraudFlagLabels[f] ?? f),
                    subtitle: const Text(
                      'Solo es una alerta, no una conclusión.',
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Card(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          child: const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Reporte orientativo'),
            subtitle: Text(
              'La IA estima la severidad y sugiere la cobertura. Un inspector '
              'confirma o corrige este análisis; la aprobación del reclamo y '
              'el monto de indemnización los decide la aseguradora.',
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () =>
              Navigator.pushNamed(context, Routes.ar, arguments: _case.id),
          icon: const Icon(Icons.view_in_ar),
          label: const Text('Ver daños en AR'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => Navigator.pushReplacementNamed(
            context,
            Routes.detalleCaso,
            arguments: _case.id,
          ),
          icon: const Icon(Icons.dashboard_outlined),
          label: Text(
            _repo.isAsegurado ? 'Ver mi reclamo' : 'Ver informe del caso',
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ],
    );
  }
}

class _DamageTile extends StatelessWidget {
  const _DamageTile({required this.damage});

  final Damage damage;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    damage.part.label,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                SeverityBadge(severity: damage.severity),
              ],
            ),
            const SizedBox(height: 4),
            Text(damage.description),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: damage.confidence,
                    color: damage.severity.colorFor(
                      Theme.of(context).colorScheme,
                    ),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Confianza ${percent(damage.confidence)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyzingView extends StatefulWidget {
  const _AnalyzingView({required this.photos});

  final int photos;

  @override
  State<_AnalyzingView> createState() => _AnalyzingViewState();
}

class _AnalyzingViewState extends State<_AnalyzingView> {
  int _stage = 0;
  static const _stages = [
    'Validando calidad y metadatos de las fotos',
    'Detectando partes del vehículo',
    'Clasificando severidad del daño',
  ];

  @override
  void initState() {
    super.initState();
    _advance();
  }

  Future<void> _advance() async {
    for (var i = 1; i < _stages.length; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      setState(() => _stage = i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 64,
              height: 64,
              child: CircularProgressIndicator(),
            ),
            const SizedBox(height: 24),
            Text(
              'Analizando ${widget.photos} fotos con IA…',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < _stages.length; i++)
              ListTile(
                dense: true,
                leading: Icon(
                  i < _stage
                      ? Icons.check_circle
                      : i == _stage
                      ? Icons.hourglass_top
                      : Icons.radio_button_unchecked,
                  color: i < _stage ? scheme.tertiary : null,
                ),
                title: Text(_stages[i]),
              ),
          ],
        ),
      ),
    );
  }
}
