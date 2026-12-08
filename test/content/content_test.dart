import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/content/content_repository.dart';
import 'package:recomp_tracker/plan/plan.dart';
import 'package:recomp_tracker/plan/plan_loader.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Plan plan;
  late Content content;
  setUpAll(() async {
    plan = parsePlan(File(planAsset).readAsStringSync());
    content = await loadContent(rootBundle);
  });

  test(
    'plan exercises, substitutes, foods, recipes and ingredients resolve',
    () {
      expect(validateContent(plan, content), isEmpty);
    },
  );

  test('every library image loads from the bundle', () async {
    expect(await missingImages(content, rootBundle), isEmpty);
    expect(
      content.library.exercises.values.expand((e) => e.images),
      isNotEmpty,
    );
  });

  test(
    'validation reports a missing exercise, food, recipe and ingredient',
    () {
      final r = content.recipes;
      final cases = {
        '"goblet_squat"': Content(
          content.library.copyWith(
            exercises: {...content.library.exercises}..remove('goblet_squat'),
          ),
          r,
        ),
        'Food "roti" (': Content(
          content.library,
          r.copyWith(foods: {...r.foods}..remove('roti')),
        ),
        'ingredient "atta"': Content(
          content.library,
          r.copyWith(ingredients: {...r.ingredients}..remove('atta')),
        ),
        'recipe "phulka"': Content(
          content.library,
          r.copyWith(recipes: {...r.recipes}..remove('phulka')),
        ),
      };
      cases.forEach((expected, broken) {
        expect(validateContent(plan, broken).join(' | '), contains(expected));
      });
    },
  );
}
