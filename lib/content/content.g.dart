// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExerciseLibrary _$ExerciseLibraryFromJson(Map<String, dynamic> json) =>
    _ExerciseLibrary(
      exercises: (json['exercises'] as Map<String, dynamic>).map(
        (k, e) =>
            MapEntry(k, LibraryExercise.fromJson(e as Map<String, dynamic>)),
      ),
    );

Map<String, dynamic> _$ExerciseLibraryToJson(_ExerciseLibrary instance) =>
    <String, dynamic>{'exercises': instance.exercises};

_LibraryExercise _$LibraryExerciseFromJson(
  Map<String, dynamic> json,
) => _LibraryExercise(
  id: json['id'] as String,
  source: json['source'] == null
      ? null
      : ContentSource.fromJson(json['source'] as Map<String, dynamic>),
  images:
      (json['images'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  primaryMuscles:
      (json['primaryMuscles'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  secondaryMuscles:
      (json['secondaryMuscles'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  level: json['level'] as String?,
  instructions:
      (json['instructions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  cues:
      (json['cues'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  mistakes:
      (json['mistakes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
);

Map<String, dynamic> _$LibraryExerciseToJson(_LibraryExercise instance) =>
    <String, dynamic>{
      'id': instance.id,
      'source': instance.source,
      'images': instance.images,
      'primaryMuscles': instance.primaryMuscles,
      'secondaryMuscles': instance.secondaryMuscles,
      'level': instance.level,
      'instructions': instance.instructions,
      'cues': instance.cues,
      'mistakes': instance.mistakes,
    };

_ContentSource _$ContentSourceFromJson(Map<String, dynamic> json) =>
    _ContentSource(
      dataset: json['dataset'] as String,
      id: json['id'] as String,
      match: json['match'] as String,
      license: json['license'] as String?,
    );

Map<String, dynamic> _$ContentSourceToJson(_ContentSource instance) =>
    <String, dynamic>{
      'dataset': instance.dataset,
      'id': instance.id,
      'match': instance.match,
      'license': instance.license,
    };

_Recipes _$RecipesFromJson(Map<String, dynamic> json) => _Recipes(
  ingredients: (json['ingredients'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(k, Ingredient.fromJson(e as Map<String, dynamic>)),
  ),
  foods: (json['foods'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(k, FoodBreakdown.fromJson(e as Map<String, dynamic>)),
  ),
  recipes: (json['recipes'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(k, Recipe.fromJson(e as Map<String, dynamic>)),
  ),
);

Map<String, dynamic> _$RecipesToJson(_Recipes instance) => <String, dynamic>{
  'ingredients': instance.ingredients,
  'foods': instance.foods,
  'recipes': instance.recipes,
};

_Ingredient _$IngredientFromJson(Map<String, dynamic> json) => _Ingredient(
  id: json['id'] as String,
  name: json['name'] as String,
  localName: json['localName'] as String?,
  category: json['category'] as String,
  unit: json['unit'] as String,
  packSizes: (json['packSizes'] as List<dynamic>?)
      ?.map((e) => (e as num).toInt())
      .toList(),
  looseStep: (json['looseStep'] as num?)?.toInt(),
  shelfLife: json['shelfLife'] as String?,
  minor: json['minor'] as bool? ?? false,
);

Map<String, dynamic> _$IngredientToJson(_Ingredient instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'localName': instance.localName,
      'category': instance.category,
      'unit': instance.unit,
      'packSizes': instance.packSizes,
      'looseStep': instance.looseStep,
      'shelfLife': instance.shelfLife,
      'minor': instance.minor,
    };

_FoodBreakdown _$FoodBreakdownFromJson(Map<String, dynamic> json) =>
    _FoodBreakdown(
      foodId: json['foodId'] as String,
      ingredients: (json['ingredients'] as List<dynamic>)
          .map((e) => FoodIngredient.fromJson(e as Map<String, dynamic>))
          .toList(),
      recipeId: json['recipeId'] as String?,
      prep: json['prep'] as String?,
    );

Map<String, dynamic> _$FoodBreakdownToJson(_FoodBreakdown instance) =>
    <String, dynamic>{
      'foodId': instance.foodId,
      'ingredients': instance.ingredients,
      'recipeId': instance.recipeId,
      'prep': instance.prep,
    };

_FoodIngredient _$FoodIngredientFromJson(Map<String, dynamic> json) =>
    _FoodIngredient(id: json['id'] as String, qty: json['qty'] as num);

Map<String, dynamic> _$FoodIngredientToJson(_FoodIngredient instance) =>
    <String, dynamic>{'id': instance.id, 'qty': instance.qty};

_Recipe _$RecipeFromJson(Map<String, dynamic> json) => _Recipe(
  id: json['id'] as String,
  name: json['name'] as String,
  foodId: json['foodId'] as String,
  timeMin: (json['timeMin'] as num?)?.toInt(),
  steps: (json['steps'] as List<dynamic>).map((e) => e as String).toList(),
  batchCook: json['batchCook'] as String?,
  quickVersion: json['quickVersion'] as String?,
  youtubeSearch: json['youtubeSearch'] as String?,
  note: json['note'] as String?,
);

Map<String, dynamic> _$RecipeToJson(_Recipe instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'foodId': instance.foodId,
  'timeMin': instance.timeMin,
  'steps': instance.steps,
  'batchCook': instance.batchCook,
  'quickVersion': instance.quickVersion,
  'youtubeSearch': instance.youtubeSearch,
  'note': instance.note,
};
