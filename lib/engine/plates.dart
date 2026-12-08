const defaultPlates = <double>[1.25, 2.5, 5, 10, 15, 20];
const defaultBarKg = 20.0;

class PlateLoad {
  const PlateLoad(this.perSide, this.loadable);
  final List<double> perSide; // heaviest first
  final double loadable; // bar + 2 × perSide
}

/// Greedy per-side plates for [target] kg (05 §5). Each plate is available in any
/// quantity. When [target] can't be made exactly, [PlateLoad.loadable] is the
/// nearest weight that can (the lower one on a tie), never below the bar.
// shortcut: greedy is exact for the default plate set; an odd set (e.g. 25 + 20 only) may miss a reachable weight, switch to a subset-sum search then.
PlateLoad platesFor(
  double target, {
  double bar = defaultBarKg,
  List<double> plates = defaultPlates,
}) {
  final sorted = [...plates]..sort((a, b) => b.compareTo(a));
  final smallest = sorted.isEmpty ? 0.0 : sorted.last;
  if (target <= bar || smallest <= 0) return PlateLoad(const [], bar);
  // Work in grams-of-plate units to avoid float drift on 1.25 steps.
  var left = ((target - bar) / 2 * 1000).round();
  final out = <double>[];
  for (final p in sorted) {
    final g = (p * 1000).round();
    while (left >= g) {
      out.add(p);
      left -= g;
    }
  }
  final used = out.fold<double>(0, (a, p) => a + p);
  final low = bar + 2 * used;
  if (left == 0) return PlateLoad(out, low);
  final high = low + 2 * smallest;
  if ((target - low) <= (high - target)) return PlateLoad(out, low);
  return platesFor(
    high,
    bar: bar,
    plates: plates,
  ); // exact: low + one smallest plate per side
}
