import 'package:flutter/material.dart';

import '../../app/router/app_router.dart';
import '../../core/constants/imagenes.dart';
import '../../design_system/motion/motion.dart';
import '../../design_system/theme/app_spacing.dart';
import '../../design_system/theme/tema_app.dart';

/// Splash breve en app (transición de arranque) respetando movimiento reducido.
/// La inicialización real vive en bootstrap; aquí solo damos continuidad visual.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    final reduce = MotionPreferences.reduceMotionOf(context);
    await Future<void>.delayed(reduce ? AppMotion.fast : AppMotion.slow);
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    final logo = Theme.of(context).brightness == Brightness.dark
        ? Imagenes.logoOscuro
        : Imagenes.logoClaro;
    final text = Theme.of(context).textTheme;
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(logo, height: 88, semanticLabel: 'ClaimAR'),
        AppSpacing.gapLg,
        Text(
          'Inspección vehicular inteligente',
          style: text.bodyMedium?.copyWith(
            color: context.colores.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        AppSpacing.gapXl,
        const SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(strokeWidth: 2.2),
        ),
      ],
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: MediaQuery.disableAnimationsOf(context)
                ? body
                : FadeIn(duration: AppMotion.medium, child: body),
          ),
        ),
      ),
    );
  }
}
