import 'equipment.dart';
import 'progression.dart';

/// Muscle names as shown in the UI; anything else is title-cased.
const _muscleLabels = {'middle back': 'Mid back', 'abdominals': 'Abs'};

String muscleLabel(String m) =>
    _muscleLabels[m] ?? (m.isEmpty ? m : m[0].toUpperCase() + m.substring(1));

/// Library has no display names; plan names win, else the id as words.
String exerciseDisplayName(Map<String, String> planNames, String id) =>
    planNames[id] ?? muscleLabel(id.replaceAll('_', ' '));

/// One row of the exercise library.
class LibraryItem {
  const LibraryItem({
    required this.id,
    required this.name,
    required this.muscle,
    required this.equipment,
    this.today = false,
    this.inPhase = false,
  });
  final String id, name, muscle, equipment;
  final bool today, inPhase;
}

/// Name search (case-insensitive substring), filters, then today's exercises
/// first, then this phase, then A–Z within each group.
List<LibraryItem> searchLibrary(
  List<LibraryItem> items, {
  String query = '',
  String? muscle,
  String? equipment,
  bool onlyPhase = false,
}) {
  final q = query.trim().toLowerCase();
  final out = items
      .where(
        (i) =>
            (q.isEmpty || i.name.toLowerCase().contains(q)) &&
            (muscle == null || i.muscle == muscle) &&
            (equipment == null || i.equipment == equipment) &&
            (!onlyPhase || i.inPhase),
      )
      .toList();
  int rank(LibraryItem i) => i.today ? 0 : (i.inPhase ? 1 : 2);
  out.sort((a, b) {
    final r = rank(a).compareTo(rank(b));
    return r != 0 ? r : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return out;
}

/// The heaviest set of a session (more reps/seconds breaks a tie).
LoggedSet topSet(List<LoggedSet> sets) => sets.reduce(
  (a, b) =>
      b.weightKg > a.weightKg ||
          (b.weightKg == a.weightKg && b.amount > a.amount)
      ? b
      : a,
);

/// Best Epley e1RM over [sessions]; null when no set qualifies (SPEC §5.4).
double? bestE1rm(List<List<LoggedSet>> sessions) {
  double? best;
  for (final s in sessions.expand((x) => x)) {
    final v = e1rm(s.weightKg, s.amount);
    if (v != null && (best == null || v > best)) best = v;
  }
  return best;
}

/// Filter-chip label; ids outside the plan (Phase 3 extras) count as bodyweight.
String equipmentLabel(String id) => switch (equipmentOf[id]) {
  Equipment.barbellUpper || Equipment.barbellLower => 'Barbell',
  Equipment.dumbbell => 'Dumbbell',
  Equipment.cable => 'Cable',
  _ => 'Bodyweight',
};
