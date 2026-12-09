import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recomp_tracker/app/nav_state.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/content/content_repository.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/features/food/meal_detail_screen.dart';
import 'package:recomp_tracker/features/meals/food_home_screen.dart';
import 'package:recomp_tracker/features/today/today_providers.dart';
import 'package:recomp_tracker/plan/plan.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Plan plan;
  late Content content;
  late AppDatabase db;
  late ProviderContainer container;
  setUpAll(() async {
    plan = parsePlan(File('assets/plan/plan.json').readAsStringSync());
    content = await loadContent(rootBundle);
  });
  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
  });

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> unmount(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    container.dispose(); // stops the nowProvider timer
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await t.pump(const Duration(milliseconds: 100));
  }

  Future<void> pump(
    WidgetTester t,
    Widget screen, {
    Brightness b = Brightness.light,
    double scale = 1,
    Size size = const Size(390, 844),
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(body: screen),
        ),
        GoRoute(
          path: '/food/meal/:s',
          builder: (_, s) => Text('meal ${s.pathParameters['s']}'),
        ),
      ],
    );
    container = ProviderContainer(
      overrides: [
        // Wednesday 9 Dec 2026, 13:10 IST.
        clockProvider.overrideWithValue(
          FixedClock(DateTime.parse('2026-12-09T13:10:00+05:30')),
        ),
        planProvider.overrideWith((ref) async => plan),
        contentProvider.overrideWith((ref) async => content),
        databaseProvider.overrideWithValue(db),
      ],
    );
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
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
    await settle(t);
  }

  Future<void> eat(String slot) => db.putMeal(
    '2026-12-09',
    slot,
    MealLogCompanion(eaten: const Value(true)),
  );

  testWidgets('summary at 13:10 with breakfast and mid-morning eaten', (
    t,
  ) async {
    await eat('bf');
    await eat('mm');
    final sem = t.ensureSemantics();
    await pump(t, const FoodHomeScreen());
    expect(find.text('1,438'), findsOneWidget);
    expect(find.text('kcal left · 481 of 1,919 planned'), findsOneWidget);
    expect(find.textContaining('28/125 g'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Lunch, current')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Breakfast, eaten')), findsOneWidget);
    expect(t.takeException(), isNull);
    sem.dispose();
    await unmount(t);
  });

  testWidgets('mark eaten ripples to Today and Undo reverts', (t) async {
    await pump(t, const MealDetailScreen('lunch'), size: const Size(390, 1600));
    final before = container.read(todaySnapshotProvider).value!.protein.value;
    await t.tap(find.text('Mark eaten'));
    await settle(t);
    await settle(t);
    expect(find.text('Eaten ✓ · Undo'), findsOneWidget);
    expect((await db.select(db.mealLog).get()).single.eaten, isTrue);
    expect(
      (await db.select(db.timelineLog).get()).single.itemKey,
      'meal:lunch',
    );
    expect(
      container.read(todaySnapshotProvider).value!.protein.value,
      greaterThan(before),
    );
    await t.tap(find.text('Undo'));
    await settle(t);
    await settle(t);
    expect((await db.select(db.mealLog).get()).single.eaten, isFalse);
    expect(await db.select(db.timelineLog).get(), isEmpty);
    expect(container.read(todaySnapshotProvider).value!.protein.value, before);
    await unmount(t);
  });

  testWidgets(
    'segment is kept across a rebuild; openShopping selects Shopping',
    (t) async {
      await pump(t, const FoodHomeScreen());
      await t.tap(find.text('Recipes'));
      await settle(t);
      expect(container.read(foodSegmentProvider), FoodSegment.recipes);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildTheme(Brightness.light),
            home: const Scaffold(body: FoodHomeScreen()),
          ),
        ),
      );
      await settle(t);
      // Recipes view still showing; the selected chip reads "✓ This week".
      expect(find.textContaining('This week'), findsWidgets);
      container.read(foodSegmentProvider.notifier).set(FoodSegment.meals);
      selectFoodSegment(
        t.element(find.byType(FoodHomeScreen)),
        FoodSegment.shopping,
      );
      expect(container.read(foodSegmentProvider), FoodSegment.shopping);
      await unmount(t);
    },
  );

  for (final b in Brightness.values) {
    testWidgets('goldens ${b.name} at 130%', (t) async {
      await eat('bf');
      await eat('mm');
      await pump(
        t,
        const FoodHomeScreen(),
        b: b,
        scale: 1.3,
        size: const Size(360, 780),
      );
      expect(t.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/meals_${b.name}.png'),
      );
      await unmount(t);
      await pump(
        t,
        const MealDetailScreen('lunch'),
        b: b,
        scale: 1.3,
        size: const Size(360, 780),
      );
      expect(t.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/meal_detail_${b.name}.png'),
      );
      await unmount(t);
    });
  }
}
