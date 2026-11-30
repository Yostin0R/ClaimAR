import 'package:flutter/material.dart';

import '../../shared/data/mock_repository.dart';
import '../cases_list/cases_list_screen.dart';
import '../notifications/notifications_screen.dart';
import '../offline_sync/sync_screen.dart';
import '../settings/profile_screen.dart';

/// Contenedor principal con barra de navegación inferior.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _repo = MockRepository.instance;

  static const _pages = [
    CasesListScreen(),
    NotificationsScreen(),
    SyncScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: ListenableBuilder(
        listenable: _repo,
        builder: (context, _) {
          final unread = _repo.unreadCount;
          final pending = _repo.pendingSync.length;
          return NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.assignment_outlined),
                selectedIcon: Icon(Icons.assignment),
                label: 'Casos',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.notifications_outlined),
                ),
                selectedIcon: const Icon(Icons.notifications),
                label: 'Avisos',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: pending > 0,
                  label: Text('$pending'),
                  child: const Icon(Icons.cloud_sync_outlined),
                ),
                selectedIcon: const Icon(Icons.cloud_sync),
                label: 'Sincronizar',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Perfil',
              ),
            ],
          );
        },
      ),
    );
  }
}
