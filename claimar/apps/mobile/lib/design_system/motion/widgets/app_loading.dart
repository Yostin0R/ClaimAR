import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../app_motion.dart';

/// Indicador de carga no bloqueante para operaciones con duración desconocida.
class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.message, this.compact = false});

  final String? message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final indicator = SizedBox.square(
      dimension: compact ? 20 : 28,
      child: CircularProgressIndicator(
        strokeWidth: compact ? 2.2 : 3,
      ),
    );
    if (message == null) return indicator;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        indicator,
        AppSpacing.gapSm,
        Text(
          message!,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

/// Contenido que aparece con fade suave (una sola vez) respetando
/// movimiento reducido.
class FadeIn extends StatefulWidget {
  const FadeIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.normal,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  @override
  State<FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<FadeIn> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = AppMotion.resolve(context, widget.duration);
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: d,
      curve: AppMotion.entrance,
      child: AnimatedSlide(
        offset: _visible || d == Duration.zero ? Offset.zero : const Offset(0, 0.04),
        duration: d,
        curve: AppMotion.entrance,
        child: widget.child,
      ),
    );
  }
}
