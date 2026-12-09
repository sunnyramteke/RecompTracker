import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recomp_tracker/app/db_providers.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/content/content_repository.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/features/food/meal_detail_screen.dart';
import 'package:recomp_tracker/features/today/today_providers.dart';
import 'package:recomp_tracker/plan/plan_loader.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Content content;
  late AppDatabase db;
  setUpAll(() async => content = await loadContent(rootBundle));
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  testWidgets('Monday lunch: macros, recipe chevrons, salad prep inline', (
    tester,
  ) async {
    final plan = parsePlan(File(planAsset).readAsStringSync());
    final router = GoRouter(
      initialLocation: '/food/meal/lunch',
      routes: [
        GoRoute(
          path: '/food/meal/:slot',
          builder: (_, s) => MealDetailScreen(s.pathParameters['slot']!),
        ),
        GoRoute(
          path: '/food/recipe/:id',
          builder: (_, s) => Text('recipe ${s.pathParameters['id']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          planProvider.overrideWith((ref) async => plan),
          contentProvider.overrideWith((ref) async => content),
          databaseProvider.overrideWithValue(db),
          // drift streams keep timers alive in widget tests.
          mealLogsProvider.overrideWith((ref, _) => Stream.value(const [])),
          todaySnapshotProvider.overrideWithValue(const AsyncLoading()),
          todayProvider.overrideWithValue(DateTime(2026, 12, 7)), // Monday
        ],
        child: MaterialApp.router(
          theme: buildTheme(Brightness.light),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lunch'), findsOneWidget);
    expect(find.textContaining('g carbs'), findsOneWidget);
    expect(find.textContaining('2 × Phulka'), findsOneWidget);
    expect(
      find.textContaining(content.recipes.foods['salad']!.prep!),
      findsOneWidget,
    ); // prep note inline
    // roti, chicken, sabzi have recipes; salad does not.
    expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(3));
    expect(find.text('Mark eaten'), findsOneWidget);

    await tester.tap(find.textContaining('Chicken curry'));
    await tester.pumpAndSettle();
    expect(find.text('recipe chicken_curry'), findsOneWidget);
  });
}
