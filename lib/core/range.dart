/// A number or an inclusive `[min, max]` pair from plan.json (SPEC §4.1).
/// A scalar gives `min == max`.
class Range {
  const Range(this.min, this.max);
  const Range.single(num v) : this(v, v);

  final num min;
  final num max;

  /// Accepts `5`, `[5, 8]`, or a string like `"7-8"` / `"7"`.
  factory Range.fromJson(Object json) {
    if (json is num) return Range.single(json);
    if (json is List && json.length == 2 && json.every((e) => e is num)) {
      return Range(json[0] as num, json[1] as num);
    }
    if (json is String) {
      final parts = json.split('-').map((s) => num.tryParse(s.trim())).toList();
      if (parts.length == 1 && parts[0] != null) return Range.single(parts[0]!);
      if (parts.length == 2 && parts[0] != null && parts[1] != null) {
        return Range(parts[0]!, parts[1]!);
      }
    }
    throw FormatException('Not a number or [min, max] range: $json');
  }

  Object toJson() => min == max ? min : [min, max];

  bool get isSingle => min == max;
  bool contains(num v) => v >= min && v <= max;
  Range operator +(num d) => Range(min + d, max + d);

  @override
  bool operator ==(Object other) =>
      other is Range && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);

  @override
  String toString() => isSingle ? _fmt(min) : '${_fmt(min)}–${_fmt(max)}';

  static String _fmt(num n) =>
      n == n.roundToDouble() ? n.round().toString() : '$n';
}
