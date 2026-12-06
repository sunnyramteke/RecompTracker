import '../core/range.dart';
import '../plan/plan.dart';
import 'plan_clock.dart';

const kcalFloor = 1700;

class KcalTarget {
  const KcalTarget(this.kcal, {this.maintenance = false});
  final Range? kcal; // null: a rule would go below the floor → "talk to your doctor"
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
  return KcalTarget(kcal.min < kcalFloor ? null : kcal, maintenance: maintenance);
}

int stepsTarget(Plan plan, int week, {int stepOffset = 0}) =>
    plan.dailyTargets.steps.firstWhere((s) => s.weeks.contains(week)).steps + stepOffset;

class MenuItem {
  const MenuItem(this.foodId, this.food, this.count);
  final String foodId;
  final Food food;
  final int count; // repeats in the plan mean extra servings
}

class MenuSlot {
  const MenuSlot(this.slot, this.time, this.items);
  final String slot;
  final String time;
  final List<MenuItem> items; // empty → show "300 ml water"
}

/// `mealPlan[weekday]` ordered by slot time (SPEC §5.6).
List<MenuSlot> menuFor(Plan plan, PlanDay day) {
  final slots = plan.mealPlan[day.weekday] ?? const {};
  final menu = [
    for (final MapEntry(key: slot, value: meta) in plan.mealSlots.entries)
      MenuSlot(slot, meta.time, [
        for (final id in {...?slots[slot]})
          MenuItem(id, plan.foods[id]!, slots[slot]!.where((x) => x == id).length),
      ]),
  ];
  return menu..sort((a, b) => a.time.compareTo(b.time));
}

/// From week 31. These are free-text lines in plan.json, not food ids.
List<String> week31Additions(Plan plan, int week) =>
    week >= 31 ? plan.mealPlanWeek31Add : const [];
