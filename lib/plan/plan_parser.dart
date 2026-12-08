import 'dart:convert';

import '../core/clock.dart';
import 'plan.dart';

class PlanException implements Exception {
  PlanException(this.errors);
  final List<String> errors;
  @override
  String toString() => 'Invalid plan:\n${errors.join('\n')}';
}

/// Schedule tokens that are not workout ids (SPEC §4.3).
const scheduleKeywords = {
  'P3',
  'WALK30',
  'MOBILITY',
  'RUNWALK',
  'CORE',
  'INTERVALS',
  'TEMPO_OR_INTERVALS',
  'LONG_RUN_OR_SPORT',
  'SPORT_EASY',
  'SPORT_OR_SWIM',
  'REST',
  'YOGA',
};

/// Parses and validates plan JSON text. Throws [PlanException] on any problem.
Plan parsePlan(String text) {
  final Plan plan;
  try {
    plan = Plan.fromJson(jsonDecode(text) as Map<String, dynamic>);
  } catch (e) {
    throw PlanException(['Does not parse: $e']);
  }
  final errors = validatePlan(plan);
  if (errors.isNotEmpty) throw PlanException(errors);
  return plan;
}

/// SPEC §10 step 2 and §13: schedule tokens resolve, food ids exist,
/// `mealPlanTotals` match the recomputed sums within ±1.
List<String> validatePlan(Plan plan) {
  final errors = <String>[];

  for (final phase in plan.phases) {
    final days = plan.schedule['${phase.id}'];
    if (days == null) {
      errors.add('schedule: no entry for phase ${phase.id}');
      continue;
    }
    for (final day in weekdayShort) {
      final value = days[day];
      if (value == null) {
        errors.add('schedule[${phase.id}][$day]: missing');
        continue;
      }
      for (final token in value.split(RegExp(r'[+|]'))) {
        if (!scheduleKeywords.contains(token) &&
            !plan.workouts.containsKey(token)) {
          errors.add('schedule[${phase.id}][$day]: unknown token "$token"');
        }
      }
    }
  }

  for (final day in weekdayShort) {
    final slots = plan.mealPlan[day];
    if (slots == null) {
      errors.add('mealPlan[$day]: missing');
      continue;
    }
    for (final MapEntry(key: slot, value: ids) in slots.entries) {
      if (!plan.mealSlots.containsKey(slot)) {
        errors.add('mealPlan[$day]: unknown slot "$slot"');
      }
      for (final id in ids.where((id) => !plan.foods.containsKey(id))) {
        errors.add('mealPlan[$day][$slot]: unknown food "$id"');
      }
    }
    final expected = plan.mealPlanTotals[day];
    if (expected == null) continue;
    final foods = slots.values
        .expand((ids) => ids)
        .map((id) => plan.foods[id])
        .nonNulls;
    void check(String name, double exp, double Function(Food) f) {
      final got = foods.fold(0.0, (s, food) => s + f(food));
      if ((got - exp).abs() > 1) {
        errors.add(
          'mealPlanTotals[$day].$name: JSON $exp, recomputed ${got.toStringAsFixed(1)}',
        );
      }
    }

    check('kcal', expected.kcal, (f) => f.kcal);
    check('proteinG', expected.proteinG, (f) => f.proteinG);
    check('carbG', expected.carbG, (f) => f.carbG);
    check('fatG', expected.fatG, (f) => f.fatG);
    check('fibreG', expected.fibreG, (f) => f.fibreG);
  }

  final lastWeek = plan.phases.fold(
    0,
    (m, p) => p.weeks.max > m ? p.weeks.max.toInt() : m,
  );
  for (var week = 1; week <= lastWeek; week++) {
    if (!plan.nutritionTargets.any((t) => t.weeks.contains(week))) {
      errors.add('nutritionTargets: no entry for week $week');
    }
    if (!plan.dailyTargets.steps.any((t) => t.weeks.contains(week))) {
      errors.add('dailyTargets.steps: no entry for week $week');
    }
  }

  return errors;
}

/// SPEC §10 step 2: a valid plan whose `meta.version` is newer than [currentVersion].
Plan parseImport(String text, int currentVersion) {
  final plan = parsePlan(text);
  if (plan.meta.version <= currentVersion) {
    throw PlanException([
      'meta.version ${plan.meta.version} is not newer than the current $currentVersion',
    ]);
  }
  return plan;
}
