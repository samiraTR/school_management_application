class Period {
  final String label; // "P1", "Tiffin", etc.
  final int startMin; // e.g. 480 = 08:00
  final int endMin;
  final bool isTiffin;

  const Period({
    required this.label,
    required this.startMin,
    required this.endMin,
    this.isTiffin = false,
  });

  Duration get duration => Duration(minutes: endMin - startMin);
  String get startTime => _fmt(startMin);
  String get endTime => _fmt(endMin);

  static String _fmt(int min) {
    final h = min ~/ 60;
    final m = min % 60;
    final suffix = h < 12 ? 'AM' : 'PM';
    final hh = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '$hh:${m.toString().padLeft(2, '0')} $suffix';
  }
}
