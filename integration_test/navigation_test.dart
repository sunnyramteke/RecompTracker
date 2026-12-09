// US-77 cross-tab navigation. Runs on a device
// (`flutter test integration_test/navigation_test.dart -d <device>`) and on the
// host test runner: assets come from rootBundle, nothing reads test/ files.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:recomp_tracker/app/app.dart';
import 'package:recomp_tracker/app/nav_state.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/app/routes.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/content/content_repository.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/features/meals/food_home_screen.dart';
import 'package:recomp_tracker/features/more/more_screen.dart';
import 'package:recomp_tracker/features/progress/progress_screen.dart';
import 'package:recomp_tracker/features/settings/settings_screen.dart';
import 'package:recomp_tracker/features/today/today_screen.dart';
import 'package:recomp_tracker/features/train/train_screen.dart';
import 'package:recomp_tracker/plan/plan.dart';
import 'package:recomp_tracker/plan/plan_loader.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/ui.dart';

late Plan plan;
late Content content;
late ProviderContainer container;

const tabLabels = ['Today', 'Train', 'Food', 'Progress', 'More'];
const tabRoots = [
  TodayScreen,
  TrainScreen,
  FoodHomeScreen,
  ProgressScreen,
  MoreScreen,
];

Future<void> pumpApp(WidgetTester tester) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = AppDatabase(NativeDatabase.memory());
  container = ProviderContainer(
    overrides: [
      // Wed 9 Dec 2026, 10:00 IST: week 1, a training day.
      clockProvider.overrideWithValue(
        FixedClock(DateTime.parse('2026-12-09T10:00:00+05:30')),
      ),
      planProvider.overrideWith((ref) async => plan),
      contentProvider.overrideWith((ref) async => content),
      databaseProvider.overrideWithValue(db),
      initialSettingsProvider.overrideWithValue({kDisclaimer: '1'}),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const RecompApp()),
  );
  await settle(tester);
}

/// Some screens keep a spinner or timer running, so pumpAndSettle never returns.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(PillNavBar), matching: find.text(label)),
  );
  await settle(tester);
}

int highlighted(WidgetTester tester) =>
    tester.widget<PillNavBar>(find.byType(PillNavBar)).selectedIndex;

bool pillShown() => find.byType(PillNavBar).hitTestable().evaluate().isNotEmpty;

void appTest(String name, Future<void> Function(WidgetTester) body) =>
    testWidgets(name, (tester) async {
      router.go(AppRoutes.today); // the router is global
      await pumpApp(tester);
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.pump(const Duration(seconds: 1));
    });

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    plan = parsePlan(await rootBundle.loadString(planAsset));
    content = await loadContent(rootBundle);
  });

  appTest('every pushed screen covers the pill; back shows the tab root '
      'with the pill', (tester) async {
    final exercise = content.library.exercises.keys.first;
    final pushed = <int, List<String>>{
      1: [
        AppRoutes.exercises,
        AppRoutes.exercise(exercise),
        AppRoutes.trainWorkout('P1_FBA'),
        AppRoutes.trainRun,
      ],
      2: [AppRoutes.foodMeal('bf'), AppRoutes.foodBatch, AppRoutes.foodHave],
      3: [
        for (final m in [
          'weight',
          'waist',
          'lifts',
          'cigarettes',
          'steps',
          'sleep',
          'water',
        ])
          AppRoutes.chart(m),
        AppRoutes.summaries,
      ],
      4: [
        AppRoutes.log(),
        AppRoutes.checkin,
        AppRoutes.history,
        AppRoutes.plan,
        AppRoutes.planWorkout('P1_FBA'),
        AppRoutes.settings,
        AppRoutes.about,
        AppRoutes.smoking,
      ],
    };
    for (final MapEntry(key: tab, value: paths) in pushed.entries) {
      final away = tab == 1 ? 2 : 1;
      for (final path in paths) {
        await tapTab(tester, tabLabels[tab]);
        router.push(path);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: path);
        expect(router.state.uri.toString(), path, reason: path);
        expect(pillShown(), isFalse, reason: 'pill on $path');
        // Back through every pushed page (plan > workout is two deep).
        while (!pillShown()) {
          router.pop();
          await settle(tester);
        }
        expect(highlighted(tester), tab, reason: 'highlight after $path');
        await tapTab(tester, tabLabels[away]);
        await tapTab(tester, tabLabels[tab]);
        expect(router.state.uri.path, AppRoutes.tabs[tab], reason: path);
        expect(find.byType(tabRoots[tab]), findsOneWidget, reason: path);
      }
    }
  });

  appTest('pill hidden on player, recipe and craving', (tester) async {
    final recipe = content.recipes.recipes.keys.first;
    for (final (tab, path) in [
      (0, AppRoutes.todayWorkout('P0_LIGHT')),
      (2, AppRoutes.foodRecipe(recipe)),
      (4, AppRoutes.craving),
    ]) {
      await tapTab(tester, tabLabels[tab]);
      router.push(path);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: path);
      expect(pillShown(), isFalse, reason: 'pill on $path');
      router.go(AppRoutes.tabs[tab]);
      await settle(tester);
      expect(pillShown(), isTrue, reason: 'pill back after $path');
    }
  });

  appTest('More > Settings > back > Food > More shows the More root', (
    tester,
  ) async {
    await tapTab(tester, 'More');
    final list = find.descendant(
      of: find.byType(MoreBody),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Settings'),
      200,
      scrollable: list,
    );
    await tester.ensureVisible(find.text('Settings'));
    await settle(tester);
    await tester.tap(find.text('Settings'));
    await settle(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(pillShown(), isFalse);
    router.pop();
    await settle(tester);
    await tapTab(tester, 'Food');
    await tapTab(tester, 'More');
    expect(find.byType(SettingsScreen), findsNothing);
    expect(find.byType(MoreBody), findsOneWidget);
    expect(router.state.uri.path, AppRoutes.more);
  });

  appTest('Food segment survives a tab switch; Today opens Food > Shopping', (
    tester,
  ) async {
    await tapTab(tester, 'Food');
    await tester.tap(
      find.descendant(
        of: find.byType(FoodHomeScreen),
        matching: find.text('Recipes'),
      ),
    );
    await settle(tester);
    await tapTab(tester, 'Progress');
    await tapTab(tester, 'Food');
    expect(container.read(foodSegmentProvider), FoodSegment.recipes);
    expect(find.textContaining('This week'), findsWidgets); // Recipes view

    // The Today Shopping row and Next Up action both call openShopping.
    await tapTab(tester, 'Today');
    // A ConsumerWidget's element is its WidgetRef.
    final today = tester.element(
      find
          .descendant(
            of: find.byType(TodayScreen),
            matching: find.byWidgetPredicate((w) => w is ConsumerWidget),
          )
          .first,
    );
    openShopping(today, today as WidgetRef);
    await settle(tester);
    expect(router.state.uri.path, AppRoutes.food);
    expect(container.read(foodSegmentProvider), FoodSegment.shopping);
    expect(highlighted(tester), 2);
  });
}
