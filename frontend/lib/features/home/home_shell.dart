import 'package:flutter/material.dart';

import '../../core/constants/enums.dart';
import '../../shared/data/mock_repository.dart';
import '../cases_list/cases_list_screen.dart';
import '../notifications/notifications_screen.dart';
import '../offline_sync/sync_screen.dart';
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
  final _pagesKey = GlobalKey();

  late final List<_Tab> _tabs = [
    if (_repo.currentUser?.role == UserRole.inspector)
      _Tab(
        const ReviewInboxScreen(),
        Icons.rate_review_outlined,
        Icons.rate_review,
        'Revisar',
        (r) => r.pendingReviews.length,
      ),
    _Tab(
      const CasesListScreen(),
      Icons.assignment_outlined,
      Icons.assignment,
      _repo.isAsegurado ? 'Reclamos' : 'Casos',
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
    const _Tab(ProfileScreen(), Icons.person_outline, Icons.person, 'Perfil'),
  ];

  @override
  Widget build(BuildContext context) {
    // MediaQuery mide el ancho disponible; 600 dp separa navegación compacta
    // de navegación lateral sin inferir el tipo de dispositivo.
    final compact = MediaQuery.sizeOf(context).width < 600;
    final pages = IndexedStack(
      key: _pagesKey,
      index: _index,
      children: [for (final t in _tabs) t.page],
    );
    return Scaffold(
      body: SafeArea(
        child: compact
            ? pages
            : Row(
                children: [
                  ListenableBuilder(
                    listenable: _repo,
                    builder: (context, _) => NavigationRail(
                      selectedIndex: _index,
                      onDestinationSelected: (i) => setState(() => _index = i),
                      labelType: NavigationRailLabelType.all,
                      destinations: [
                        for (final t in _tabs)
                          NavigationRailDestination(
                            icon: _badged(t, Icon(t.icon)),
                            selectedIcon: Icon(t.selectedIcon),
                            label: Text(t.label),
                          ),
                      ],
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: pages),
                ],
              ),
      ),
      bottomNavigationBar: compact
          ? ListenableBuilder(
              listenable: _repo,
              builder: (context, _) => NavigationBar(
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
            )
          : null,
    );
  }

  Widget _badged(_Tab t, Widget icon) {
    final n = t.badge?.call(_repo) ?? 0;
    return Badge(isLabelVisible: n > 0, label: Text('$n'), child: icon);
  }
}
