import '../plan/plan.dart';
import 'nutrition.dart';
import 'plan_clock.dart';

enum SlotState { eaten, current, upcoming, skipped }

/// Slot names live in the UI; [slot] is the plan's slot id.
class SlotRow {
  const SlotRow({
    required this.slot,
    required this.time,
    required this.kcal,
    required this.dishes,
    required this.state,
  });
  final String slot;
  final String time;
  final double kcal;
  final List<String> dishes;
  final SlotState state;
}

class DayNutrition {
  const DayNutrition({
    required this.plannedKcal,
    required this.eatenKcal,
    required this.proteinEatenG,
    required this.proteinTargetG,
    required this.carbsEatenG,
    required this.carbsPlannedG,
    required this.fatEatenG,
    required this.fatPlannedG,
    required this.currentSlot,
    required this.slots,
  });
  final double plannedKcal;
  final double eatenKcal;
  final double proteinEatenG;
  final double proteinTargetG; // week's protein minimum
  final double carbsEatenG;
  final double carbsPlannedG;
  final double fatEatenG;
  final double fatPlannedG;
  final String? currentSlot;
  final List<SlotRow> slots; // non-empty slots, time order

  double get leftKcal => (plannedKcal - eatenKcal).clamp(0, double.infinity);
  double get overBy => (eatenKcal - plannedKcal).clamp(0, double.infinity);
  bool get proteinHit => proteinEatenG >= proteinTargetG;
}

/// `foods[id].name` up to the first comma, parentheses removed.
String dishShortName(String name) => name
    .split(',')
    .first
    .replaceAll(RegExp(r'\s*\([^)]*\)'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// [eaten] / [skipped] are slot ids; [swaps] as in [menuFor]. Pure: no clock needed.
DayNutrition dayNutrition(
  Plan plan,
  PlanDay day, {
  Map<String, List<String>> swaps = const {},
  Set<String> eaten = const {},
  Set<String> skipped = const {},
}) {
  final menu = menuFor(plan, day, swaps: swaps);
  final planned = dayTotals(menu);
  final done = dayTotals(menu, eaten: eaten);
  final live = [
    for (final m in menu)
      if (m.items.isNotEmpty) m,
  ];
  final current = live
      .where((m) => !eaten.contains(m.slot) && !skipped.contains(m.slot))
      .firstOrNull
      ?.slot;
  return DayNutrition(
    plannedKcal: planned.kcal,
    eatenKcal: done.kcal,
    proteinEatenG: done.proteinG,
    proteinTargetG: nutritionTargetFor(plan, day.week).proteinG.min.toDouble(),
    carbsEatenG: done.carbG,
    carbsPlannedG: planned.carbG,
    fatEatenG: done.fatG,
    fatPlannedG: planned.fatG,
    currentSlot: current,
    slots: [
      for (final m in live)
        SlotRow(
          slot: m.slot,
          time: m.time,
          kcal: m.macros.kcal,
          dishes: {for (final i in m.items) dishShortName(i.food.name)}
              .toList(),
          state: eaten.contains(m.slot)
              ? SlotState.eaten
              : skipped.contains(m.slot)
              ? SlotState.skipped
              : m.slot == current
              ? SlotState.current
              : SlotState.upcoming,
        ),
    ],
  );
}
