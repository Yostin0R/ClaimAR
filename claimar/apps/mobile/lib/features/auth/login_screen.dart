import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/router/app_router.dart';
import '../../core/constants/enums.dart';
import '../../core/constants/imagenes.dart';
import '../../design_system/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/models/mock_repository.dart';
import '../../design_system/theme/tema_app.dart';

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
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.invalidCredentials)),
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
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(Icons.sos, color: context.estados.emergencia, size: 40),
        title: Text(l10n.emergencyDialogTitle),
        content: Text(l10n.emergencyDialogBody),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.understood),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final logo = Theme.of(context).brightness == Brightness.dark
        ? Imagenes.logoOscuro
        : Imagenes.logoClaro;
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
                    Center(
                      child: Image.asset(
                        logo,
                        height: AppSizes.logo,
                        semanticLabel: l10n.logoLabel,
                      ),
                    ),
                    AppSpacing.gapMd,
                    Text(
                      l10n.appTagline,
                      textAlign: TextAlign.center,
                      style: text.titleSmall?.copyWith(
                        color: context.colores.onSurfaceVariant,
                      ),
                    ),
                    AppSpacing.gapXl,
                    // Ley de Hick: dos perfiles explícitos reducen la elección
                    // a una sola decisión antes del formulario.
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: true,
                          icon: const Icon(Icons.person_outline),
                          label: Text(l10n.roleAsegurado),
                        ),
                        ButtonSegment(
                          value: false,
                          icon: const Icon(Icons.badge_outlined),
                          label: Text(l10n.rolePeritos),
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
                              decoration: InputDecoration(
                                labelText: l10n.emailLabel,
                                prefixIcon: const Icon(Icons.mail_outline),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return l10n.emailRequired;
                                }
                                if (!v.contains('@')) {
                                  return l10n.emailInvalid;
                                }
                                return null;
                              },
                            ),
                            AppSpacing.gapLg,
                            TextFormField(
                              controller: _password,
                              obscureText: _obscure,
                              decoration: InputDecoration(
                                labelText: l10n.passwordLabel,
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  tooltip: _obscure
                                      ? l10n.showPassword
                                      : l10n.hidePassword,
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
                                  ? l10n.passwordMin
                                  : null,
                              onFieldSubmitted: (_) => _login(),
                            ),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              value: _remember,
                              onChanged: (v) =>
                                  setState(() => _remember = v ?? false),
                              title: Text(l10n.rememberSession),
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
                              label: Text(l10n.loginCta),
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
                              l10n.quickAuth,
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
                        title: Text(l10n.biometricTitle),
                        subtitle: Text(l10n.biometricSubtitle),
                        trailing: FilledButton.tonal(
                          onPressed: _loading ? null : _biometric,
                          child: Text(l10n.biometricCta),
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
                                        l10n.emergencyTitle,
                                        style: text.titleMedium?.copyWith(
                                          color:
                                              context.estados.sobreEmergencia,
                                        ),
                                      ),
                                      Text(
                                        l10n.emergencySubtitle,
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
                      l10n.legalFooter,
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        color: context.colores.onSurfaceVariant,
                      ),
                    ),
                    if (kDebugMode)
                      Center(
                        child: TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, Routes.tipografia),
                          child: Text(l10n.typographySample),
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

String _rol(AppLocalizations l10n, UserRole rol) => switch (rol) {
  UserRole.asegurado => l10n.roleAsegurado,
  UserRole.inspector => l10n.roleInspector,
  UserRole.ajustador => l10n.roleAjustador,
  UserRole.supervisor => l10n.roleSupervisor,
  UserRole.admin => l10n.roleAdmin,
};

class _DemoUsersCard extends StatelessWidget {
  const _DemoUsersCard({required this.asegurado, required this.onPick});

  final bool asegurado;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                l10n.demoUsers(users.length, MockRepository.demoPassword),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            for (final u in users)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(u.email),
                subtitle: Text(_rol(l10n, u.role)),
                onTap: () => onPick(u.email),
              ),
          ],
        ),
      ),
    );
  }
}
