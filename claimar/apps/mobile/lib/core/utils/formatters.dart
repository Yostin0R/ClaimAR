String _two(int n) => n.toString().padLeft(2, '0');

/// Fecha corta: 15/11/2026 14:30
String formatDateTime(DateTime d) =>
    '${_two(d.day)}/${_two(d.month)}/${d.year} ${_two(d.hour)}:${_two(d.minute)}';

String formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

/// Tiempo relativo en español: "hace 5 min", "hace 2 h", "hace 3 días".
String timeAgo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'ahora';
  if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'hace ${diff.inHours} h';
  if (diff.inDays == 1) return 'ayer';
  return 'hace ${diff.inDays} días';
}

String formatCoords(double lat, double lng) =>
    '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

String percent(double v) => '${(v * 100).round()}%';
