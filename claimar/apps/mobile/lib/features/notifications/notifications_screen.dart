import 'package:flutter/material.dart';

import '../../design_system/theme/tema_app.dart';
import '../../app/router/app_router.dart';
import '../../core/utils/formatters.dart';
import '../../shared/models/mock_repository.dart';

/// Notificaciones (simulan push FCM: nuevo caso, cambio de estado, sync).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = MockRepository.instance;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          IconButton(
            tooltip: 'Marcar todas como leídas',
            onPressed: repo.markAllRead,
            icon: const Icon(Icons.done_all),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            final items = repo.notifications;
            if (items.isEmpty) {
              return const Center(child: Text('No tienes notificaciones'));
            }
            return ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final n = items[i];
                return ListTile(
                  leading: CircleAvatar(child: Icon(n.kind.icon)),
                  title: Text(
                    n.title,
                    style: TextStyle(
                      fontWeight: n.read ? FontWeight.normal : FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(n.body),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        timeAgo(n.date),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (!n.read)
                        Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Icon(
                            Icons.circle,
                            size: 10,
                            color: context.colores.secondary,
                          ),
                        ),
                    ],
                  ),
                  onTap: () {
                    repo.markRead(n);
                    if (n.caseId != null) {
                      Navigator.pushNamed(
                        context,
                        Routes.detalleCaso,
                        arguments: n.caseId,
                      );
                    }
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
