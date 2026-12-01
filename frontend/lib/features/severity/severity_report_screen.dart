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
              ? 'Detalle de reclamo'
              : 'Reporte IA · ${_case.vehicle.plate}',
        ),
      ),
      body: _analyzing || !_case.hasAnalysis
          ? _AnalyzingView(photos: _case.photos.length)
          : _report(context),
    );
  }

  Widget _report(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sev = _case.severityIa!;
    final aseg = _repo.isAsegurado;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // Encabezado: deja claro que es preliminar (la IA solo sugiere).
        Container(
          padding: AppSpacing.card,
          decoration: const BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: AppRadius.lgAll,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.success),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Caso ${_case.caseNumber}',
                      style: text.titleMedium,
                    ),
                  ),
                  Pill(label: _case.status.label, color: _case.status.color),
                ],
              ),
              AppSpacing.gapSm,
              Text(
                'Resultado preliminar por IA: estimación orientativa. La '
                'resolución definitiva depende de la validación del perito '
                'inspector.',
                style: text.bodyMedium,
              ),
            ],
          ),
        ),
        const SectionTitle('Severidad global estimada'),
        Card(
          child: Padding(
            padding: AppSpacing.card,
            child: Column(
              children: [
                Row(
                  children: [
                    ConfidenceRing(
                      value: _case.severityConfidence!,
                      color: sev.fill,
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NIVEL ${sev.label.toUpperCase()}',
                            style: text.titleMedium?.copyWith(
                              color: sev.color,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          AppSpacing.gapXs,
                          Text(
                            '${_case.damages.length} componente(s) con daño · '
                            '${_case.photos.length} fotos analizadas',
                            style: text.bodySmall?.copyWith(
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapLg,
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'DESGLOSE DE PIEZAS',
                    style: text.labelSmall?.copyWith(color: AppColors.inkMuted),
                  ),
                ),
                AppSpacing.gapSm,
                for (final d in _case.damages) _DamageRow(damage: d),
              ],
            ),
          ),
        ),
        const SectionTitle('Sugerencia de cobertura'),
        CoverageCard(item: _case, preliminary: aseg),
        if (_case.fraudFlags.isNotEmpty && !aseg) ...[
          const SectionTitle('Alertas para el perito'),
          Card(
            color: AppColors.dangerSoft,
            child: Column(
              children: [
                for (final f in _case.fraudFlags)
                  ListTile(
                    leading: const Icon(
                      Icons.gpp_maybe_outlined,
                      color: AppColors.danger,
                    ),
                    title: Text(fraudFlagLabels[f] ?? f),
                    subtitle: const Text(
                      'Solo es una alerta, no una conclusión.',
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SectionTitle('Próximos pasos'),
        const Card(
          child: Padding(
            padding: AppSpacing.card,
            child: Column(
              children: [
                _NextStep(
                  number: 1,
                  title: 'Revisión técnica remota por el perito',
                  body: 'Un perito confirma o corrige este análisis.',
                ),
                AppSpacing.gapMd,
                _NextStep(
                  number: 2,
                  title: 'Resolución del reclamo',
                  body:
                      'Te avisamos por notificación. Si hace falta, se '
                      'agenda una inspección presencial.',
                ),
              ],
            ),
          ),
        ),
        AppSpacing.gapXl,
        FilledButton.icon(
          onPressed: () => Navigator.pushReplacementNamed(
            context,
            Routes.detalleCaso,
            arguments: _case.id,
          ),
          icon: const Icon(Icons.timeline),
          label: Text(
            aseg ? 'Seguimiento del reclamo' : 'Ver informe del caso',
          ),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(AppTouch.min),
          ),
        ),
        AppSpacing.gapSm,
        OutlinedButton.icon(
          onPressed: () =>
              Navigator.pushNamed(context, Routes.ar, arguments: _case.id),
          icon: const Icon(Icons.view_in_ar),
          label: const Text('Ver daños en AR'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(AppTouch.min),
          ),
        ),
      ],
    );
  }
}

/// Fila del desglose de piezas: parte, confianza y severidad.
class _DamageRow extends StatelessWidget {
  const _DamageRow({required this.damage});

  final Damage damage;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        borderRadius: AppRadius.smAll,
      ),
      child: Row(
        children: [
          const Icon(Icons.car_repair, size: 18, color: AppColors.inkMuted),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(damage.part.label, style: text.bodyMedium)),
          Text(
            percent(damage.confidence),
            style: text.labelLarge?.copyWith(color: damage.severity.color),
          ),
          const SizedBox(width: AppSpacing.sm),
          Pill(label: damage.severity.label, color: damage.severity.color),
        ],
      ),
    );
  }
}

class _NextStep extends StatelessWidget {
  const _NextStep({
    required this.number,
    required this.title,
    required this.body,
  });

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final first = number == 1;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: first ? AppColors.primary : AppColors.surfaceMuted,
          child: Text(
            '$number',
            style: text.labelLarge?.copyWith(
              color: first ? Colors.white : AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.titleSmall),
              Text(
                body,
                style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
              ),
            ],
          ),
        ),
      ],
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
                  color: i < _stage ? AppColors.success : null,
                ),
                title: Text(_stages[i]),
              ),
          ],
        ),
      ),
    );
  }
}
