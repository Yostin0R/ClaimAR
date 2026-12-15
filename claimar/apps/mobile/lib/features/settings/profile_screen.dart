import 'package:flutter/material.dart';

import '../../app/router/app_router.dart';
import '../../design_system/theme/app_spacing.dart';
import '../../shared/models/mock_repository.dart';
import '../../design_system/theme/tema_app.dart';

/// Perfil y ajustes del usuario.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _wifiOnly = true;
  bool _push = true;
  bool _biometric = false;

  @override
  Widget build(BuildContext context) {
    final repo = MockRepository.instance;
    final user = repo.currentUser;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: SafeArea(
        child: ListView(
          children: [
            const SizedBox(height: 16),
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: scheme.primaryContainer,
                child: Text(
                  user?.initials ?? '?',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(color: scheme.onPrimaryContainer),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                user?.fullName ?? '',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Center(child: Chip(label: Text(user?.role.label ?? ''))),
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: Text(user?.email ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: Text(user?.phone ?? ''),
            ),
            const Divider(),
            // Reto de la ficha: selector de tema con ValueNotifier. "Sistema"
            // sigue la cortina de ajustes rápidos del teléfono.
            ListTile(
              leading: const Icon(Icons.brightness_6_outlined),
              title: const Text('Tema'),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: ValueListenableBuilder<ThemeMode>(
                  valueListenable: modoTema,
                  builder: (context, modo, _) => SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.settings_suggest_outlined),
                        label: Text('Sistema'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Claro'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Oscuro'),
                      ),
                    ],
                    selected: {modo},
                    onSelectionChanged: (s) => modoTema.value = s.first,
                  ),
                ),
              ),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.wifi),
              title: const Text('Sincronizar solo con WiFi'),
              value: _wifiOnly,
              onChanged: (v) => setState(() => _wifiOnly = v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: const Text('Notificaciones push'),
              value: _push,
              onChanged: (v) => setState(() => _push = v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.fingerprint),
              title: const Text('Ingreso con huella'),
              value: _biometric,
              onChanged: (v) => setState(() => _biometric = v),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Acerca de ClaimAR'),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'ClaimAR',
                applicationVersion: '1.0.0 (datos simulados)',
                children: const [
                  Text(
                    'App de reclamos vehiculares: el asegurado reporta, la IA '
                    'sugiere severidad y cobertura y el inspector confirma.',
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.logout, color: scheme.error),
              title: Text(
                'Cerrar sesión',
                style: TextStyle(color: scheme.error),
              ),
              onTap: () {
                repo.logout();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  Routes.login,
                  (_) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
