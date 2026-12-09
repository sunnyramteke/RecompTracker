import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/engine/day_nutrition.dart';
import 'package:recomp_tracker/engine/nutrition.dart';
import 'package:recomp_tracker/engine/plan_clock.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

final plan = parsePlan(File('assets/plan/plan.json').readAsStringSync());
PlanDay day(String iso) => planDay(plan, parseDate(iso));

void main() {
  final wed = day('2026-12-09');

  test('Wednesday totals and slot kcal', () {
    final d = dayNutrition(plan, wed);
    expect(d.plannedKcal.round(), 1919);
    expect(dayTotals(menuFor(plan, wed)).proteinG.round(), 127);
    expect(d.proteinEatenG, 0);
    expect(d.carbsPlannedG.round(), 210);
    expect(d.fatPlannedG.round(), 64);
    expect(
      [for (final s in d.slots) s.kcal.round()],
      [374, 107, 633, 160, 529, 116],
    );
    expect(d.slots.map((s) => s.slot), [
      'bf',
      'mm',
      'lunch',
      'eve',
      'dinner',
      'late',
    ]);
    expect(d.currentSlot, 'bf');
  });

  test('week 30 Wednesday has the same totals', () {
    final d = dayNutrition(plan, day('2027-07-07'));
    expect(d.plannedKcal.round(), 1919);
  });

  test(
    'breakfast + mid-morning eaten: 1,438 left, protein 28/125, lunch current',
    () {
      final d = dayNutrition(plan, wed, eaten: {'bf', 'mm'});
      expect(d.leftKcal.round(), 1438);
      expect(d.proteinEatenG.round(), 28);
      expect(d.proteinTargetG, 125);
      expect(d.proteinHit, isFalse);
      expect(d.currentSlot, 'lunch');
      expect(d.slots.map((s) => s.state), [
        SlotState.eaten,
        SlotState.eaten,
        SlotState.current,
        SlotState.upcoming,
        SlotState.upcoming,
        SlotState.upcoming,
      ]);
    },
  );

  test('skipped slot is passed over; all done → no current', () {
    expect(
      dayNutrition(plan, wed, eaten: {'bf'}, skipped: {'mm'}).currentSlot,
      'lunch',
    );
    final all = {'bf', 'mm', 'lunch', 'eve', 'dinner', 'late'};
    final d = dayNutrition(plan, wed, eaten: all);
    expect(d.currentSlot, isNull);
    expect(d.leftKcal.round(), 0);
  });

  test('dish short names: before comma, no parentheses, duplicates once', () {
    final d = dayNutrition(plan, wed);
    expect(d.slots[0].dishes.toSet().length, d.slots[0].dishes.length);
    expect(d.slots[2].dishes.first, 'Cooked rice');
    expect(dishShortName('Dal, 1 katori (30 g)'), 'Dal');
    expect(dishShortName('Egg white (boiled)'), 'Egg white');
  });

  test('swap changes planned totals', () {
    final base = dayNutrition(plan, wed);
    final swapped = dayNutrition(
      plan,
      wed,
      swaps: {
        'late': ['whey'],
      },
    );
    expect(swapped.plannedKcal, isNot(base.plannedKcal));
  });

  test('over plan: left 0, overBy positive', () {
    // Eating a swapped-in slot cannot exceed planned (eaten ⊆ menu), so check the model directly.
    const d = DayNutrition(
      plannedKcal: 1900,
      eatenKcal: 2000,
      proteinEatenG: 0,
      proteinTargetG: 125,
      carbsEatenG: 0,
      carbsPlannedG: 0,
      fatEatenG: 0,
      fatPlannedG: 0,
      currentSlot: null,
      slots: [],
    );
    expect(d.leftKcal, 0);
    expect(d.overBy, 100);
  });
}
