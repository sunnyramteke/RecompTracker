import '../core/range.dart';
import '../plan/plan.dart';
import 'plan_clock.dart';

const kcalFloor = 1700;

class KcalTarget {
  const KcalTarget(this.kcal, {this.maintenance = false});
  final Range?
  kcal; // null: a rule would go below the floor → "talk to your doctor"
  final bool maintenance;
  bool get talkToDoctor => kcal == null;
}

NutritionTarget nutritionTargetFor(Plan plan, int week) =>
    plan.nutritionTargets.firstWhere((t) => t.weeks.contains(week));

/// Week target → maintenance override → accepted offset → 1,700 floor (SPEC §5.6).
KcalTarget kcalTarget(Plan plan, int week, {num kcalOffset = 0}) {
  final maintenance = plan.maintenanceWeeks.weeks.contains(week);
  final base = maintenance
      ? Range.single(plan.maintenanceWeeks.kcal)
      : nutritionTargetFor(plan, week).kcal;
  final kcal = base + kcalOffset;
  return KcalTarget(
    kcal.min < kcalFloor ? null : kcal,
    maintenance: maintenance,
  );
}

int stepsTarget(Plan plan, int week, {int stepOffset = 0}) =>
    plan.dailyTargets.steps.firstWhere((s) => s.weeks.contains(week)).steps +
    stepOffset;

class MenuItem {
  const MenuItem(this.foodId, this.food, this.count);
  final String foodId;
  final Food food;
  final int count; // repeats in the plan mean extra servings
}

class MenuSlot {
  const MenuSlot(this.slot, this.time, this.items, {this.swapped = false});
  final String slot;
  final String time;
  final List<MenuItem> items; // empty → show "300 ml water"
  final bool swapped;

  List<String> get foodIds => [
    for (final i in items)
      for (var n = 0; n < i.count; n++) i.foodId,
  ];
  Macros get macros => sumMacros([
    for (final i in items)
      for (var n = 0; n < i.count; n++) foodMacros(i.food),
  ]);
}

const zeroMacros = Macros(kcal: 0, proteinG: 0, carbG: 0, fatG: 0, fibreG: 0);

Macros foodMacros(Food f) => Macros(
  kcal: f.kcal,
  proteinG: f.proteinG,
  carbG: f.carbG,
  fatG: f.fatG,
  fibreG: f.fibreG,
);

Macros sumMacros(Iterable<Macros> parts) => parts.fold(
  zeroMacros,
  (t, x) => Macros(
    kcal: t.kcal + x.kcal,
    proteinG: t.proteinG + x.proteinG,
    carbG: t.carbG + x.carbG,
    fatG: t.fatG + x.fatG,
    fibreG: t.fibreG + x.fibreG,
  ),
);

/// `mealPlan[weekday]` ordered by slot time (SPEC §5.6). A logged swap
/// (slot → food ids) replaces that slot's items; ids no longer in `foods` are skipped.
List<MenuSlot> menuFor(
  Plan plan,
  PlanDay day, {
  Map<String, List<String>> swaps = const {},
}) {
  final slots = plan.mealPlan[day.weekday] ?? const {};
  final menu = <MenuSlot>[];
  for (final MapEntry(key: slot, value: meta) in plan.mealSlots.entries) {
    final ids = swaps[slot] ?? slots[slot] ?? const [];
    menu.add(
      MenuSlot(slot, meta.time, [
        for (final id in {...ids})
          if (plan.foods[id] != null)
            MenuItem(id, plan.foods[id]!, ids.where((x) => x == id).length),
      ], swapped: swaps.containsKey(slot)),
    );
  }
  return menu..sort((a, b) => a.time.compareTo(b.time));
}

/// Day totals over [menu]; with [eaten], only those slots count.
Macros dayTotals(List<MenuSlot> menu, {Set<String>? eaten}) => sumMacros([
  for (final m in menu)
    if (eaten == null || eaten.contains(m.slot)) m.macros,
]);

/// Logged protein ≥ the target's minimum, or ticked by hand (SPEC §5.6).
bool proteinHit(
  double loggedProteinG,
  NutritionTarget target, {
  bool manual = false,
}) => manual || loggedProteinG >= target.proteinG.min;

/// From week 31. These are free-text lines in plan.json, not food ids.
List<String> week31Additions(Plan plan, int week) =>
    week >= 31 ? plan.mealPlanWeek31Add : const [];
