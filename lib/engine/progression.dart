import '../plan/plan.dart';
import 'equipment.dart';

/// One logged set. [amount] is reps, or seconds for `unit: sec` exercises.
class LoggedSet {
  const LoggedSet(this.weightKg, this.amount, [this.rpe]);
  final double weightKg;
  final int amount;
  final double? rpe;
}

enum ProgressAction { start, increase, hold, stall, deload }

class Suggestion {
  const Suggestion(this.action, {this.weightKg, this.target});
  final ProgressAction action;
  final double? weightKg; // null when there is no history
  final int? target; // reps/seconds target override (AMRAP, bodyweight); null = plan target
}

class EquipmentSettings {
  const EquipmentSettings({
    this.dumbbells = defaultDumbbells,
    this.cableStep = 2.5,
  });
  final List<double> dumbbells; // ascending
  final double cableStep;
}

const defaultDumbbells = <double>[
  2.5,
  5,
  7.5,
  10,
  12.5,
  15,
  17.5,
  20,
  22.5,
  25,
  27.5,
  30,
  32.5,
  35,
  40,
];

/// Epley estimated 1RM, sets of 10 reps or fewer only (SPEC §5.4).
double? e1rm(double weightKg, int reps) =>
    reps > 10 || reps < 1 ? null : weightKg * (1 + reps / 30);

double _top(List<LoggedSet> s) =>
    s.map((x) => x.weightKg).reduce((a, b) => a > b ? a : b);
int _total(List<LoggedSet> s) => s.fold(0, (a, x) => a + x.amount);
double _round(double kg) => (kg * 2).round() / 2;

/// Next-session suggestion (SPEC §5.4). [history] is newest first, one entry per
/// past session of this exercise. [loadFactor] is 0.9 on deload weeks.
Suggestion suggestNext(
  Exercise e,
  List<List<LoggedSet>> history, {
  EquipmentSettings equipment = const EquipmentSettings(),
  double loadFactor = 1,
}) {
  final sessions = history.where((s) => s.isNotEmpty).toList();
  if (sessions.isEmpty) return const Suggestion(ProgressAction.start);
  final last = sessions.first;
  final w = _top(last);
  if (loadFactor < 1) {
    return Suggestion(ProgressAction.deload, weightKg: _round(w * loadFactor));
  }

  if (e.isAmrap) {
    final best = last.map((x) => x.amount).reduce((a, b) => a > b ? a : b);
    return Suggestion(ProgressAction.increase, weightKg: w, target: best + 1);
  }

  final hitAll =
      last.every((x) => x.amount >= e.repMax!) &&
      last.every((x) => x.rpe == null || x.rpe! <= 8);
  if (hitAll) {
    final kind = equipmentOf[e.id] ?? Equipment.bodyweight;
    switch (kind) {
      case Equipment.barbellUpper:
        return Suggestion(ProgressAction.increase, weightKg: w + 2.5);
      case Equipment.barbellLower:
        return Suggestion(ProgressAction.increase, weightKg: w + 5);
      case Equipment.cable:
        return Suggestion(
          ProgressAction.increase,
          weightKg: w + equipment.cableStep,
        );
      case Equipment.dumbbell:
        final next = equipment.dumbbells.where((d) => d > w).firstOrNull;
        return next == null
            ? Suggestion(ProgressAction.hold, weightKg: w)
            : Suggestion(ProgressAction.increase, weightKg: next);
      case Equipment.bodyweight:
        return Suggestion(
          ProgressAction.increase,
          weightKg: w,
          target: e.repMax! + 1,
        );
    }
  }

  // Stall: neither load nor total reps rose across the last 3 sessions.
  if (sessions.length >= 3 && w > 0) {
    bool gained(List<LoggedSet> later, List<LoggedSet> earlier) =>
        _top(later) > _top(earlier) || _total(later) > _total(earlier);
    if (!gained(sessions[0], sessions[1]) &&
        !gained(sessions[1], sessions[2])) {
      return Suggestion(ProgressAction.stall, weightKg: _round(w * 0.9));
    }
  }
  return Suggestion(ProgressAction.hold, weightKg: w);
}
