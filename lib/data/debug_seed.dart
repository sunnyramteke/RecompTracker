import 'package:drift/drift.dart' show Value;

import 'database.dart';

/// `workout_session.workout_id` of seeded sessions, so a re-seed can replace them.
const seededWorkoutId = 'debug_seed';

/// Debug only: [days] days of plausible logs ending the day before [today]
/// (weight drifting down, waking HR, sleep, steps, a waist reading at each end (replacing measurements on those two dates),
/// a lower-body session every 3rd day). Re-running replaces earlier seeded data
/// and overwrites the daily logs of those dates.
Future<void> seedDebugData(AppDatabase db, DateTime today, {int days = 28, int phase = 1, int week = 1}) =>
    db.transaction(() async {
      final old = await (db.select(db.workoutSession)..where((t) => t.workoutId.equals(seededWorkoutId))).get();
      for (final s in old) {
        await (db.delete(db.setLog)..where((t) => t.sessionId.equals(s.id))).go();
      }
      await (db.delete(db.workoutSession)..where((t) => t.workoutId.equals(seededWorkoutId))).go();

      for (var i = days; i >= 1; i--) {
        final d = today.subtract(Duration(days: i));
        final key = dateKey(d);
        final n = days - i; // 0 = oldest
        await db.upsertDaily(
          key,
          DailyLogCompanion(
            // 66.0 -> ~65.2 over 28 days with a deterministic +-0.2 wobble.
            weightKg: Value(double.parse((66 - 0.03 * n + (n % 3 - 1) * 0.2).toStringAsFixed(1))),
            wakingHr: Value(58 + n % 3),
            sleepH: Value(6.5 + (n % 4) * 0.4),
            steps: Value(6000 + (n % 5) * 600),
            waterL: Value(2.4 + (n % 3) * 0.3),
            cigarettes: Value(9 - n ~/ 10),
            proteinHit: Value(n % 7 != 0),
          ),
        );
        if (n % 3 == 0) {
          final id = await db.startSession(WorkoutSessionCompanion.insert(
            date: key,
            workoutId: seededWorkoutId,
            phase: phase,
            week: week,
            startedAt: DateTime(d.year, d.month, d.day, 6, 30),
            finishedAt: Value(DateTime(d.year, d.month, d.day, 7, 20)),
          ));
          for (var set = 1; set <= 3; set++) {
            await db.addSet(SetLogCompanion.insert(
              sessionId: id,
              exerciseId: 'goblet_squat',
              setNo: set,
              weightKg: Value(16.0 + (n ~/ 9) * 2),
              reps: const Value(10),
              rpe: const Value(8),
            ));
          }
        }
      }

      for (final (i, waist) in [(days, 88.0), (1, 87.0)]) {
        final date = dateKey(today.subtract(Duration(days: i)));
        await (db.delete(db.measurement)..where((t) => t.date.equals(date))).go();
        await db.into(db.measurement).insert(MeasurementCompanion.insert(date: date, waistCm: Value(waist)));
      }
    });
