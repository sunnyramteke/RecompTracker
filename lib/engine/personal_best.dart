import 'progression.dart';

enum PbKind { e1rm, repsAtWeight }

class Pb {
  const Pb(this.kind, this.value);
  final PbKind kind;
  final double value; // estimated 1RM in kg, or reps
  @override
  bool operator ==(Object other) =>
      other is Pb && other.kind == kind && other.value == value;
  @override
  int get hashCode => Object.hash(kind, value);
  @override
  String toString() => 'Pb($kind, $value)';
}

/// Personal bests set by [set] against every [earlier] set of the same exercise
/// (05 "Personal bests"): a higher Epley e1RM (≤ 10 reps, loaded sets only), or
/// more reps than ever at that exact weight. With no earlier sets (at that
/// weight, for reps) nothing is a PB, so a first session isn't all badges.
List<Pb> personalBests(LoggedSet set, Iterable<LoggedSet> earlier) {
  final out = <Pb>[];
  final now = set.weightKg > 0 ? e1rm(set.weightKg, set.amount) : null;
  if (now != null) {
    final before = earlier
        .where((s) => s.weightKg > 0)
        .map((s) => e1rm(s.weightKg, s.amount))
        .nonNulls;
    if (before.isNotEmpty && now > before.reduce((a, b) => a > b ? a : b)) {
      out.add(Pb(PbKind.e1rm, now));
    }
  }
  final same = earlier.where((s) => s.weightKg == set.weightKg);
  if (same.isNotEmpty &&
      set.amount > same.map((s) => s.amount).reduce((a, b) => a > b ? a : b)) {
    out.add(Pb(PbKind.repsAtWeight, set.amount.toDouble()));
  }
  return out;
}
