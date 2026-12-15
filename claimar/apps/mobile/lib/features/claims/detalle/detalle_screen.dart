import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/theme/tema_app.dart';
import '../../../app/router/app_router.dart';
import '../../../core/constants/enums.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/mock_repository.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/accident_map.dart';
import '../../../shared/widgets/common_widgets.dart';

/// Informe / dashboard visual del caso (spec §8.2).
class CaseDetailScreen extends StatelessWidget {
  const CaseDetailScreen({super.key, required this.item});

  final ClaimCase item;

  String _link(ClaimCase c) => 'https://claimar.app/informe/demo-${c.id}';

  String _message(ClaimCase c) {
    final f = c.accidentDateTime;
    final fecha =
        '${f.day.toString().padLeft(2, '0')}/${f.month.toString().padLeft(2, '0')}/${f.year} '
        '${f.hour.toString().padLeft(2, '0')}:${f.minute.toString().padLeft(2, '0')}';
    final severidad = c.severityIa?.label ?? 'Pendiente';
    final confianza = c.severityConfidence == null
        ? ''
        : ' (${(c.severityConfidence! * 100).round()}% confianza)';
    final danos = c.damages.isEmpty
        ? '- Sin daños registrados'
        : c.damages
            .map((d) => '- ${d.part.label}: ${d.severity.label}')
            .join('\n');
    return '🚗 *ClaimAR - Informe de siniestro*\n'
        '\n'
        '📋 *Caso:* ${c.caseNumber}\n'
        '🚙 *Vehículo:* ${c.vehicle.description} (${c.vehicle.plate})\n'
        '📍 *Ubicación:* ${c.address}\n'
        '📅 *Fecha:* $fecha\n'
        '⚠️ *Tipo:* ${c.accidentType.label}\n'
        '🎯 *Severidad IA:* $severidad$confianza\n'
        '📌 *Estado:* ${c.status.label}\n'
        '\n'
        '🛠️ *Daños detectados:*\n'
        '$danos\n'
        '\n'
        '📝 *Observaciones:*\n'
        '${c.description}\n'
        '\n'
        '🔗 *Informe completo:* ${_link(c)}';
  }

  void _share(BuildContext context, ClaimCase c) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _ShareSheet(message: _message(c), link: _link(c)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = MockRepository.instance;
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final c = repo.caseById(item.id);
        if (c == null) {
          return const Scaffold(
            body: SafeArea(child: Center(child: Text('Caso no encontrado'))),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(c.caseNumber),
            leading: BackButton(onPressed: () => Navigator.of(context).pop(c)),
            actions: [
              _FavoriteButton(item: c),
              IconButton(
                tooltip: 'Compartir',
                icon: const Icon(Icons.share),
                onPressed: () => _share(context, c),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _HeaderCard(item: c),
                const SectionTitle('Severidad IA'),
                _SeverityCard(item: c),
                const SectionTitle('Cobertura'),
                CoverageCard(item: c, preliminary: repo.isAsegurado),
                if (!repo.isAsegurado &&
                    c.origin == CaseOrigin.autoinspeccion &&
                    c.status == CaseStatus.pendienteRevision)
                  FilledButton.icon(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      Routes.revisar,
                      arguments: c.id,
                    ),
                    icon: const Icon(Icons.rate_review),
                    label: const Text('Revisar reclamo'),
                  ),
                SectionTitle(
                  'Fotografías',
                  trailing: Text(
                    '${c.requiredPhotosTaken}/${PhotoAngle.requiredAngles.length}',
                  ),
                ),
                _Gallery(item: c),
                const SectionTitle('Lugar del siniestro'),
                AccidentMap(
                  latitude: c.latitude,
                  longitude: c.longitude,
                  address: c.address,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Simulado: se abriría Google Maps con la ruta',
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.directions),
                    label: const Text('Cómo llegar'),
                  ),
                ),
                const SectionTitle('Partes dañadas en AR'),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.view_in_ar, size: 32),
                    title: const Text('Vista de realidad aumentada'),
                    subtitle: Text(
                      c.damages.isEmpty
                          ? 'Disponible después del análisis IA'
                          : '${c.damages.length} parte(s) marcadas por severidad',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    enabled: c.damages.isNotEmpty,
                    onTap: () => Navigator.pushNamed(
                      context,
                      Routes.ar,
                      arguments: c.id,
                    ),
                  ),
                ),
                SectionTitle(
                  c.origin == CaseOrigin.autoinspeccion
                      ? 'Relato del asegurado'
                      : 'Observaciones del inspector',
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText(c.description),
                        const SizedBox(height: 8),
                        Text(
                          '${c.reportedByName ?? c.inspectorName} · ${formatDateTime(c.accidentDateTime)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SectionTitle('Compartir informe'),
                _ShareButtons(
                  onWhatsApp: () => _share(context, c),
                  onTelegram: () => _share(context, c),
                  onCopy: () {
                    Clipboard.setData(ClipboardData(text: _link(c)));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Enlace copiado')),
                    );
                  },
                ),
                const SizedBox(height: 16),
                if (!repo.isAsegurado &&
                    c.origin == CaseOrigin.campo &&
                    (c.status == CaseStatus.asignado ||
                        c.status == CaseStatus.enProgreso))
                  FilledButton.icon(
                    onPressed: c.hasAnalysis
                        ? () {
                            repo.updateStatus(c, CaseStatus.pendienteRevision);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Caso enviado a revisión'),
                              ),
                            );
                          }
                        : null,
                    icon: const Icon(Icons.send),
                    label: const Text('Enviar a revisión del ajustador'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FavoriteButton extends StatefulWidget {
  const _FavoriteButton({required this.item});

  final ClaimCase item;

  @override
  State<_FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<_FavoriteButton> {
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: widget.item.favorite
        ? 'Quitar de favoritos'
        : 'Añadir a favoritos',
    icon: Icon(widget.item.favorite ? Icons.star : Icons.star_border),
    onPressed: () =>
        setState(() => MockRepository.instance.toggleFavorite(widget.item)),
  );
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.item});

  final ClaimCase item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.vehicle.plate,
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                StatusChip(status: item.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${item.vehicle.description} · ${item.vehicle.color} · Póliza ${item.vehicle.policyNumber}',
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(item.origin.icon, size: 18),
                const SizedBox(width: 6),
                Expanded(child: Text(item.origin.label)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(item.accidentType.icon, size: 18),
                const SizedBox(width: 6),
                Expanded(child: Text(item.accidentType.label)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.schedule, size: 18),
                const SizedBox(width: 6),
                Text(formatDateTime(item.accidentDateTime)),
                const Spacer(),
                SyncIcon(synced: item.synced),
                const SizedBox(width: 4),
                Text(
                  item.synced ? 'Sincronizado' : 'Sin sincronizar',
                  style: text.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SeverityCard extends StatelessWidget {
  const _SeverityCard({required this.item});

  final ClaimCase item;

  @override
  Widget build(BuildContext context) {
    if (!item.hasAnalysis) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.auto_awesome),
          title: const Text('Sin análisis todavía'),
          subtitle: Text(
            item.requiredPhotosTaken < PhotoAngle.requiredAngles.length
                ? 'Faltan fotos obligatorias para analizar'
                : 'Toca para analizar las fotos con IA',
          ),
          trailing: const Icon(Icons.chevron_right),
          enabled: item.requiredPhotosTaken >= PhotoAngle.requiredAngles.length,
          onTap: () => Navigator.pushNamed(
            context,
            Routes.severidad,
            arguments: item.id,
          ),
        ),
      );
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, Routes.severidad, arguments: item.id),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SeverityGauge(
                severity: item.severityIa!,
                confidence: item.severityConfidence!,
                size: 150,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final d in item.damages.take(3))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 10,
                              color: context.estados.severidad(d.severity),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                d.part.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (item.fraudFlags.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber,
                              size: 16,
                              color: context.estados.peligro,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${item.fraudFlags.length} alerta(s)',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.estados.peligro,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 6),
                    const Text(
                      'Ver reporte completo ›',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({required this.item});

  final ClaimCase item;

  void _open(BuildContext context, PhotoAngle angle, CasePhoto photo) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog.fullscreen(
        backgroundColor: ColoresVisor.fondo,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                maxScale: 4,
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: PhotoThumb(angle: angle, photo: photo),
                ),
              ),
            ),
            Positioned(
              top: 32,
              left: 8,
              child: IconButton(
                icon: const Icon(Icons.close, color: ColoresVisor.texto),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 32,
              child: Text(
                '${angle.label}\n'
                '${formatDateTime(photo.timestamp)} · '
                '${formatCoords(photo.latitude, photo.longitude)} · '
                '${photo.resumenUbicacion}\n'
                'Origen: ${photo.fromGallery ? 'galería (revisar metadatos)' : 'cámara'}'
                '${photo.avisosCalidad.isEmpty ? '' : '\nAviso de calidad: ${photo.avisosCalidad.join(', ')}'}',
                style: const TextStyle(color: ColoresVisor.texto),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final angles = PhotoAngle.values.where(
      (a) => a.required || item.photoFor(a) != null,
    );
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: [
        for (final a in angles)
          PhotoThumb(
            angle: a,
            photo: item.photoFor(a),
            onTap: item.photoFor(a) == null
                ? null
                : () => _open(context, a, item.photoFor(a)!),
          ),
      ],
    );
  }
}

class _ShareButtons extends StatelessWidget {
  const _ShareButtons({
    required this.onWhatsApp,
    required this.onTelegram,
    required this.onCopy,
  });

  final VoidCallback onWhatsApp;
  final VoidCallback onTelegram;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onWhatsApp,
            icon: const Icon(Icons.chat),
            label: const Text('WhatsApp'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onTelegram,
            icon: const Icon(Icons.send),
            label: const Text('Telegram'),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.outlined(
          tooltip: 'Copiar enlace',
          onPressed: onCopy,
          icon: const Icon(Icons.link),
        ),
      ],
    );
  }
}

class _ShareSheet extends StatelessWidget {
  const _ShareSheet({required this.message, required this.link});

  final String message;
  final String link;

  Future<void> _copyMessage(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: message));
    if (!context.mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mensaje copiado. Pégalo en WhatsApp.'),
      ),
    );
  }

  Future<void> _sendTelegram(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: message));
    if (!context.mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Mensaje copiado. Para enviarlo por Telegram ejecuta el bot con '
          'TELEGRAM_BOT_TOKEN configurado (ver tools/telegram_bot/README.md).',
        ),
        duration: Duration(seconds: 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Compartir informe',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'WhatsApp: copia el mensaje listo para pegar. Telegram: envíalo con el bot.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.colores.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  message,
                  style: TextStyle(color: context.colores.onSecondaryContainer),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _copyMessage(context),
                icon: const Icon(Icons.chat),
                label: const Text('Copiar mensaje para WhatsApp'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _sendTelegram(context),
                icon: const Icon(Icons.send),
                label: const Text('Enviar por Telegram (bot)'),
              ),
              const SizedBox(height: 4),
              ListTile(
                leading: const Icon(Icons.link),
                title: const Text('Copiar solo el enlace'),
                subtitle: Text(link, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: link));
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enlace copiado')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
