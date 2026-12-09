import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/content/content_repository.dart';
import 'package:recomp_tracker/engine/kitchen_units.dart';
import 'package:recomp_tracker/features/food/recipe_screen.dart';
import 'package:recomp_tracker/plan/plan_loader.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Content content;
  setUpAll(() async => content = await loadContent(rootBundle));

  Future<void> pump(
    WidgetTester tester,
    String id, {
    bool online = true,
    double scale = 1,
    Brightness b = Brightness.light,
  }) async {
    tester.view.devicePixelRatio = 1; // tall, phone-wide view: every row builds
    tester.view.physicalSize = const Size(360, 5000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          planProvider.overrideWith(
            (ref) async => parsePlan(File(planAsset).readAsStringSync()),
          ),
          contentProvider.overrideWith((ref) async => content),
          onlineProvider.overrideWith((ref) => Stream.value(online)),
        ],
        child: MaterialApp(
          theme: buildTheme(b),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: RecipeScreen(id),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('every recipe fits at 130% text without overflow', (
    tester,
  ) async {
    for (final id in content.recipes.recipes.keys) {
      await pump(tester, id, scale: 1.3);
      expect(tester.takeException(), isNull, reason: id);
      expect(find.text(content.recipes.recipes[id]!.name), findsOneWidget);
    }
  });

  testWidgets('scaling to 3 servings triples quantities', (tester) async {
    await pump(tester, 'chicken_curry');
    expect(find.text('150 g'), findsOneWidget); // chicken breast
    expect(find.text('1 tsp'), findsOneWidget); // oil
    await tester.tap(find.bySemanticsLabel('Increase servings'));
    await tester.tap(find.bySemanticsLabel('Increase servings'));
    await tester.pump();
    expect(find.text('3 servings'), findsOneWidget);
    expect(find.text('450 g'), findsOneWidget);
    expect(find.text('3 tsp'), findsOneWidget);
    expect(find.text('150 g'), findsOneWidget); // onion 50 g × 3
  });

  testWidgets('ingredients tick off', (tester) async {
    await pump(tester, 'chicken_curry');
    final box = find.byType(CheckRow).first;
    expect(tester.widget<CheckRow>(box).checked, isFalse);
    await tester.tap(box);
    await tester.pump();
    expect(tester.widget<CheckRow>(box).checked, isTrue);
  });

  testWidgets('ticks reset when the recipe is reopened', (tester) async {
    await pump(tester, 'chicken_curry');
    await tester.tap(find.byType(CheckRow).first);
    await tester.pump();
    await tester.pumpWidget(const SizedBox()); // close
    await pump(tester, 'chicken_curry');
    expect(
      tester.widget<CheckRow>(find.byType(CheckRow).first).checked,
      isFalse,
    );
  });

  testWidgets('1 to 2 servings doubles quantities and re-applies units', (
    tester,
  ) async {
    await pump(tester, 'tandoori_chicken');
    final r = content.recipes;
    final base = r.foods[r.recipes['tandoori_chicken']!.foodId]!.ingredients;
    await tester.tap(find.bySemanticsLabel('Increase servings'));
    await tester.pump();
    expect(find.text('2 servings'), findsOneWidget);
    final rows = tester.widgetList<CheckRow>(find.byType(CheckRow)).toList();
    expect(rows, hasLength(base.length));
    for (final (n, i) in base.indexed) {
      // Every quantity doubles, then goes back through kitchen units.
      final q = kitchenQty(i.id, r.ingredients[i.id]?.unit ?? 'g', i.qty * 2);
      final row = rows[n];
      expect(row.quantity ?? row.label, contains(q), reason: i.id);
    }
  });

  testWidgets('step ticks reset when the recipe is reopened', (tester) async {
    await pump(tester, 'chicken_curry');
    final step = content.recipes.recipes['chicken_curry']!.steps.first;
    TextDecoration? deco() =>
        tester.widget<Text>(find.text(step)).style?.decoration;
    await tester.tap(find.text(step));
    await tester.pump();
    expect(deco(), TextDecoration.lineThrough);
    await tester.pumpWidget(const SizedBox()); // close
    await pump(tester, 'chicken_curry');
    expect(deco(), isNot(TextDecoration.lineThrough));
  });

  testWidgets('video button is disabled offline', (tester) async {
    await pump(tester, 'chicken_curry', online: false);
    expect(find.text('Needs internet'), findsOneWidget);
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Find a video'),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('video button is enabled online', (tester) async {
    await pump(tester, 'chicken_curry');
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Find a video'),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(button.onPressed, isNotNull);
  });

  test('video search URL encodes the phrase', () {
    expect(
      videoSearchUri('Light chicken curry recipe').toString(),
      'https://www.youtube.com/results?search_query=Light+chicken+curry+recipe',
    );
  });

  for (final b in Brightness.values) {
    testWidgets('golden recipe ${b.name}', (tester) async {
      await pump(tester, 'chicken_curry', b: b, scale: 1.3);
      tester.view.physicalSize = const Size(360, 780);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/recipe_${b.name}.png'),
      );
    });
  }
}
