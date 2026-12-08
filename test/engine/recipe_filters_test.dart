import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/engine/recipe_filters.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

void main() {
  final plan = parsePlan(File('assets/plan/plan.json').readAsStringSync());
  final recipes = Recipes.fromJson(
    jsonDecode(File('assets/content/recipes.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  Set<RecipeFilter> times(String id) =>
      recipeMealTimes(plan, recipes, recipes.recipes[id]!);
  List<String> ids({String query = '', Set<RecipeFilter> filters = const {}}) =>
      filterRecipes(
        plan,
        recipes,
        query: query,
        filters: filters,
      ).map((r) => r.id).toList();

  test('meal times come from the mealPlan slots using the food id', () {
    expect(times('dal_tadka'), {RecipeFilter.lunch, RecipeFilter.dinner});
    expect(times('oats_bowl'), {RecipeFilter.breakfast});
    expect(times('hung_curd'), {RecipeFilter.snack}); // late + eve
    expect(times('masala_tea'), {RecipeFilter.snack});
    expect(times('veg_upma'), isEmpty); // not in mealPlan, swaps only
    // plain_rice also cooks brownrice150; rice150 is in lunch and dinner
    expect(times('plain_rice'), {RecipeFilter.lunch, RecipeFilter.dinner});
  });

  test('filters combine, search is case-insensitive', () {
    expect(ids(filters: {RecipeFilter.breakfast}), contains('kanda_poha'));
    expect(
      ids(filters: {RecipeFilter.breakfast}),
      isNot(contains('dal_tadka')),
    );
    expect(
      ids(filters: {RecipeFilter.batch, RecipeFilter.snack}),
      containsAll(['hung_curd', 'sprouts_chaat', 'roasted_makhana']),
    );
    final quick = ids(filters: {RecipeFilter.quick});
    expect(quick, containsAll(['kanda_poha', 'masala_tea', 'plain_dosa']));
    expect(quick, isNot(contains('chicken_curry')));
    expect(ids(query: 'CHICKEN'), ['chicken_curry', 'tandoori_chicken']);
    expect(ids(query: 'zzz'), isEmpty);
  });

  test('this week = recipes the week menu uses', () {
    final week = recipesThisWeek(plan, recipes, 1);
    expect(week, containsAll(['chicken_curry', 'dal_tadka', 'hung_curd']));
    expect(week, isNot(contains('veg_upma')));
  });
}
