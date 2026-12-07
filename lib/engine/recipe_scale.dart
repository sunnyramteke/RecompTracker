import '../content/content.dart';

const minServings = 1, maxServings = 6;

/// One serving's [ingredients] scaled linearly to [servings] (1–6), spec 02 B.
List<FoodIngredient> scaleIngredients(
  List<FoodIngredient> ingredients,
  int servings,
) {
  RangeError.checkValueInInterval(
    servings,
    minServings,
    maxServings,
    'servings',
  );
  return [for (final i in ingredients) i.copyWith(qty: i.qty * servings)];
}
