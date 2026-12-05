String _two(int n) => n.toString().padLeft(2, '0');

/// 00:38
String fmtMmSs(Duration d) {
  final s = d.inSeconds < 0 ? 0 : d.inSeconds;
  return '${_two(s ~/ 60)}:${_two(s % 60)}';
}

/// 00:16:05
String fmtHms(Duration d) {
  final s = d.inSeconds < 0 ? 0 : d.inSeconds;
  return '${_two(s ~/ 3600)}:${_two((s % 3600) ~/ 60)}:${_two(s % 60)}';
}

/// 53 or 21.5 (no trailing ".0").
String fmtNum(double v) => v == v.roundToDouble() ? '${v.toInt()}' : '$v';

/// Reads a number typed with a decimal point or comma; null if empty or bad.
double? parseNum(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

/// `14 Nov`
String shortDate(DateTime t) {
  const m = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final l = t.toLocal();
  return '${l.day} ${m[l.month - 1]}';
}

/// `3 h 10 min`, `45 min`, `2 d 3 h`: a span to read, rounded to minutes.
String fmtSpan(Duration d) {
  final mins = d.inMinutes.abs();
  if (mins < 60) return '$mins min';
  final h = mins ~/ 60;
  if (h < 24) return mins % 60 == 0 ? '$h h' : '$h h ${mins % 60} min';
  final days = h ~/ 24;
  return h % 24 == 0 ? '$days d' : '$days d ${h % 24} h';
}
