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
import 'package:recomp_tracker/features/food/recipe_list_screen.dart';
import 'package:recomp_tracker/features/meals/meals_screen.dart';
import 'package:recomp_tracker/plan/plan.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Plan plan;
  late Content content;
  setUpAll(() async {
    plan = parsePlan(File('assets/plan/plan.json').readAsStringSync());
    content = await loadContent(rootBundle);
  });

  Future<void> pump(WidgetTester tester, Widget screen, String iso) async {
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
          theme: ThemeData(extensions: const [AppAccents.light]),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('recipe list: This week first, filters, tap opens recipe', (
    tester,
  ) async {
    await pump(tester, const RecipeListScreen(), '2026-12-09');
    final thisWeek = tester.getTopLeft(find.text('This week')).dy;
    final other = tester.getTopLeft(find.text('Other recipes')).dy;
    expect(
      tester.getTopLeft(find.text('Dal tadka')).dy,
      inInclusiveRange(thisWeek, other),
    );
    expect(
      tester.getTopLeft(find.text('Vegetable upma')).dy,
      greaterThan(other),
    );

    await tester.tap(find.widgetWithText(FilterChip, 'Breakfast'));
    await tester.pumpAndSettle();
    expect(find.text('Dal tadka'), findsNothing);
    await tester.tap(find.widgetWithText(FilterChip, 'Lunch'));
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
}
