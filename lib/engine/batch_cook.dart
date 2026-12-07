import '../content/content.dart';
import '../plan/plan.dart';
import 'plan_clock.dart';

/// Every food id eaten in plan [week] (7 days of `mealPlan`, repeats kept),
/// plus one serving per day of each week-31 addition from week 31.
List<String> weekFoodIds(Plan plan, int week) => [
  for (final day in plan.mealPlan.values) ...[
    for (final ids in day.values) ...ids,
    // shortcut: week-31 lines are free text ("roti or bhakri (dinner)"); the first word
    // is the food id, as in shopping_reference.py. Upgrade if plan.json gets ids there.
    if (week >= 31)
      for (final line in plan.mealPlanWeek31Add)
        if (plan.foods.containsKey(line.split(' ').first))
          line.split(' ').first,
  ],
];

/// Food ids cooked by [recipe]: its own `foodId` and any food whose breakdown points at it.
Set<String> recipeFoodIds(Recipes r, Recipe recipe) => {
  recipe.foodId,
  for (final f in r.foods.values)
    if (f.recipeId == recipe.id) f.foodId,
};

class BatchItem {
  const BatchItem(this.recipe, this.servings, this.main);
  final Recipe recipe;
  final int servings;

  /// Main (first) ingredient id → total raw quantity for the week.
  final Map<String, num> main;
}

/// Sunday batch-cook plan for [week] (02 D): recipes with a `batchCook` note that the
/// week's menu uses, in recipes.json order.
List<BatchItem> batchCook(Plan plan, Recipes r, int week) {
  final eaten = weekFoodIds(plan, week);
  return [
    for (final recipe in r.recipes.values)
      if (recipe.batchCook != null) _item(r, recipe, eaten),
  ].where((b) => b.servings > 0).toList();
}

BatchItem _item(Recipes r, Recipe recipe, List<String> eaten) {
  var servings = 0;
  final main = <String, num>{};
  for (final id in recipeFoodIds(r, recipe)) {
    final n = eaten.where((x) => x == id).length;
    final first = r.foods[id]?.ingredients.firstOrNull;
    servings += n;
    if (n > 0 && first != null) {
      main.update(
        first.id,
        (q) => q + first.qty * n,
        ifAbsent: () => first.qty * n,
      );
    }
  }
  return BatchItem(recipe, servings, main);
}

/// The week to batch-cook for on [day]: on Sunday the next plan week, else the current
/// one (before the start: week 1).
int batchWeek(PlanDay day) =>
    day.week < 1 ? 1 : day.week + (day.weekday == 'Sun' ? 1 : 0);
