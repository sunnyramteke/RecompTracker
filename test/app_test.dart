import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/content/content_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/app/app.dart';
import 'package:recomp_tracker/app/db_providers.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/app/routes.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/features/more/more_screen.dart';
import 'package:recomp_tracker/features/run/run_screen.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/ui.dart';

final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());

late AppDatabase db;
late Content content; // preloaded: `compute` needs real time, not fake-async

/// Pumps the app with the clock at 07:00 IST on [iso]; [seen] = disclaimer already acknowledged.
Future<void> pumpAt(
  WidgetTester tester,
  String iso,
  bool seen, {
  WorkoutSessionData? unfinished,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(
          FixedClock(DateTime.parse('${iso}T07:00:00+05:30')),
        ),
        planProvider.overrideWith((ref) async => plan),
        contentProvider.overrideWith((ref) async => content),
        databaseProvider.overrideWithValue(db),
        // drift streams keep timers alive; the widget tests don't need logs.
        recentLogsProvider.overrideWith((ref) => Stream.value(const [])),
        mealLogsProvider.overrideWith((ref, _) => Stream.value(const [])),
        supplementLogsProvider.overrideWith((ref, _) => Stream.value(const [])),
        dayLogProvider.overrideWith((ref, _) => Stream.value(null)),
        lastSmokeProvider.overrideWith((ref) => Stream.value(null)),
        unfinishedSessionProvider.overrideWith(
          (ref) => Stream.value(unfinished),
        ),
        allDailyProvider.overrideWith((ref) => Stream.value(const [])),
        measurementsProvider.overrideWith((ref) => Stream.value(const [])),
        testsProvider.overrideWith((ref) => Stream.value(const [])),
        setPointsProvider.overrideWith((ref) => Stream.value(const [])),
        kcalOffsetProvider.overrideWithValue(0),
        stepOffsetProvider.overrideWithValue(0),
        initialSettingsProvider.overrideWithValue({if (seen) kDisclaimer: '1'}),
      ],
      child: const RecompApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async => content = await loadContent(rootBundle));
  // Not closed: close() never completes inside testWidgets' fake-async zone.
  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
    router.go(
      '/today',
    ); // the router is global and keeps its location between tests
  });

  testWidgets('first launch: splash shows the disclaimer card, then Today', (
    tester,
  ) async {
    router.go(AppRoutes.splash);
    await pumpAt(tester, '2026-12-07', false);
    expect(find.textContaining('does not replace your doctor'), findsOneWidget);
    expect(find.byType(PillNavBar), findsNothing);
    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();
    expect(find.textContaining('does not replace your doctor'), findsNothing);
    expect(router.state.uri.path, AppRoutes.today);
  });

  testWidgets('splash leaves straight for Today once the disclaimer is seen', (
    tester,
  ) async {
    router.go(AppRoutes.splash);
    await pumpAt(tester, '2026-12-07', true);
    expect(router.state.uri.path, AppRoutes.today);
    expect(find.textContaining('does not replace your doctor'), findsNothing);
  });

  testWidgets('before start', (tester) async {
    await pumpAt(tester, '2026-12-06', true);
    expect(find.text('Plan starts 7 December'), findsOneWidget);
  });

  testWidgets('week 1 shows P0_LIGHT, no deload badge', (tester) async {
    await pumpAt(tester, '2026-12-07', true);
    expect(find.text('Week 1'), findsOneWidget);
    expect(find.text('Light full body'), findsWidgets);
    expect(find.text('Deload'), findsNothing);
  });

  testWidgets('week 8 shows deload badge and P1_FBB', (tester) async {
    await pumpAt(tester, '2027-01-25', true);
    expect(find.text('Week 8'), findsOneWidget);
    expect(find.text('Deload'), findsOneWidget);
    expect(find.text('Full Body B'), findsWidgets);
  });

  testWidgets('week 53 shows plan complete', (tester) async {
    await pumpAt(tester, '2027-12-06', true);
    expect(find.text('Plan complete — import the next plan'), findsOneWidget);
  });

  testWidgets('plan tab → workout → cue in 2 taps', (tester) async {
    await pumpAt(tester, '2026-12-07', true);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    // More's list is lazy and the pill floats over its bottom: scroll the row clear first.
    await tester.scrollUntilVisible(
      find.text('Plan browser'),
      200,
      scrollable: find.descendant(
        of: find.byType(MoreBody),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(find.text('Plan browser'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan browser'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Full Body A'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Elbows inside knees, chest tall'),
      findsOneWidget,
    );
    // More's drift streams leave 0 ms close timers; unmount and flush them.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  /// Polls [query] outside fake-async until it returns a non-empty list.
  Future<List<T>> poll<T>(
    WidgetTester tester,
    Future<List<T>> Function() query,
  ) async => (await tester.runAsync(() async {
    for (var i = 0; i < 40; i++) {
      final r = await query();
      if (r.isNotEmpty) return r;
      await Future.delayed(const Duration(milliseconds: 50));
    }
    return <T>[];
  }))!;

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('Today offers to resume an unfinished session', (tester) async {
    final s = WorkoutSessionData(
      id: 1,
      date: '2026-12-21',
      workoutId: 'P1_FBA',
      phase: 1,
      week: 3,
      isDeload: false,
      isLightDay: false,
      startedAt: DateTime(2026, 12, 21, 6, 34),
      energy: null,
    );
    await pumpAt(tester, '2026-12-21', true, unfinished: s);
    expect(find.text('Resume session (started 06:34)?'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Today: tick a meal and log a cigarette → rows written', (
    tester,
  ) async {
    await pumpAt(tester, '2026-12-07', true);
    await tester.dragUntilVisible(
      find.byTooltip('Log a cigarette'),
      find.byType(Scrollable).first,
      const Offset(0, -300),
    );
    await tester.ensureVisible(find.byTooltip('Log a cigarette'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Log a cigarette'));
    final day = await poll(tester, () => db.select(db.dailyLog).get());
    expect(day.single.cigarettes, 1);

    final breakfast = find.text('Breakfast');
    await tester.dragUntilVisible(
      breakfast,
      find.byType(Scrollable).first,
      const Offset(0, 300),
    );
    // Scroll it clear of the glass app bar (it counts as "visible" under it).
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 250));
    await tester.pumpAndSettle();
    await tester.drag(breakfast, const Offset(500, 0)); // swipe right = eaten
    await tester.pumpAndSettle();
    final meals = await poll(tester, () => db.select(db.mealLog).get());
    expect((meals.single.slot, meals.single.eaten), ('bf', true));
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 200)),
    ); // let saveMeal finish
    expect(
      (await tester.runAsync(() => db.select(db.mealLog).get()))!.single.kcal,
      greaterThan(0),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Run: run-walk segments advance, manual entry writes run_log', (
    tester,
  ) async {
    await pumpAt(tester, '2026-12-22', true);
    final run = find.text('8x(1 min jog + 2 min walk)');
    await tester.dragUntilVisible(
      run,
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.ensureVisible(run);
    await tester.pumpAndSettle();
    await tester.tap(run);
    await tester.pumpAndSettle();
    expect(find.text('Next: Walk 1/8'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(find.text('Jog 1/8'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Walk 1/8'), findsOneWidget);
    await tester.tap(find.text('Pause')); // cancels the ticker
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, 'Distance, km'),
      '3.2',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Time, min'), '29');
    await tester.scrollUntilVisible(
      find.text('Save run'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(RunScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save run'));
    final runs = await poll(tester, () => db.select(db.runLog).get());
    expect(
      (
        runs.single.date,
        runs.single.type,
        runs.single.distanceKm,
        runs.single.durationMin,
      ),
      ('2026-12-22', 'runwalk', 3.2, 29.0),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Run: LONG_RUN_OR_SPORT offers a sport and writes activity_log', (
    tester,
  ) async {
    await pumpAt(tester, '2026-12-26', true); // Saturday, week 3
    router.go('/today/run?kind=long&set=Long%20easy%20run&sport=1');
    await tester.pumpAndSettle();
    expect(find.text('Sport'), findsOneWidget);
    await tester.tap(find.text('Sport'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Minutes played'),
      '45',
    );
    await tester.tap(find.text('Save sport'));
    final rows = await poll(tester, () => db.select(db.activityLog).get());
    expect(
      (rows.single.date, rows.single.type, rows.single.minutes),
      ('2026-12-26', 'sport', 45),
    );
    expect(await db.select(db.runLog).get(), isEmpty);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Daily log: out-of-range weight shows a friendly error', (
    tester,
  ) async {
    await pumpAt(tester, '2026-12-07', true);
    await tester.tap(find.text('Daily log'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Weight (kg)'),
      '900',
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Enter 30–250'), findsOneWidget);
  });

  testWidgets(
    'check-in wizard saves measurement, checkin row and report; Progress opens',
    (tester) async {
      tester.view.physicalSize = const Size(
        2400,
        4800,
      ); // tall: the whole wizard fits without scrolling
      addTearDown(tester.view.resetPhysicalSize);
      await pumpAt(tester, '2026-12-20', true);
      router.go('/more/checkin');
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Waist'), '89');
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('Next').hitTestable());
        await tester.pumpAndSettle();
      }
      expect(find.textContaining('Not enough data'), findsOneWidget);
      await tester.tap(find.text('Skip').hitTestable());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save and generate report').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Report saved'), findsOneWidget);
      expect(
        (await db.select(db.checkin).getSingle()).reportText,
        contains('CHECK-IN — Week 2, Phase 0 (2026-12-20)'),
      );
      expect((await db.select(db.measurement).getSingle()).waistCm, 89);

      router.go('/progress');
      await tester.pumpAndSettle();
      expect(find.text('NEXT MILESTONE · WEEK 12'), findsOneWidget);
      // More's drift streams leave 0 ms close timers; unmount and flush them.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );
}
