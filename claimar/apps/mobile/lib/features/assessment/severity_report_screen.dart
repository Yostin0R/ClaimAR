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
import '../../design_system/motion/motion.dart';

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
      body: SafeArea(
        child: _analyzing || !_case.hasAnalysis
            ? _AnalyzingView(photos: _case.photos.length)
            : _report(context),
      ),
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
          decoration: BoxDecoration(
            color: context.colores.surfaceContainerLow,
            borderRadius: AppRadius.lgAll,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.check_circle, color: context.estados.exito),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Caso ${_case.caseNumber}',
                      style: text.titleMedium,
                    ),
                  ),
                  Flexible(
                    child: Pill(
                      label: _case.status.label,
                      color: context.estados.estadoCaso(_case.status),
                    ),
                  ),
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
                      color: context.estados.relleno(sev),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NIVEL ${sev.label.toUpperCase()}',
                            style: text.titleMedium?.copyWith(
                              color: context.estados.severidad(sev),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          AppSpacing.gapXs,
                          Text(
                            '${_case.damages.length} componente(s) con daño · '
                            '${_case.photos.length} fotos analizadas',
                            style: text.bodySmall?.copyWith(
                              color: context.colores.onSurfaceVariant,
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
                    style: text.labelSmall?.copyWith(
                      color: context.colores.onSurfaceVariant,
                    ),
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
            color: context.estados.peligroSuave,
            child: Column(
              children: [
                for (final f in _case.fraudFlags)
                  ListTile(
                    leading: Icon(
                      Icons.gpp_maybe_outlined,
                      color: context.estados.peligro,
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
      decoration: BoxDecoration(
        color: context.colores.surface,
        borderRadius: AppRadius.smAll,
      ),
      child: Row(
        children: [
          Icon(
            Icons.car_repair,
            size: 18,
            color: context.colores.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(damage.part.label, style: text.bodyMedium),
                Text(
                  percent(damage.confidence),
                  style: text.labelLarge?.copyWith(
                    color: context.estados.severidad(damage.severity),
                  ),
                ),
                Pill(
                  label: damage.severity.label,
                  color: context.estados.severidad(damage.severity),
                ),
              ],
            ),
          ),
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
          backgroundColor: first
              ? context.colores.primary
              : context.colores.surfaceContainerLow,
          child: Text(
            '$number',
            style: text.labelLarge?.copyWith(
              color: first
                  ? context.colores.onPrimary
                  : context.colores.primary,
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
                style: text.bodySmall?.copyWith(
                  color: context.colores.onSurfaceVariant,
                ),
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
    'Evidencias recibidas',
    'Validando calidad y metadatos de las fotos',
    'Detectando partes y daños del vehículo',
    'Estimando severidad (resultado preliminar)',
  ];

  @override
  void initState() {
    super.initState();
    _advance();
  }

  Future<void> _advance() async {
    for (var i = 1; i < _stages.length; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      setState(() => _stage = i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final reduce = MotionPreferences.reduceMotionOf(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.96, end: 1),
                duration: reduce ? Duration.zero : AppMotion.slow,
                curve: AppMotion.entrance,
                builder: (context, v, child) =>
                    Opacity(opacity: v, child: Transform.scale(scale: v, child: child)),
                child: Column(
                  children: [
                    Icon(Icons.auto_awesome, size: 40, color: context.colores.primary),
                    AppSpacing.gapMd,
                    Text('Analizando tu vehículo', style: text.titleLarge),
                    AppSpacing.gapSm,
                    Text(
                      'Procesamos ${widget.photos} evidencias para una evaluación preliminar. '
                      'El resultado no es definitivo: lo confirma un perito.',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(color: context.colores.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.gapLg,
            for (var i = 0; i < _stages.length; i++)
              AnimatedContainer(
                duration: AppMotion.resolve(context, AppMotion.normal),
                curve: AppMotion.standard,
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: i == _stage
                      ? context.colores.primaryContainer.withValues(alpha: 0.45)
                      : Colors.transparent,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Row(
                  children: [
                    AnimatedSwitcher(
                      duration: AppMotion.resolve(context, AppMotion.fast),
                      child: Icon(
                        i < _stage
                            ? Icons.check_circle
                            : i == _stage
                                ? Icons.hourglass_top
                                : Icons.radio_button_unchecked,
                        key: ValueKey('$i-${i < _stage}-${i == _stage}'),
                        color: i < _stage ? context.estados.exito : context.colores.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(_stages[i], style: text.bodyMedium)),
                  ],
                ),
              ),
            AppSpacing.gapSm,
            Center(
              child: Text(
                'Puedes volver a tus reclamos; te avisaremos al terminar.',
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: context.colores.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
