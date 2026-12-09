import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/content/content_repository.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/features/food/recipes_view.dart';
import 'package:recomp_tracker/features/meals/meals_screen.dart';
import 'package:recomp_tracker/plan/plan.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Plan plan;
  late Content content;
  setUpAll(() async {
    plan = parsePlan(File('assets/plan/plan.json').readAsStringSync());
    content = await loadContent(rootBundle);
  });

  Future<void> pump(
    WidgetTester tester,
    Widget screen,
    String iso, {
    Brightness b = Brightness.light,
    double scale = 1,
  }) async {
    tester.view.devicePixelRatio = 1; // tall view: ListView builds every row
    tester.view.physicalSize = const Size(800, 4000);
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => screen),
        GoRoute(
          path: '/food/recipe/:id',
          builder: (_, s) => Text('recipe ${s.pathParameters['id']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(
            FixedClock(DateTime.parse('${iso}T07:00:00+05:30')),
          ),
          planProvider.overrideWith((ref) async => plan),
          contentProvider.overrideWith((ref) async => content),
        ],
        child: MaterialApp.router(
          theme: buildTheme(b),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  const view = Scaffold(body: RecipesView());

  testWidgets('recipes: This week default, chips, search, empty, tap opens', (
    tester,
  ) async {
    await pump(tester, view, '2026-12-09');
    expect(find.text('Dal tadka'), findsOneWidget);
    expect(
      find.text('Vegetable upma'),
      findsNothing,
    ); // not on this week's menu
    expect(find.text('Sunday batch cook'), findsOneWidget);

    await tester.tap(find.text('✓ This week')); // all recipes
    await tester.pumpAndSettle();
    expect(find.text('Vegetable upma'), findsOneWidget);

    await tester.tap(find.widgetWithText(SelectChip, 'Breakfast'));
    await tester.pumpAndSettle();
    expect(find.text('Dal tadka'), findsNothing);
    await tester.tap(find.widgetWithText(SelectChip, 'Lunch'));
    await tester.pumpAndSettle();
    expect(find.text('Dal tadka'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No recipes match'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'dal');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dal tadka'));
    await tester.pumpAndSettle();
    expect(find.text('recipe dal_tadka'), findsOneWidget);
  });

  testWidgets('swap dialog shows recipe time next to options', (tester) async {
    await pump(
      tester,
      Scaffold(body: SwapDialog(plan, const ['dal'])),
      '2026-12-09',
    );
    final dal = content.recipes.recipes['dal_tadka']!.timeMin;
    expect(find.textContaining('⏱ $dal min'), findsWidgets);
  });

  for (final b in Brightness.values) {
    testWidgets('golden food ${b.name} at 130% text', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      await pump(tester, view, '2026-12-09', b: b, scale: 1.3);
      tester.view.physicalSize = const Size(360, 780);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/food_${b.name}.png'),
      );
    });
  }
}
