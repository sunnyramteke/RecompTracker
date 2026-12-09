import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/app/app.dart';
import 'package:recomp_tracker/app/db_providers.dart';
import 'package:recomp_tracker/app/nav_state.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/content/content_repository.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/features/more/more_screen.dart';
import 'package:recomp_tracker/features/settings/settings_screen.dart';
import 'package:recomp_tracker/ui/ui.dart';

final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());
late Content content;
late ProviderContainer container;

Future<void> pump(WidgetTester tester) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = AppDatabase(NativeDatabase.memory());
  container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(
        FixedClock(DateTime.parse('2026-12-07T07:00:00+05:30')),
      ),
      planProvider.overrideWith((ref) async => plan),
      contentProvider.overrideWith((ref) async => content),
      databaseProvider.overrideWithValue(db),
      recentLogsProvider.overrideWith((ref) => Stream.value(const [])),
      mealLogsProvider.overrideWith((ref, _) => Stream.value(const [])),
      supplementLogsProvider.overrideWith((ref, _) => Stream.value(const [])),
      dayLogProvider.overrideWith((ref, _) => Stream.value(null)),
      lastSmokeProvider.overrideWith((ref) => Stream.value(null)),
      unfinishedSessionProvider.overrideWith((ref) => Stream.value(null)),
      allDailyProvider.overrideWith((ref) => Stream.value(const [])),
      measurementsProvider.overrideWith((ref) => Stream.value(const [])),
      testsProvider.overrideWith((ref) => Stream.value(const [])),
      setPointsProvider.overrideWith((ref) => Stream.value(const [])),
      kcalOffsetProvider.overrideWithValue(0),
      stepOffsetProvider.overrideWithValue(0),
      initialSettingsProvider.overrideWithValue({kDisclaimer: '1'}),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const RecompApp()),
  );
  await tester.pumpAndSettle();
}

/// Index of the highlighted tab, read from the pill's semantics.
int highlighted(WidgetTester tester) =>
    tester.widget<PillNavBar>(find.byType(PillNavBar)).selectedIndex;

Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(PillNavBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

Future<void> openSettings(WidgetTester tester) async {
  await tapTab(tester, 'More');
  await tapMoreRow(tester, 'Settings');
}

/// More's list is lazy and the pill floats over its bottom: scroll the row clear first.
Future<void> tapMoreRow(WidgetTester tester, String label) async {
  await tester.scrollUntilVisible(
    find.text(label),
    200,
    scrollable: find.descendant(
      of: find.byType(MoreBody),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// testWidgets with the app unmounted afterwards (nowProvider keeps a timer).
void appTest(String name, Future<void> Function(WidgetTester) body) =>
    testWidgets(name, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.pump(const Duration(milliseconds: 100));
    });

void main() {
  setUpAll(() async => content = await loadContent(rootBundle));
  setUp(() => router.go('/today'));

  appTest('More > Settings > Food > More shows More; Settings reopens fresh', (
    tester,
  ) async {
    await pump(tester);
    await openSettings(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
    await tapTab(tester, 'Food');
    await tapTab(tester, 'More');
    expect(find.byType(MoreBody), findsOneWidget); // More root
    expect(find.byType(SettingsScreen), findsNothing);
    await tapMoreRow(tester, 'Settings');
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  appTest('pill visible on pushed screen with origin tab highlighted; tab '
      'tap closes it', (tester) async {
    await pump(tester);
    await openSettings(tester);
    expect(find.byType(PillNavBar), findsOneWidget);
    expect(highlighted(tester), 4);
    await tapTab(tester, 'Train');
    expect(router.state.uri.path, '/train');
    expect(highlighted(tester), 1);
  });

  appTest('pushed screen from Today keeps Today highlighted', (tester) async {
    await pump(tester);
    router.push('/food/meal/bf');
    await tester.pumpAndSettle();
    expect(find.byType(PillNavBar), findsOneWidget);
    expect(highlighted(tester), 0);
    router.pop();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/today');
  });

  appTest('pill hidden on recipe and craving', (tester) async {
    await pump(tester);
    router.push('/more/smoking/craving');
    await tester.pumpAndSettle();
    expect(find.byType(PillNavBar).hitTestable(), findsNothing);
    router.go('/today');
    await tester.pumpAndSettle();
    router.push('/food/recipe/none');
    await tester.pumpAndSettle();
    expect(find.byType(PillNavBar).hitTestable(), findsNothing);
  });

  appTest('modal bottom sheet covers the pill', (tester) async {
    await pump(tester);
    showModalBottomSheet<void>(
      context: tester.element(find.byType(PillNavBar)),
      builder: (_) => const SizedBox(height: 300, child: Text('sheet')),
    );
    await tester.pumpAndSettle();
    expect(find.text('sheet'), findsOneWidget);
    expect(find.byType(PillNavBar).hitTestable(), findsNothing);
  });

  appTest('back pops one pushed screen at a time', (tester) async {
    await pump(tester);
    router.go('/more');
    await tester.pumpAndSettle();
    router.push('/more/plan');
    await tester.pumpAndSettle();
    router.push('/more/plan/workout/P1_FBA');
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Full Body A'), findsWidgets); // plan browser
    expect(router.state.uri.path, '/more/plan');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/more');
  });

  appTest('deep link /more/settings opens above More, More highlighted', (
    tester,
  ) async {
    await pump(tester);
    router.go('/more/settings');
    await tester.pumpAndSettle();
    expect(highlighted(tester), 4);
    router.pop();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/more');
  });

  appTest('/food/shopping redirects to Food with Shopping segment', (
    tester,
  ) async {
    await pump(tester);
    router.go('/food/shopping');
    await tester.pump(
      const Duration(milliseconds: 100),
    ); // spinner never settles
    expect(router.state.uri.path, '/food');
    expect(container.read(foodSegmentProvider), FoodSegment.shopping);
  });
}
