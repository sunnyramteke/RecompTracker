import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/engine/personal_best.dart';
import 'package:recomp_tracker/engine/progression.dart';
import 'package:recomp_tracker/features/workout/workout_player.dart';
import 'package:recomp_tracker/features/workout/workout_summary.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/ui.dart';

final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());
final stopState = StateProvider<PlayerStop?>((_) => null);
late AppDatabase db;

/// Monday 2026-12-07, week 1: P0_LIGHT (7 exercises, 14 sets, side plank on the end).
Future<void> pumpPlayer(
  WidgetTester tester, {
  Map<String, String> settings = const {},
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/today/workout/P0_LIGHT',
    routes: [
      GoRoute(
        path: '/today',
        builder: (_, _) => const Scaffold(body: Text('TODAY')),
        routes: [
          GoRoute(
            path: 'workout/:token',
            builder: (_, s) => WorkoutPlayer(token: s.pathParameters['token']!),
          ),
        ],
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(
          FixedClock(DateTime.parse('2026-12-07T07:30:00+05:30')),
        ),
        planProvider.overrideWith((ref) async => plan),
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(settings),
        playerStopProvider.overrideWith((ref) => ref.watch(stopState)),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildTheme(brightness),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await settle(tester);
}

/// Lets drift's streams deliver outside fake-async, then rebuilds.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).first);
  await settle(tester);
}

Future<void> startAndSkipWarmup(WidgetTester tester) async {
  await tapText(tester, 'Start session');
  await tapText(tester, 'Skip warm-up');
  await tapText(tester, 'Tap again to skip warm-up');
}

Future<List<SetLogData>> loggedSets(WidgetTester tester) async =>
    (await tester.runAsync(() => db.select(db.setLog).get()))!;

/// Lets drift's close timers run so the invariant check passes.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void tw(String name, Future<void> Function(WidgetTester) body) =>
    testWidgets(name, (t) async {
      await body(t);
      await unmount(t);
    });

void main() {
  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() => db.close());

  tw('pre-session: summary line, HR field only when HR is on', (tester) async {
    await pumpPlayer(tester);
    expect(find.text('Before you start'), findsOneWidget);
    expect(find.text('Start session'), findsOneWidget);
    expect(find.textContaining('7 exercises · 14 sets'), findsOneWidget);
    expect(find.text('Waking HR'), findsOneWidget);
    await unmount(tester);
    await pumpPlayer(tester, settings: {kBetaBlocker: '1'});
    expect(find.text('Waking HR'), findsNothing);
    expect(find.text('Sleep (h)'), findsOneWidget);
  });

  tw('Skip warm-up needs two taps within 4 s', (tester) async {
    await pumpPlayer(tester);
    await tapText(tester, 'Start session');
    await tapText(tester, 'Skip warm-up');
    expect(find.text('Tap again to skip warm-up'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4, milliseconds: 100));
    expect(find.text('Skip warm-up'), findsOneWidget); // reset
    await tapText(tester, 'Skip warm-up');
    await tapText(tester, 'Tap again to skip warm-up');
    expect(find.text('Warm-up'), findsNothing);
    expect(find.text('Goblet squat'), findsWidgets);
  });

  tw('a full exercise takes 2 taps; rest bar clears the card', (tester) async {
    await pumpPlayer(tester);
    await startAndSkipWarmup(tester);
    expect(find.text('✓ Log set'), findsOneWidget);
    expect(find.text('RPE'), findsOneWidget); // goblet squat has an RPE
    await tapText(tester, '✓ Log set');
    expect(find.byType(PlayerRestTimerBar), findsOneWidget);
    expect(find.text('Rest · next Set 2'), findsOneWidget);
    final card = tester.getRect(find.byType(ActiveSetCard));
    final bar = tester.getRect(find.byType(PlayerRestTimerBar));
    expect(card.bottom, lessThanOrEqualTo(bar.top));
    await tapText(tester, '✓ Log set');
    expect((await loggedSets(tester)).length, 2);
    // 600 ms later the pager moves on and the rest bar names the next exercise.
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Next: '), findsOneWidget);
    expect(find.text('2 / 7'), findsOneWidget);
  });

  tw('rest bar adjusts and skips', (tester) async {
    await pumpPlayer(tester);
    await startAndSkipWarmup(tester);
    await tapText(tester, '✓ Log set');
    expect(find.text('1:15'), findsOneWidget);
    await tapText(tester, '+15');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('1:30'), findsOneWidget);
    await tapText(tester, 'Skip');
    expect(find.byType(PlayerRestTimerBar), findsNothing);
  });

  tw('RPE chips are hidden when the exercise has no RPE', (tester) async {
    await pumpPlayer(tester);
    await startAndSkipWarmup(tester);
    // dead bug and side plank have rpe: null; page to the side plank (last).
    final pager = find.byType(PageView);
    for (var i = 0; i < 6; i++) {
      await tester.drag(pager, const Offset(-400, 0));
      await tester.pumpAndSettle();
    }
    expect(find.text('Hold'), findsNothing);
    expect(find.text('Start hold'), findsOneWidget);
    expect(find.text('RPE'), findsNothing);
  });

  tw('stop card pauses logging and saves with end_reason stopped', (
    tester,
  ) async {
    await pumpPlayer(tester);
    await startAndSkipWarmup(tester);
    await tapText(tester, '✓ Log set');
    expect(find.byType(PlayerRestTimerBar), findsOneWidget);
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
        .read(stopState.notifier)
        .state = (
      trigger: 'chest_pain',
      reason: 'You reported chest pain.',
    );
    await settle(tester);
    expect(find.text('Stop and call your doctor'), findsOneWidget);
    expect(find.text('✓ Log set'), findsNothing);
    expect(find.text('Paused'), findsOneWidget);
    expect(find.byType(PlayerRestTimerBar), findsNothing);
    await tester.tap(find.text("I've spoken to them"));
    await settle(tester);
    expect(find.text('Stop and call your doctor'), findsNothing);
    expect(find.text('✓ Log set'), findsNothing); // stays off this session
    await tapText(tester, 'End session and save 1 set');
    final s = (await tester.runAsync(
      () => db.select(db.workoutSession).get(),
    ))!;
    expect(s.single.finishedAt, isNotNull);
    expect(s.single.endReason, SessionEndReason.stopped.name);
    expect(find.text('Nice work'), findsOneWidget);
  });

  tw('leave dialog keeps the sets; reopening resumes', (tester) async {
    await pumpPlayer(tester);
    await startAndSkipWarmup(tester);
    await tapText(tester, '✓ Log set');
    await tester.tap(find.byTooltip('Close'));
    await settle(tester);
    expect(find.text('Leave session?'), findsOneWidget);
    await tapText(tester, 'Keep training');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Leave session?'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await settle(tester);
    await tapText(tester, 'Resume later');
    expect(find.text('TODAY'), findsOneWidget);
    expect((await loggedSets(tester)).length, 1);
    final open = (await tester.runAsync(
      () => db.select(db.workoutSession).get(),
    ))!;
    expect(open.single.finishedAt, isNull);
    // Reopen: straight to the exercise, no pre-session.
    await unmount(tester);
    await pumpPlayer(tester);
    expect(find.text('Start session'), findsNothing);
    expect(find.text('Set 2 of 2'), findsOneWidget);
  });

  for (final b in Brightness.values) {
    tw('130% text: exercise screen has no overflow (${b.name})', (
      tester,
    ) async {
      await pumpPlayer(tester, textScale: 1.3, brightness: b);
      await tapText(tester, 'Start session');
      expect(tester.takeException(), isNull); // pre-session
      // At 130% the buttons sit below the fold of the checklist.
      await tester.scrollUntilVisible(find.text('Skip warm-up'), 100);
      await tapText(tester, 'Skip warm-up');
      await tapText(tester, 'Tap again to skip warm-up');
      expect(tester.takeException(), isNull);
      await tapText(tester, '✓ Log set');
      expect(tester.takeException(), isNull);
    });
  }

  group('summary', () {
    Future<(WorkoutSessionData, List<SetLogData>)> seed(
      WidgetTester tester,
    ) async => (await tester.runAsync(() async {
      final id = await db.startSession(
        WorkoutSessionCompanion.insert(
          date: '2026-12-07',
          workoutId: 'P0_LIGHT',
          phase: 0,
          week: 1,
          startedAt: DateTime(2026, 12, 7, 6, 30),
        ),
      );
      final ids = <int>[];
      for (final (i, kg, r) in [(1, 12.5, 10), (2, 12.5, 8), (3, 0.0, 20)]) {
        ids.add(
          await db.addSet(
            SetLogCompanion.insert(
              sessionId: id,
              exerciseId: 'goblet_squat',
              setNo: i,
              weightKg: Value(kg),
              reps: Value(r),
            ),
          ),
        );
      }
      await db.addPbs(
        ids.first,
        'goblet_squat',
        '2026-12-07',
        personalBests(LoggedSet(12.5, 10, null), [LoggedSet(10, 8, null)]),
      );
      await db.finishSession(
        id,
        DateTime(2026, 12, 7, 7, 18),
        reason: SessionEndReason.completed,
      );
      final s = await (db.select(db.workoutSession)).getSingle();
      return (s, await db.select(db.setLog).get());
    }))!;

    test('volume is Σ kg × reps with Indian grouping', () {
      SetLogData s(double kg, int r) => SetLogData(
        id: 1,
        sessionId: 1,
        exerciseId: 'x',
        setNo: 1,
        weightKg: kg,
        reps: r,
        isSubstitute: false,
        loggedAt: DateTime(2026),
      );
      expect(sessionVolume([s(12.5, 10), s(12.5, 8), s(0, 20)]), 225);
      expect(fmtVolume(235000), '2,35,000');
      expect(fmtVolume(2350), '2,350');
    });

    tw('stat cards and PB rows match the session', (tester) async {
      final (session, sets) = await seed(tester);
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            initialSettingsProvider.overrideWithValue(const {}),
          ],
          child: MaterialApp(
            theme: buildTheme(Brightness.light),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)), // 130%
              child: child!,
            ),
            home: Scaffold(
              body: WorkoutSummary(
                session: session,
                sets: sets,
                planned: 4,
                exercises: [plan.workouts['P0_LIGHT']!.exercises.first],
                name: (id) => 'Goblet squat',
              ),
            ),
          ),
        ),
      );
      await settle(tester);
      expect(find.text('48 min'), findsOneWidget);
      expect(find.text('3/4'), findsOneWidget);
      expect(find.text('225 kg'), findsOneWidget);
      expect(find.text('PERSONAL BESTS'), findsOneWidget);
      expect(find.text('Goblet squat · 12.5 kg × 10'), findsOneWidget);
      expect(find.text('NEXT TIME'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
