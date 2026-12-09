import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/progress_queries.dart';
import '../../data/timeline_queries.dart';
import '../../engine/week_summary.dart';

/// A finished strength session on one date, with its set counts (04 Data).
typedef DoneSession = ({
  WorkoutSessionData session,
  int setsDone,
  int setsPlanned,
});

typedef TrainData = ({
  TrainWeek week,
  Map<String, DoneSession> sessions, // by date key
  RunLogData? lastRun,
});

/// Mon–Sun summary of the current plan week (engine [buildWeek]) plus the logs behind it.
final trainDataProvider = FutureProvider.autoDispose<TrainData>((ref) async {
  ref.watch(nowProvider);
  ref.watch(unfinishedSessionProvider);
  final plan = await ref.watch(planProvider.future);
  final db = ref.watch(databaseProvider);
  final today = ref.watch(todayProvider);
  final monday = today.subtract(Duration(days: today.weekday - 1));
  final from = dateKey(monday),
      to = dateKey(monday.add(const Duration(days: 6)));

  bool inWeek(String d) => d.compareTo(from) >= 0 && d.compareTo(to) <= 0;
  final done = <String, Set<String>>{};
  void mark(String d, Iterable<String> keys) =>
      done.putIfAbsent(d, () => {}).addAll(keys);

  final sessions = <String, DoneSession>{};
  for (final s
      in await (db.select(db.workoutSession)
            ..where(
              (t) =>
                  t.finishedAt.isNotNull() & t.date.isBetweenValues(from, to),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get()) {
    final n = (await (db.select(
      db.setLog,
    )..where((t) => t.sessionId.equals(s.id))).get()).length;
    final planned =
        plan.workouts[s.workoutId]?.exercises.fold<int>(
          0,
          (a, e) => a + e.sets,
        ) ??
        n;
    sessions[s.date] = (session: s, setsDone: n, setsPlanned: planned);
    mark(s.date, const ['session']);
  }
  for (final a in await db.select(db.activityLog).get()) {
    if (!inWeek(a.date)) continue;
    mark(a.date, switch (a.type) {
      'walk' => const ['walk'],
      'yoga' => const ['YOGA'],
      'mobility' => const ['MOBILITY'],
      _ => const ['activity'],
    });
  }
  final runs = await db.runs();
  for (final r in runs) {
    if (inWeek(r.date)) mark(r.date, const ['run']);
  }
  for (final t in await db.select(db.timelineLog).get()) {
    if (!inWeek(t.date) || t.state != TimelineMark.done.name) continue;
    if (t.itemKey == 'mobility') mark(t.date, const ['MOBILITY']);
    if (t.itemKey == 'session') {
      mark(t.date, const [
        'session',
        'walk',
        'run',
        'activity',
        'CORE',
        'YOGA',
      ]);
    }
  }

  return (
    week: buildWeek(plan, today, {
      for (final e in done.entries) e.key: DayLog(e.value),
    }, lightDay: ref.watch(lightDayProvider)),
    sessions: sessions,
    lastRun: runs.isEmpty ? null : runs.last,
  );
});
