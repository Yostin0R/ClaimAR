import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/constants/enums.dart';
import '../../core/constants/imagenes.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/idioma.dart';
import '../../tema/tema_app.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/data/mock_repository.dart';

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

  /// Intentos de contraseña antes de bloquear el botón (se muestra con el
  /// plural `loginIntentosRestantes`: 2, 1 y 0).
  static const _maxIntentos = 3;
  int _intentos = _maxIntentos;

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
      setState(() => _intentos--);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).loginErrorCredenciales),
        ),
      );
      return;
    }
    Navigator.pushReplacementNamed(context, Routes.home);
  }

  Future<void> _biometric() async {
    setState(() => _loading = true);
    await _repo.loginBiometric();
    if (!mounted) return;
    setState(() => _intentos = _maxIntentos);
    Navigator.pushReplacementNamed(context, Routes.home);
  }

  void _emergency() {
    final t = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(Icons.sos, color: context.estados.emergencia, size: 40),
        title: Text(t.loginAsistenciaTitulo),
        content: Text(t.loginAsistenciaTexto),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.loginEntendido),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = AppLocalizations.of(context);
    final idioma = Localizations.localeOf(context).toLanguageTag();
    // Logotipo por modo: la variante oscura tiene el fondo claro para que
    // no se pierda sobre la superficie oscura.
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final bloqueado = _intentos <= 0;
    // Con letra grande (200 %) los segmentos quitan sus íconos para que
    // "Inspectors" no se parta en dos renglones.
    final letraGrande = MediaQuery.textScalerOf(context).scale(10) > 15;
    return Scaffold(
      appBar: AppBar(toolbarHeight: 48, actions: const [_SelectorIdioma()]),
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
                        oscuro ? Imagenes.logoOscuro : Imagenes.logo,
                        width: 72,
                        height: 72,
                        semanticLabel: t.logoSemantica,
                      ),
                    ),
                    AppSpacing.gapMd,
                    Text(
                      t.appNombre,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall,
                    ),
                    Text(
                      t.loginSubtitulo,
                      textAlign: TextAlign.center,
                      style: text.titleSmall?.copyWith(
                        color: context.colores.onSurfaceVariant,
                      ),
                    ),
                    AppSpacing.gapXl,
                    // Ley de Hick: dos perfiles explícitos reducen la elección
                    // a una sola decisión antes del formulario.
                    SegmentedButton<bool>(
                      showSelectedIcon: !letraGrande,
                      segments: [
                        ButtonSegment(
                          value: true,
                          icon: letraGrande
                              ? null
                              : const Icon(Icons.person_outline),
                          label: Text(t.loginPerfilAsegurado),
                        ),
                        ButtonSegment(
                          value: false,
                          icon: letraGrande
                              ? null
                              : const Icon(Icons.badge_outlined),
                          label: Text(t.loginPerfilPeritos),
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
                                labelText: t.loginCorreo,
                                prefixIcon: const Icon(Icons.mail_outline),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return t.loginCorreoVacio;
                                }
                                if (!v.contains('@')) {
                                  return t.loginCorreoInvalido;
                                }
                                return null;
                              },
                            ),
                            AppSpacing.gapLg,
                            TextFormField(
                              controller: _password,
                              obscureText: _obscure,
                              decoration: InputDecoration(
                                labelText: t.loginContrasena,
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  tooltip: _obscure
                                      ? t.loginMostrarContrasena
                                      : t.loginOcultarContrasena,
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
                                  ? t.loginContrasenaCorta
                                  : null,
                              onFieldSubmitted: (_) => _login(),
                            ),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              value: _remember,
                              onChanged: (v) =>
                                  setState(() => _remember = v ?? false),
                              title: Text(t.loginRecordar),
                            ),
                            FilledButton.icon(
                              onPressed: (_loading || bloqueado)
                                  ? null
                                  : _login,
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
                              label: Text(t.loginIniciar),
                            ),
                            if (_intentos < _maxIntentos) ...[
                              AppSpacing.gapSm,
                              Text(
                                t.loginIntentosRestantes(_intentos),
                                textAlign: TextAlign.center,
                                style: text.bodyMedium?.copyWith(
                                  color: bloqueado
                                      ? context.colores.error
                                      : context.colores.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    AppSpacing.gapLg,
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        // flex 4: el separador usa hasta 4/6 del ancho y no
                        // parte palabras largas (AUTENTICACIÓN, Inter).
                        Flexible(
                          flex: 4,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            child: Text(
                              t.loginSeparadorRapido,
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
                        title: Text(t.loginBiometriaTitulo),
                        subtitle: Text(t.loginBiometriaSubtitulo),
                        trailing: FilledButton.tonal(
                          onPressed: _loading ? null : _biometric,
                          child: Text(t.loginIngresar),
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
                                        t.loginEmergenciaTitulo,
                                        style: text.titleMedium?.copyWith(
                                          color:
                                              context.estados.sobreEmergencia,
                                        ),
                                      ),
                                      Text(
                                        t.loginEmergenciaSubtitulo,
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
                                  semanticLabel: t.loginEmergenciaSemantica,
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
                      t.loginPie,
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        color: context.colores.onSurfaceVariant,
                      ),
                    ),
                    // Fecha larga en el idioma activo (intl: "domingo, 13 de
                    // diciembre de 2026" / "Sunday, December 13, 2026").
                    Text(
                      t.loginFechaHoy(DateTime.now()),
                      key: ValueKey('fecha-$idioma'),
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        color: context.colores.onSurfaceVariant,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => Navigator.pushNamed(
                        context,
                        Routes.muestraTipografica,
                      ),
                      icon: const Icon(Icons.text_fields),
                      label: Text(t.muestraEnlace),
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
    final t = AppLocalizations.of(context);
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
                t.loginUsuariosPrueba(
                  users.length,
                  MockRepository.demoPassword,
                ),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            for (final u in users)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(u.email),
                subtitle: Text(_nombreRol(t, u.role)),
                onTap: () => onPick(u.email),
              ),
          ],
        ),
      ),
    );
  }
}

/// Nombre del rol en el idioma activo (el `label` del enum queda para las
/// pantallas que todavía no pasan por el ARB).
String _nombreRol(AppLocalizations t, UserRole rol) => switch (rol) {
  UserRole.asegurado => t.rolAsegurado,
  UserRole.inspector => t.rolInspector,
  UserRole.ajustador => t.rolAjustador,
  UserRole.supervisor => t.rolSupervisor,
  UserRole.admin => t.rolAdmin,
};

/// Selector de idioma (reto): Idioma del teléfono, Español o English.
/// Cambia `idiomaApp` y el MaterialApp se reconstruye en el idioma elegido.
class _SelectorIdioma extends StatelessWidget {
  const _SelectorIdioma();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final opciones = <(Locale?, String)>[
      (null, t.idiomaTelefono),
      (const Locale('es'), t.idiomaEspanol),
      (const Locale('en'), t.idiomaIngles),
    ];
    return ValueListenableBuilder<Locale?>(
      valueListenable: idiomaApp,
      builder: (context, actual, _) => PopupMenuButton<Locale?>(
        tooltip: t.idiomaTooltip,
        icon: const Icon(Icons.translate),
        onSelected: (l) => idiomaApp.value = l,
        itemBuilder: (_) => [
          for (final (locale, nombre) in opciones)
            CheckedPopupMenuItem<Locale?>(
              value: locale,
              checked: actual == locale,
              child: Text(nombre),
            ),
        ],
      ),
    );
  }
}
