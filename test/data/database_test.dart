import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/data/database.dart';

void main() {
  late AppDatabase db;
  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() => db.close());

  test('settings round-trip', () async {
    await db.putSetting('cable_step', '5');
    await db.putSetting('cable_step', '2.5');
    expect(await db.allSettings(), {'cable_step': '2.5'});
  });

  test('daily log upsert merges by date', () async {
    await db.upsertDaily('2026-12-07', const DailyLogCompanion(sleepH: Value(7)));
    await db.upsertDaily('2026-12-07', const DailyLogCompanion(sleepH: Value(5.5), wakingHr: Value(60)));
    final rows = await db.watchDailySince('2026-12-01').first;
    expect(rows.single.sleepH, 5.5);
    expect(rows.single.wakingHr, 60);
  });

  test('exerciseHistory: newest first, skips the open session, picks reps or seconds', () async {
    Future<int> session(String date, List<(int, int)> repsAndSecs) async {
      final id = await db.startSession(WorkoutSessionCompanion.insert(
        date: date,
        workoutId: 'W',
        phase: 1,
        week: 1,
        startedAt: DateTime.parse('${date}T07:00:00Z'),
      ));
      for (final (i, r) in repsAndSecs.indexed) {
        await db.addSet(SetLogCompanion.insert(
          sessionId: id,
          exerciseId: 'squat',
          setNo: i + 1,
          weightKg: const Value(100),
          reps: Value(r.$1),
          seconds: Value(r.$2),
        ));
      }
      return id;
    }

    await session('2026-12-01', [(8, 30)]);
    await session('2026-12-03', [(9, 31), (7, 29)]);
    final open = await session('2026-12-05', [(10, 32)]);

    final reps = await db.exerciseHistory('squat', seconds: false, excludeSessionId: open);
    expect(reps.map((s) => s.map((x) => x.amount).toList()), [
      [9, 7],
      [8],
    ]);
    final secs = await db.exerciseHistory('squat', seconds: true, limit: 1);
    expect(secs.single.map((x) => x.amount), [32]);
  });
}
