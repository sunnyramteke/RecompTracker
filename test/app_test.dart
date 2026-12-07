import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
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
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/features/run/run_screen.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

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

  testWidgets('first launch shows the disclaimer once', (tester) async {
    await pumpAt(tester, '2026-12-07', false);
    expect(find.textContaining('does not replace your doctor'), findsOneWidget);
    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();
    expect(find.textContaining('does not replace your doctor'), findsNothing);
  });

  testWidgets('before start', (tester) async {
    await pumpAt(tester, '2026-12-06', true);
    expect(find.text('Plan starts 7 December'), findsOneWidget);
  });

  testWidgets('week 1 shows P0_LIGHT, no deload badge', (tester) async {
    await pumpAt(tester, '2026-12-07', true);
    expect(find.text('Week 1'), findsOneWidget);
    expect(find.text('Light full body'), findsOneWidget);
    expect(find.text('Deload'), findsNothing);
  });

  testWidgets('week 8 shows deload badge and P1_FBB', (tester) async {
    await pumpAt(tester, '2027-01-25', true);
    expect(find.text('Week 8'), findsOneWidget);
    expect(find.text('Deload'), findsOneWidget);
    expect(find.text('Full Body B'), findsOneWidget);
  });

  testWidgets('week 53 shows plan complete', (tester) async {
    await pumpAt(tester, '2027-12-06', true);
    expect(find.text('Plan complete — import the next plan'), findsOneWidget);
  });

  testWidgets('plan tab → workout → cue in 2 taps', (tester) async {
    await pumpAt(tester, '2026-12-07', true);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Full Body A'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Elbows inside knees, chest tall'),
      findsOneWidget,
    );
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

  Future<void> beginSession(WidgetTester tester) async {
    await tester.tap(find.text('Start session'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Warm-up done'));
    await tester.pumpAndSettle();
  }

  testWidgets('pre-session sheet: estimate, list; skip warm-up needs 2 taps', (
    tester,
  ) async {
    await pumpAt(tester, '2026-12-21', true); // P1_FBA
    await tester.ensureVisible(find.text('Start workout').first);
    await tester.pump();
    await tester.tap(find.text('Start workout').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('About '), findsOneWidget);
    expect(find.byType(Dismissible), findsWidgets);
    await tester.tap(find.text('Start session'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip warm-up'));
    await tester.pump();
    expect(find.byTooltip('Mark set 1 done'), findsNothing);
    await tester.tap(find.text('Tap again to skip'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Mark set 1 done'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('workout player: save a set → logged, rest timer runs', (
    tester,
  ) async {
    await pumpAt(tester, '2026-12-21', true); // P1_FBA
    await tester.ensureVisible(find.text('Start workout').first);
    await tester.pump();
    await tester.tap(find.text('Start workout').first);
    await tester.pumpAndSettle();
    await beginSession(tester);
    await tester.tap(find.byTooltip('Mark set 1 done'));
    final rows = (await tester.runAsync(() async {
      for (var i = 0; i < 40; i++) {
        final r = await db.select(db.setLog).get();
        if (r.isNotEmpty) return r;
        await Future.delayed(const Duration(milliseconds: 50));
      }
      return <SetLogData>[];
    }))!;
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(rows.single.setNo, 1);
    expect(find.textContaining('Rest '), findsOneWidget);
    await tester.tap(
      find.text('Skip').hitTestable(),
    ); // cancels the periodic timer
    await tester.pumpWidget(
      const SizedBox(),
    ); // unmount; drift stream cleanup timers are flushed below
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  });

  /// Unmounts and lets drift's stream-cleanup timers run.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('3-set exercise logs in 3 taps, then the pager advances', (
    tester,
  ) async {
    await pumpAt(tester, '2026-12-21', true); // P1_FBA: goblet squat 3 × 8–10
    await tester.ensureVisible(find.text('Start workout').first);
    await tester.pump();
    await tester.tap(find.text('Start workout').first);
    await tester.pumpAndSettle();
    await beginSession(tester);
    var taps = 0;
    for (var n = 1; n <= 3; n++) {
      await tester.tap(find.byTooltip('Mark set $n done'));
      taps++;
      final rows = await poll(tester, () async {
        final r = await db.select(db.setLog).get();
        return r.length >= n ? r : <SetLogData>[];
      });
      expect(rows.length, n);
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
          () => Future.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }
    expect(taps, 3);
    await tester.pump(const Duration(milliseconds: 700)); // 600 ms auto-advance
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('2 / 8'), findsOneWidget);
    await tester.tap(find.text('Skip').hitTestable());
    await unmount(tester);
  });

  testWidgets('upper circuit shows rounds and rests between them', (
    tester,
  ) async {
    await pumpAt(tester, '2026-12-22', true); // Tue: run-walk + core + circuit
    router.go('/today/workout/P1_UPPER_CIRCUIT');
    await tester.pumpAndSettle();
    await beginSession(tester);
    expect(find.text('Round 1 of 3'), findsOneWidget);
    expect(find.text('60 s rest between rounds'), findsOneWidget);
    await tester.tap(find.byTooltip('Mark set 1 done'));
    await poll(tester, () => db.select(db.setLog).get());
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      find.textContaining('Rest '),
      findsNothing,
    ); // no rest inside a round
    await unmount(tester);
  });

  testWidgets('beating history shows a PB badge and stores the PB', (
    tester,
  ) async {
    // Earlier session: goblet squat 5 kg × 5. Suggestion holds 5 kg at 10 reps.
    await tester.runAsync(() async {
      final old = await db.startSession(
        WorkoutSessionCompanion.insert(
          date: '2026-12-14',
          workoutId: 'P1_FBA',
          phase: 1,
          week: 2,
          startedAt: DateTime.parse('2026-12-14T07:00:00+05:30'),
        ),
      );
      await db.addSet(
        SetLogCompanion.insert(
          sessionId: old,
          exerciseId: 'goblet_squat',
          setNo: 1,
          weightKg: const Value(5),
          reps: const Value(5),
        ),
      );
    });
    await pumpAt(tester, '2026-12-21', true);
    // Monday summary, sleep and water cards push the session below the lazy list's built area.
    await tester.scrollUntilVisible(
      find.text('Start workout'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start workout').first);
    await tester.pumpAndSettle();
    await beginSession(tester);
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Mark set 1 done'));
    // No DB polling here: the PB scan is a chain of awaits that only advances while pumping.
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    final pbs = (await tester.runAsync(
      () => db.select(db.personalBest).get(),
    ))!;
    expect(pbs.map((p) => p.kind), containsAll(['e1rm', 'repsAtWeight']));
    expect(find.text('PB'), findsOneWidget);
    await tester.tap(find.text('Skip').hitTestable());
    await unmount(tester);
  });

  testWidgets('Finish shows the summary; Done saves note and energy', (
    tester,
  ) async {
    await pumpAt(tester, '2026-12-21', true);
    await tester.ensureVisible(find.text('Start workout').first);
    await tester.pump();
    await tester.tap(find.text('Start workout').first);
    await tester.pumpAndSettle();
    await beginSession(tester);
    await tester.tap(find.byTooltip('Mark set 1 done'));
    await poll(tester, () => db.select(db.setLog).get());
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.tap(find.text('Finish'));
    await poll(
      tester,
      () async => [
        for (final r in await db.select(db.workoutSession).get())
          if (r.finishedAt != null) r,
      ],
    );
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(find.text('Workout done'), findsOneWidget);
    expect(find.textContaining('1/'), findsOneWidget); // sets done / planned
    expect(find.text('Next time'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('Done'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.enterText(find.byType(TextField), 'felt strong');
    await tester.tap(find.text('4'));
    await tester.tap(find.text('Done'));
    final rows = await poll(
      tester,
      () async => [
        for (final r in await db.select(db.workoutSession).get())
          if (r.energy != null) r,
      ],
    );
    expect([rows.single.notes, rows.single.energy], ['felt strong', 4]);
    await unmount(tester);
  });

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

  testWidgets('player: first-time banner opens the guide and is gone after', (
    tester,
  ) async {
    await pumpAt(tester, '2026-12-21', true); // P1_FBA
    await tester.ensureVisible(find.text('Start workout').first);
    await tester.pump();
    await tester.tap(find.text('Start workout').first);
    await tester.pumpAndSettle();
    await beginSession(tester);
    expect(find.text('New exercise — see how'), findsOneWidget);
    await tester.tap(find.byTooltip('Exercise guide'));
    // The photo flip never settles; pump past the sheet animation instead.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Start'), findsOneWidget); // the guide's photo caption
    await tester.tapAt(const Offset(10, 10)); // barrier: close the sheet
    await tester.pumpAndSettle();
    expect(find.text('New exercise — see how'), findsNothing);
    expect(
      find.byTooltip('Mark set 1 done'),
      findsOneWidget,
    ); // player state kept
    await tester.pumpWidget(const SizedBox()); // unmount; flush drift timers
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('130% text scale: Today and the player do not overflow', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpAt(tester, '2026-12-21', true);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Start workout').first);
    await tester.pump();
    await tester.tap(find.text('Start workout').first);
    await tester.pumpAndSettle();
    await beginSession(tester);
    expect(find.byTooltip('Mark set 1 done'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Today: tick a meal and log a cigarette → rows written', (
    tester,
  ) async {
    await pumpAt(tester, '2026-12-07', true);
    await tester.dragUntilVisible(
      find.byTooltip('Log a cigarette'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.ensureVisible(find.byTooltip('Log a cigarette'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Log a cigarette'));
    final day = await poll(tester, () => db.select(db.dailyLog).get());
    expect(day.single.cigarettes, 1);

    final breakfast = find.textContaining('07:55  ');
    await tester.dragUntilVisible(
      breakfast,
      find.byType(ListView),
      const Offset(0, 300),
    );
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
      expect(
        find.text('Weight (kg) — daily and 7-day average'),
        findsOneWidget,
      );
    },
  );
}
