// Pure formatting for the medium widget's stat lines (02 §Home-screen widget).

String _trim(double v, int decimals) {
  final s = v.toStringAsFixed(decimals);
  return s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;
}

String _k(double v) => v >= 1000 ? '${_trim(v / 1000, 1)}k' : _trim(v, 1);

/// "84 g · 41 to go"; "done" once the target is met.
String protein(double value, double target) =>
    _line('${_trim(value, 1)} g', target - value, _trim);

/// "3.2k · 3.8k to go".
String steps(double value, double target) =>
    _line(_k(value), target - value, (v, _) => _k(v));

/// "1.25 L · 1.75 to go".
String water(double value, double target) =>
    _line('${_trim(value, 2)} L', target - value, (v, _) => _trim(v, 2));

String _line(String have, double left, String Function(double, int) fmt) =>
    left <= 0 ? '$have · done' : '$have · ${fmt(left, 1)} to go';
