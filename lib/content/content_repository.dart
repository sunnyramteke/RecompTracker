import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../plan/plan.dart';
import 'content.dart';

const libraryAsset = 'assets/content/exercise_library.json';
const recipesAsset = 'assets/content/recipes.json';

/// Loads and parses both content files once; parsing runs in an isolate.
Future<Content> loadContent(AssetBundle bundle) async {
  final texts = [
    await bundle.loadString(libraryAsset),
    await bundle.loadString(recipesAsset),
  ];
  return compute(_parse, texts);
}

Content _parse(List<String> texts) => Content(
  ExerciseLibrary.fromJson(jsonDecode(texts[0]) as Map<String, dynamic>),
  Recipes.fromJson(jsonDecode(texts[1]) as Map<String, dynamic>),
);

/// Cross-reference problems between plan and content (empty = healthy).
List<String> validateContent(Plan plan, Content c) {
  final lib = c.library.exercises;
  final r = c.recipes;
  final out = <String>[];
  for (final w in plan.workouts.entries) {
    for (final e in w.value.exercises) {
      for (final id in [e.id, ...e.substitutes]) {
        if (!lib.containsKey(id)) {
          out.add('Exercise "$id" (${w.key}) is not in the library');
        }
      }
    }
  }
  for (final day in plan.mealPlan.entries) {
    for (final slot in day.value.entries) {
      for (final id in slot.value) {
        if (!r.foods.containsKey(id)) {
          out.add(
            'Food "$id" (${day.key}/${slot.key}) is not in recipes.foods',
          );
        }
      }
    }
  }
  for (final f in r.foods.values) {
    if (f.recipeId != null && !r.recipes.containsKey(f.recipeId)) {
      out.add('Food "${f.foodId}": recipe "${f.recipeId}" not found');
    }
    for (final i in f.ingredients) {
      if (!r.ingredients.containsKey(i.id)) {
        out.add('Food "${f.foodId}": ingredient "${i.id}" not found');
      }
    }
  }
  for (final rec in r.recipes.values) {
    if (!r.foods.containsKey(rec.foodId)) {
      out.add('Recipe "${rec.id}": food "${rec.foodId}" not found');
    }
  }
  return out;
}

/// Image paths that fail to load from [bundle].
Future<List<String>> missingImages(Content c, AssetBundle bundle) async {
  final out = <String>[];
  for (final e in c.library.exercises.values) {
    for (final path in e.images) {
      try {
        await bundle.load(path);
      } catch (_) {
        out.add('Image "$path" (${e.id}) is not bundled');
      }
    }
  }
  return out;
}

/// Debug builds assert, release builds log (spec 09 Loading).
void reportProblems(List<String> problems) {
  if (problems.isEmpty) return;
  final text = 'Content problems:\n${problems.join('\n')}';
  assert(false, text);
  debugPrint(text);
}
