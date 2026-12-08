import '../content/content.dart';
import '../plan/plan.dart';
import 'batch_cook.dart';

enum RecipeFilter { breakfast, lunch, dinner, snack, batch, quick }

const recipeFilterLabels = {
  RecipeFilter.breakfast: 'Breakfast',
  RecipeFilter.lunch: 'Lunch',
  RecipeFilter.dinner: 'Dinner',
  RecipeFilter.snack: 'Snack',
  RecipeFilter.batch: 'Batch-cookable',
  RecipeFilter.quick: 'Under 15 min',
};

/// `mealPlan` slot → meal time; every other slot (pre, mm, eve, late) is a snack.
RecipeFilter slotMealTime(String slot) => switch (slot) {
  'bf' => RecipeFilter.breakfast,
  'lunch' => RecipeFilter.lunch,
  'dinner' => RecipeFilter.dinner,
  _ => RecipeFilter.snack,
};

/// Meal times of [recipe]: the `mealPlan` slots that use any of its food ids (02 C).
Set<RecipeFilter> recipeMealTimes(Plan plan, Recipes r, Recipe recipe) {
  final ids = recipeFoodIds(r, recipe);
  return {
    for (final day in plan.mealPlan.values)
      for (final MapEntry(key: slot, value: foods) in day.entries)
        if (foods.any(ids.contains)) slotMealTime(slot),
  };
}

/// Recipes matching [query] (name, case-insensitive) and every filter in [filters].
List<Recipe> filterRecipes(
  Plan plan,
  Recipes r, {
  String query = '',
  Set<RecipeFilter> filters = const {},
}) => [
  for (final recipe in r.recipes.values)
    if (recipe.name.toLowerCase().contains(query.trim().toLowerCase()) &&
        filters.every(
          (f) => switch (f) {
            RecipeFilter.batch => recipe.batchCook != null,
            // Inclusive: the many 15-min dishes (poha, upma, bhurji) count as quick.
            RecipeFilter.quick => (recipe.timeMin ?? 999) <= 15,
            _ => recipeMealTimes(plan, r, recipe).contains(f),
          },
        ))
      recipe,
];

/// Ids of recipes used in plan [week]'s menu, for the "This week" section.
Set<String> recipesThisWeek(Plan plan, Recipes r, int week) {
  final eaten = weekFoodIds(plan, week).toSet();
  return {
    for (final recipe in r.recipes.values)
      if (recipeFoodIds(r, recipe).any(eaten.contains)) recipe.id,
  };
}
