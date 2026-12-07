import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/engine/recipe_scale.dart';

void main() {
  final recipes = Recipes.fromJson(
    jsonDecode(File('assets/content/recipes.json').readAsStringSync())
        as Map<String, dynamic>,
  );

  test('chicken curry × 3 triples every quantity', () {
    final food = recipes.foods[recipes.recipes['chicken_curry']!.foodId]!;
    final scaled = scaleIngredients(food.ingredients, 3);
    expect(scaled.map((i) => i.id), food.ingredients.map((i) => i.id));
    for (final (n, i) in scaled.indexed) {
      expect(i.qty, food.ingredients[n].qty * 3, reason: i.id);
    }
    expect(scaled.firstWhere((i) => i.id == 'chicken_breast').qty, 450);
  });

  test('servings outside 1–6 are rejected', () {
    expect(() => scaleIngredients(const [], 0), throwsRangeError);
    expect(() => scaleIngredients(const [], 7), throwsRangeError);
  });
}
