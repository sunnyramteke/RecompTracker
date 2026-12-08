import 'dart:async';

import 'package:drift/drift.dart' show OrderingTerm, innerJoin;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../engine/checkin.dart';
import '../core/clock.dart';
import '../features/today/today_snapshot.dart' show lightDayFrom;
import 'providers.dart';

// Hand-written (no codegen): riverpod_generator cannot resolve drift's generated row types.

/// Daily logs from 7 days before today (readiness and later M3 screens).
final recentLogsProvider = StreamProvider.autoDispose<List<DailyLogData>>((
  ref,
) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(databaseProvider)
      .watchDailySince(dateKey(today.subtract(const Duration(days: 7))));
});

/// Bad-day rule (SPEC §5.5) from today's sleep/HR and the previous days' HR.
final lightDayProvider = Provider.autoDispose<bool>(
  (ref) => lightDayFrom(
    ref.watch(recentLogsProvider).value ?? const [],
    dateKey(ref.watch(todayProvider)),
    ref.watch(betaBlockerProvider),
  ),
);

/// The clock, re-read at every minute boundary (Today's Next Up). The app shell
/// invalidates it on resume. Crossing midnight also rebuilds [todayProvider].
final nowProvider = Provider.autoDispose<DateTime>((ref) {
  final clock = ref.watch(clockProvider);
  final now = clock.now();
  final tick = Timer(Duration(seconds: 60 - now.second), () {
    if (planDateOf(clock.now()) != planDateOf(now)) {
      ref.invalidate(todayProvider);
    }
    ref.invalidateSelf();
  });
  ref.onDispose(tick.cancel);
  return now;
});

/// Today's (or the latest) session row for a workout id; null before the first set.
final openSessionProvider = StreamProvider.autoDispose
    .family<WorkoutSessionData?, String>(
      (ref, workoutId) => ref
          .watch(databaseProvider)
          .watchOpenSession(dateKey(ref.watch(todayProvider)), workoutId),
    );

final sessionSetsProvider = StreamProvider.autoDispose
    .family<List<SetLogData>, int>(
      (ref, sessionId) => ref.watch(databaseProvider).watchSets(sessionId),
    );

/// Personal bests set in a session (badges on sets, summary lines).
final sessionPbsProvider = StreamProvider.autoDispose
    .family<List<PersonalBestData>, int>(
      (ref, sessionId) =>
          ref.watch(databaseProvider).watchSessionPbs(sessionId),
    );

/// Latest unfinished session (Today's "Resume session" card); null when none.
final unfinishedSessionProvider =
    StreamProvider.autoDispose<WorkoutSessionData?>(
      (ref) => ref
          .watch(databaseProvider)
          .watchUnfinishedSessions()
          .map((l) => l.firstOrNull),
    );

/// One day's `daily_log` row, by 'yyyy-MM-dd'.
final dayLogProvider = StreamProvider.autoDispose.family<DailyLogData?, String>(
  (ref, date) => ref.watch(databaseProvider).watchDay(date),
);

final mealLogsProvider = StreamProvider.autoDispose
    .family<List<MealLogData>, String>(
      (ref, date) => ref.watch(databaseProvider).watchMeals(date),
    );

final supplementLogsProvider = StreamProvider.autoDispose
    .family<List<SupplementLogData>, String>(
      (ref, date) => ref.watch(databaseProvider).watchSupplements(date),
    );

/// Latest day up to today with a cigarette logged (SPEC §5.9 smoke-free days).
final lastSmokeProvider = StreamProvider.autoDispose<String?>(
  (ref) => ref
      .watch(databaseProvider)
      .watchLastSmokeDate(dateKey(ref.watch(todayProvider))),
);

// ---- M4: check-in and Progress ----

final allDailyProvider = StreamProvider.autoDispose<List<DailyLogData>>(
  (ref) => ref.watch(databaseProvider).watchDailySince(''),
);

final measurementsProvider = StreamProvider.autoDispose<List<MeasurementData>>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.measurement,
  )..orderBy([(t) => OrderingTerm.asc(t.date)])).watch();
});

final testsProvider = StreamProvider.autoDispose<List<PerformanceTestData>>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.performanceTest,
  )..orderBy([(t) => OrderingTerm.asc(t.date)])).watch();
});

final checkinsProvider = StreamProvider.autoDispose<List<CheckinData>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.checkin,
  )..orderBy([(t) => OrderingTerm.asc(t.date)])).watch();
});

/// Every logged strength set with its session date, oldest first.
final setPointsProvider = StreamProvider.autoDispose<List<SetPoint>>((ref) {
  final db = ref.watch(databaseProvider);
  final q =
      db.select(db.setLog).join([
        innerJoin(
          db.workoutSession,
          db.workoutSession.id.equalsExp(db.setLog.sessionId),
        ),
      ])..orderBy([
        OrderingTerm.asc(db.workoutSession.startedAt),
        OrderingTerm.asc(db.setLog.setNo),
      ]);
  return q.watch().map(
    (rows) => [
      for (final r in rows)
        if (r.readTable(db.setLog).reps != null)
          SetPoint(
            r.readTable(db.workoutSession).date,
            r.readTable(db.setLog).exerciseId,
            r.readTable(db.setLog).weightKg ?? 0,
            r.readTable(db.setLog).reps!,
            r.readTable(db.setLog).rpe,
          ),
    ],
  );
});

final _overridesProvider = StreamProvider.autoDispose<List<PlanOverrideData>>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.planOverride,
  )..where((t) => t.active.equals(true))).watch();
});

int _sumOverrides(Ref ref, String kind) => [
  for (final o
      in ref.watch(_overridesProvider).value ?? const <PlanOverrideData>[])
    if (o.kind == kind) o.delta,
].fold(0, (a, b) => a + b);

/// Accepted `plan_override` totals (SPEC §5.7), fed into the kcal and step targets.
final kcalOffsetProvider = Provider.autoDispose<int>(
  (ref) => _sumOverrides(ref, 'kcal'),
);
final stepOffsetProvider = Provider.autoDispose<int>(
  (ref) => _sumOverrides(ref, 'steps'),
);
