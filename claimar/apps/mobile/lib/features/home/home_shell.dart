import 'package:flutter/material.dart';

import '../../core/constants/enums.dart';
import '../../shared/data/mock_repository.dart';
import '../cases_list/cases_list_screen.dart';
import '../notifications/notifications_screen.dart';
import '../offline_sync/sync_screen.dart';
import '../policies/policies_screen.dart';
import '../review/review_inbox_screen.dart';
import '../settings/profile_screen.dart';

/// Contenedor principal con barra de navegación inferior.
/// Las pestañas cambian según el rol: el inspector tiene además la
/// bandeja "Revisar" con los reclamos enviados por asegurados.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _Tab {
  const _Tab(this.page, this.icon, this.selectedIcon, this.label, [this.badge]);

  final Widget page;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int Function(MockRepository repo)? badge;
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _repo = MockRepository.instance;

  late final List<_Tab> _tabs = [
    if (_repo.currentUser?.role == UserRole.inspector)
      _Tab(
        const ReviewInboxScreen(),
        Icons.rate_review_outlined,
        Icons.rate_review,
        'Reclamos',
        (r) => r.pendingReviews.length,
      ),
    _Tab(
      const CasesListScreen(),
      Icons.assignment_outlined,
      Icons.assignment,
      _repo.isAsegurado ? 'Mis reclamos' : 'Casos',
    ),
    if (_repo.isAsegurado)
      const _Tab(
        PoliciesScreen(),
        Icons.verified_user_outlined,
        Icons.verified_user,
        'Pólizas',
      ),
    _Tab(
      const NotificationsScreen(),
      Icons.notifications_outlined,
      Icons.notifications,
      'Avisos',
      (r) => r.unreadCount,
    ),
    _Tab(
      const SyncScreen(),
      Icons.cloud_sync_outlined,
      Icons.cloud_sync,
      'Sincronizar',
      (r) => r.pendingSync.length,
    ),
    _Tab(
      const ProfileScreen(),
      Icons.person_outline,
      Icons.person,
      _repo.currentUser?.role == UserRole.inspector ? 'Perito' : 'Perfil',
    ),
  ];

  /// Llave fija del contenido: al pasar de barra a riel (girar el teléfono o
  /// agrandar la ventana) el IndexedStack cambia de padre, y con la
  /// GlobalKey Flutter lo mueve en vez de recrearlo, así cada pestaña
  /// conserva su estado (filtros, desplazamiento, formularios).
  final _contenidoKey = GlobalKey();

  /// Ancho desde el que se usa el riel lateral.
  ///
  /// Herramienta: `MediaQuery.sizeOf`, porque la navegación principal
  /// depende del ancho de toda la ventana, no del de un widget. Umbral 600
  /// dp: es el inicio de la clase "mediana" de Material 3. Bajo 600 la
  /// barra inferior queda al alcance del pulgar (ley de Fitts); desde 600
  /// (teléfono en horizontal, plegable abierto, tableta) la barra robaría
  /// alto útil y el riel aprovecha el ancho sobrante. No se decide por tipo
  /// de dispositivo: un teléfono girado también pasa a riel.
  static const anchoRiel = 600.0;

  @override
  Widget build(BuildContext context) {
    final usarRiel = MediaQuery.sizeOf(context).width >= anchoRiel;
    final contenido = IndexedStack(
      key: _contenidoKey,
      index: _index,
      children: [for (final t in _tabs) t.page],
    );
    return ListenableBuilder(
      listenable: _repo,
      builder: (context, _) {
        if (usarRiel) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  NavigationRail(
                    selectedIndex: _index,
                    onDestinationSelected: (i) => setState(() => _index = i),
                    destinations: [
                      for (final t in _tabs)
                        NavigationRailDestination(
                          icon: _badged(t, Icon(t.icon)),
                          selectedIcon: Icon(t.selectedIcon),
                          label: Text(t.label),
                        ),
                    ],
                  ),
                  const VerticalDivider(),
                  Expanded(child: contenido),
                ],
              ),
            ),
          );
        }
        return Scaffold(
          body: contenido,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              for (final t in _tabs)
                NavigationDestination(
                  icon: _badged(t, Icon(t.icon)),
                  selectedIcon: Icon(t.selectedIcon),
                  label: t.label,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _badged(_Tab t, Widget icon) {
    final n = t.badge?.call(_repo) ?? 0;
    return Badge(isLabelVisible: n > 0, label: Text('$n'), child: icon);
  }
}
