import 'package:flutter/material.dart';

import '../../design_system/theme/tema_app.dart';
import '../../core/utils/formatters.dart';
import '../../shared/models/mock_repository.dart';

/// Estado offline / cola de sincronización (simulado).
class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  final _repo = MockRepository.instance;

  Future<void> _sync() async {
    try {
      final n = await _repo.syncAll();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            n == 0 ? 'Todo está sincronizado' : '$n caso(s) sincronizados',
          ),
        ),
      );
    } on StateError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sincronización')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _repo,
          builder: (context, _) {
            final pending = _repo.pendingSync;
            final offline = _repo.offlineMode;
            final syncing = _repo.sincronizando;
            final cola = _repo.colaFotos;
            final photos = pending.fold<int>(
              0,
              (s, c) => s + c.photos.where((p) => !p.synced).length,
            );
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: offline
                      ? context.estados.avisoSuave
                      : context.estados.exitoSuave,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          offline ? Icons.cloud_off : Icons.cloud_done,
                          size: 40,
                          color: offline
                              ? context.estados.aviso
                              : context.estados.exito,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                offline ? 'Sin conexión' : 'Conectado',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: context.colores.onSurface,
                                    ),
                              ),
                              Text(
                                _repo.lastSync == null
                                    ? 'Nunca sincronizado'
                                    : 'Última sincronización: ${timeAgo(_repo.lastSync!)}',
                                style: TextStyle(
                                  color: context.colores.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Simular modo sin conexión'),
                  subtitle: const Text(
                    'Las fotos se guardan en el equipo y se suben solas al '
                    'volver la conexión',
                  ),
                  value: offline,
                  onChanged: _repo.setOfflineMode,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _Stat(
                        label: 'Casos pendientes',
                        value: '${pending.length}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Stat(label: 'Fotos pendientes', value: '$photos'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: syncing ? null : _sync,
                  icon: syncing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync),
                  label: Text(
                    syncing ? 'Subiendo fotos…' : 'Sincronizar ahora',
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
                const SizedBox(height: 16),
                if (syncing) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
                if (cola.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: Text(
                      'Fotos en cola (${cola.length})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                for (final (i, (caso, foto)) in cola.indexed)
                  ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox.square(
                        dimension: 48,
                        child: foto.image != null
                            ? Image.memory(foto.image!, fit: BoxFit.cover)
                            : ColoredBox(
                                color: context.colores.surfaceContainerHigh,
                                child: Icon(
                                  foto.angle.icon,
                                  color: context.colores.onSurfaceVariant,
                                ),
                              ),
                      ),
                    ),
                    title: Text('${caso.caseNumber} · ${foto.angle.label}'),
                    subtitle: Text(
                      '${formatTime(foto.timestamp)} · ${foto.resumenUbicacion}',
                    ),
                    trailing: syncing && i == 0
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            offline
                                ? Icons.cloud_off
                                : Icons.cloud_upload_outlined,
                            color: context.estados.aviso,
                          ),
                  ),
                if (cola.isEmpty && pending.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'No hay nada pendiente: todo está en el servidor.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
