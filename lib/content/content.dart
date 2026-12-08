import 'package:freezed_annotation/freezed_annotation.dart';

part 'content.freezed.dart';
part 'content.g.dart';

// Models for assets/content/exercise_library.json and recipes.json (Phase 2 spec 09).

@freezed
abstract class ExerciseLibrary with _$ExerciseLibrary {
  const factory ExerciseLibrary({
    required Map<String, LibraryExercise> exercises,
  }) = _ExerciseLibrary;
  factory ExerciseLibrary.fromJson(Map<String, dynamic> json) =>
      _$ExerciseLibraryFromJson(json);
}

@freezed
abstract class LibraryExercise with _$LibraryExercise {
  const LibraryExercise._();
  const factory LibraryExercise({
    required String id,
    ContentSource? source,
    @Default([]) List<String> images,
    @Default([]) List<String> primaryMuscles,
    @Default([]) List<String> secondaryMuscles,
    String? level,
    @Default([]) List<String> instructions,
    @Default([]) List<String> cues,
    @Default([]) List<String> mistakes,
  }) = _LibraryExercise;
  factory LibraryExercise.fromJson(Map<String, dynamic> json) =>
      _$LibraryExerciseFromJson(json);

  /// exact | close | none. The data uses a null `source` where the spec says `none`.
  String get match => source?.match ?? 'none';
}

@freezed
abstract class ContentSource with _$ContentSource {
  const factory ContentSource({
    required String dataset,
    required String id,
    required String match,
    String? license,
  }) = _ContentSource;
  factory ContentSource.fromJson(Map<String, dynamic> json) =>
      _$ContentSourceFromJson(json);
}

@freezed
abstract class Recipes with _$Recipes {
  const factory Recipes({
    required Map<String, Ingredient> ingredients,
    required Map<String, FoodBreakdown> foods,
    required Map<String, Recipe> recipes,
  }) = _Recipes;
  factory Recipes.fromJson(Map<String, dynamic> json) =>
      _$RecipesFromJson(json);
}

@freezed
abstract class Ingredient with _$Ingredient {
  const factory Ingredient({
    required String id,
    required String name,
    String? localName,
    required String category,
    required String unit,
    List<int>? packSizes,
    int? looseStep,
    String? shelfLife,
    @Default(false) bool minor,
  }) = _Ingredient;
  factory Ingredient.fromJson(Map<String, dynamic> json) =>
      _$IngredientFromJson(json);
}

@freezed
abstract class FoodBreakdown with _$FoodBreakdown {
  const factory FoodBreakdown({
    required String foodId,
    required List<FoodIngredient> ingredients,
    String? recipeId,
    String? prep,
  }) = _FoodBreakdown;
  factory FoodBreakdown.fromJson(Map<String, dynamic> json) =>
      _$FoodBreakdownFromJson(json);
}

@freezed
abstract class FoodIngredient with _$FoodIngredient {
  const factory FoodIngredient({required String id, required num qty}) =
      _FoodIngredient;
  factory FoodIngredient.fromJson(Map<String, dynamic> json) =>
      _$FoodIngredientFromJson(json);
}

@freezed
abstract class Recipe with _$Recipe {
  const factory Recipe({
    required String id,
    required String name,
    required String foodId,
    int? timeMin,
    required List<String> steps,
    String? batchCook,
    String? quickVersion,
    String? youtubeSearch,
    String? note,
  }) = _Recipe;
  factory Recipe.fromJson(Map<String, dynamic> json) => _$RecipeFromJson(json);
}

class Content {
  const Content(this.library, this.recipes);
  final ExerciseLibrary library;
  final Recipes recipes;
}
