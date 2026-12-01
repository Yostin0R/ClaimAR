import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/constants/enums.dart';
import '../../tema/tema_app.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/data/mock_repository.dart';
import '../../shared/widgets/stitch_widgets.dart';

/// Inicio de sesión (Stitch: "ClaimAR Móvil · Iniciar sesión").
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _repo = MockRepository.instance;
  bool _loading = false;
  bool _obscure = true;
  bool _remember = true;

  /// true = asegurado; false = peritos / inspectores y demás roles internos.
  bool _asegurado = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final user = await _repo.login(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Correo o contraseña incorrectos')),
      );
      return;
    }
    Navigator.pushReplacementNamed(context, Routes.home);
  }

  Future<void> _biometric() async {
    setState(() => _loading = true);
    await _repo.loginBiometric();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, Routes.home);
  }

  void _emergency() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(Icons.sos, color: context.estados.emergencia, size: 40),
        title: const Text('Asistencia 24/7'),
        content: const Text(
          'Simulado: se llamaría a la línea de asistencia vial de la '
          'aseguradora. Si hay heridos, llama primero al 911.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: BrandMark(size: 72)),
                    AppSpacing.gapMd,
                    Text(
                      'ClaimAR',
                      textAlign: TextAlign.center,
                      style: text.headlineSmall,
                    ),
                    Text(
                      'Inspección pericial aumentada',
                      textAlign: TextAlign.center,
                      style: text.titleSmall?.copyWith(
                        color: context.colores.onSurfaceVariant,
                      ),
                    ),
                    AppSpacing.gapXl,
                    // Ley de Hick: dos perfiles explícitos reducen la elección
                    // a una sola decisión antes del formulario.
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: true,
                          icon: Icon(Icons.person_outline),
                          label: Text('Asegurado'),
                        ),
                        ButtonSegment(
                          value: false,
                          icon: Icon(Icons.badge_outlined),
                          label: Text('Peritos'),
                        ),
                      ],
                      selected: {_asegurado},
                      onSelectionChanged: (s) =>
                          setState(() => _asegurado = s.first),
                    ),
                    AppSpacing.gapLg,
                    Card(
                      child: Padding(
                        padding: AppSpacing.card,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Correo electrónico',
                                prefixIcon: Icon(Icons.mail_outline),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Ingresa tu correo';
                                }
                                if (!v.contains('@')) return 'Correo no válido';
                                return null;
                              },
                            ),
                            AppSpacing.gapLg,
                            TextFormField(
                              controller: _password,
                              obscureText: _obscure,
                              decoration: InputDecoration(
                                labelText: 'Contraseña',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  tooltip: _obscure
                                      ? 'Mostrar contraseña'
                                      : 'Ocultar contraseña',
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                ),
                              ),
                              validator: (v) => (v == null || v.length < 6)
                                  ? 'Mínimo 6 caracteres'
                                  : null,
                              onFieldSubmitted: (_) => _login(),
                            ),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              value: _remember,
                              onChanged: (v) =>
                                  setState(() => _remember = v ?? false),
                              title: const Text('Recordar sesión'),
                            ),
                            FilledButton.icon(
                              onPressed: _loading ? null : _login,
                              iconAlignment: IconAlignment.end,
                              icon: _loading
                                  ? SizedBox.square(
                                      dimension: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: context.colores.onPrimary,
                                      ),
                                    )
                                  : const Icon(Icons.arrow_forward),
                              label: const Text('Iniciar sesión'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    AppSpacing.gapLg,
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            child: Text(
                              'O AUTENTICACIÓN RÁPIDA',
                              textAlign: TextAlign.center,
                              style: text.labelSmall?.copyWith(
                                color: context.colores.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    AppSpacing.gapLg,
                    Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.fingerprint,
                          size: 32,
                          color: context.colores.secondary,
                        ),
                        title: const Text('Huella / Face ID'),
                        subtitle: const Text('Autenticación biométrica local'),
                        trailing: FilledButton.tonal(
                          onPressed: _loading ? null : _biometric,
                          child: const Text('Ingresar'),
                        ),
                      ),
                    ),
                    if (_asegurado) ...[
                      AppSpacing.gapMd,
                      // Von Restorff: el único bloque naranja es la emergencia.
                      Material(
                        color: context.estados.emergencia,
                        borderRadius: AppRadius.mdAll,
                        child: InkWell(
                          borderRadius: AppRadius.mdAll,
                          onTap: _emergency,
                          child: Padding(
                            padding: AppSpacing.card,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.emergency_outlined,
                                  color: context.estados.sobreEmergencia,
                                  size: 32,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '¿Emergencia en carretera?',
                                        style: text.titleMedium?.copyWith(
                                          color:
                                              context.estados.sobreEmergencia,
                                        ),
                                      ),
                                      Text(
                                        'Asistencia 24/7 sin iniciar sesión',
                                        style: text.bodyMedium?.copyWith(
                                          color:
                                              context.estados.sobreEmergencia,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.sos,
                                  color: context.estados.sobreEmergencia,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                    AppSpacing.gapLg,
                    _DemoUsersCard(
                      asegurado: _asegurado,
                      onPick: (email) {
                        _email.text = email;
                        _password.text = MockRepository.demoPassword;
                      },
                    ),
                    AppSpacing.gapLg,
                    Text(
                      'Proyecto Integrador UIDE · Cumple la Ley Orgánica de '
                      'Protección de Datos Personales (LOPDP, Ecuador).',
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        color: context.colores.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoUsersCard extends StatelessWidget {
  const _DemoUsersCard({required this.asegurado, required this.onPick});

  final bool asegurado;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final users = MockRepository.instance.users
        .where((u) => (u.role == UserRole.asegurado) == asegurado)
        .toList();
    return Card(
      color: context.colores.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(
                'Usuarios de prueba (contraseña: ${MockRepository.demoPassword})',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            for (final u in users)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(u.email),
                subtitle: Text(u.role.label),
                onTap: () => onPick(u.email),
              ),
          ],
        ),
      ),
    );
  }
}
