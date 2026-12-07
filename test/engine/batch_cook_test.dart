import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/engine/batch_cook.dart';
import 'package:recomp_tracker/engine/plan_clock.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

void main() {
  final plan = parsePlan(File('assets/plan/plan.json').readAsStringSync());
  final recipes = Recipes.fromJson(
    jsonDecode(File('assets/content/recipes.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  Map<String, int> counts(int week) => {
    for (final b in batchCook(plan, recipes, week)) b.recipe.id: b.servings,
  };

  test('weeks 1-30: chicken curry x4, dal tadka x5, hung curd x5 (02 D)', () {
    for (final week in [1, 15, 30]) {
      final c = counts(week);
      expect(c['chicken_curry'], 4);
      expect(c['dal_tadka'], 5);
      expect(c['hung_curd'], 5);
    }
  });

  test('main ingredient totals, as in the spec sample', () {
    final byId = {for (final b in batchCook(plan, recipes, 1)) b.recipe.id: b};
    expect(byId['chicken_curry']!.main, {'chicken_breast': 600});
    expect(byId['dal_tadka']!.main, {'toor_dal': 150});
    expect(byId['hung_curd']!.main, {'hung_curd': 500});
    expect(byId['sprouts_chaat']!.servings, 1);
    expect(byId['sprouts_chaat']!.main, {'whole_moong': 40});
  });

  test('only recipes with a batchCook note, and only ones the week uses', () {
    final items = batchCook(plan, recipes, 1);
    expect(items.every((b) => b.recipe.batchCook != null), isTrue);
    expect(items.every((b) => b.servings > 0), isTrue);
    expect(counts(1).containsKey('idli'), isFalse); // no batchCook note
  });

  test('week 31 adds a roti at lunch and dinner each day', () {
    expect(counts(31)['phulka']! - counts(30)['phulka']!, 14);
    expect(counts(31)['chicken_curry'], 4);
  });

  test('batch week: Sunday plans the next week, other days the current', () {
    PlanDay on(String d) => planDay(plan, DateTime.parse(d));
    expect(batchWeek(on('2026-12-07')), 1); // Monday, week 1
    expect(batchWeek(on('2026-12-12')), 1); // Saturday
    expect(batchWeek(on('2026-12-13')), 2); // Sunday → 14-20 Dec
    expect(batchWeek(on('2026-12-06')), 1); // Sunday before the start
    expect(batchWeek(on('2026-11-20')), 1);
  });
}
