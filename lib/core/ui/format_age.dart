/// «Сколько времени назад»: без пакетов.
String formatAge(DateTime saved, DateTime now) {
  final diff = now.difference(saved);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} h ago';
  return '${diff.inDays} d ago';
}