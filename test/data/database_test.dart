import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/data/debug_seed.dart';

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
    await db.upsertDaily(
      '2026-12-07',
      const DailyLogCompanion(sleepH: Value(7)),
    );
    await db.upsertDaily(
      '2026-12-07',
      const DailyLogCompanion(sleepH: Value(5.5), wakingHr: Value(60)),
    );
    final rows = await db.watchDailySince('2026-12-01').first;
    expect(rows.single.sleepH, 5.5);
    expect(rows.single.wakingHr, 60);
  });

  test('addToDaily creates the row, adds, and never goes below 0', () async {
    await db.addToDaily('2026-12-07', db.dailyLog.cigarettes, 1);
    await db.addToDaily('2026-12-07', db.dailyLog.cigarettes, 1);
    await db.addToDaily('2026-12-07', db.dailyLog.waterL, 0.25);
    expect((await db.watchDay('2026-12-07').first)!.cigarettes, 2);
    await db.addToDaily('2026-12-07', db.dailyLog.cigarettes, -5);
    final row = (await db.watchDay('2026-12-07').first)!;
    expect((row.cigarettes, row.waterL), (0, 0.25));
  });

  test('last smoke date ignores zero days and future days', () async {
    expect(await db.watchLastSmokeDate('2026-12-10').first, isNull);
    await db.upsertDaily(
      '2026-12-07',
      const DailyLogCompanion(cigarettes: Value(3)),
    );
    await db.upsertDaily(
      '2026-12-08',
      const DailyLogCompanion(cigarettes: Value(0)),
    );
    await db.upsertDaily(
      '2026-12-11',
      const DailyLogCompanion(cigarettes: Value(1)),
    );
    expect(await db.watchLastSmokeDate('2026-12-10').first, '2026-12-07');
  });

  test('putMeal and putSupplement keep one row per date and key', () async {
    await db.putMeal(
      '2026-12-07',
      'lunch',
      const MealLogCompanion(eaten: Value(true)),
    );
    await db.putMeal(
      '2026-12-07',
      'lunch',
      const MealLogCompanion(swappedFoodIds: Value('["banana"]')),
    );
    final meal = (await db.watchMeals('2026-12-07').first).single;
    expect((meal.eaten, meal.swappedFoodIds), (true, '["banana"]'));

    await db.putSupplement(
      '2026-12-07',
      'creatine',
      taken: true,
      time: '08:00',
    );
    await db.putSupplement('2026-12-07', 'creatine', taken: false);
    expect(
      (await db.watchSupplements('2026-12-07').first).single.taken,
      isFalse,
    );
  });

  test('exerciseHistory: newest first, skips the open session, picks reps or seconds', () async {
    Future<int> session(String date, List<(int, int)> repsAndSecs) async {
      final id = await db.startSession(
        WorkoutSessionCompanion.insert(
          date: date,
          workoutId: 'W',
          phase: 1,
          week: 1,
          startedAt: DateTime.parse('${date}T07:00:00Z'),
        ),
      );
      for (final (i, r) in repsAndSecs.indexed) {
        await db.addSet(
          SetLogCompanion.insert(
            sessionId: id,
            exerciseId: 'squat',
            setNo: i + 1,
            weightKg: const Value(100),
            reps: Value(r.$1),
            seconds: Value(r.$2),
          ),
        );
      }
      return id;
    }

    await session('2026-12-01', [(8, 30)]);
    await session('2026-12-03', [(9, 31), (7, 29)]);
    final open = await session('2026-12-05', [(10, 32)]);

    final reps = await db.exerciseHistory(
      'squat',
      seconds: false,
      excludeSessionId: open,
    );
    expect(reps.map((s) => s.map((x) => x.amount).toList()), [
      [9, 7],
      [8],
    ]);
    final secs = await db.exerciseHistory('squat', seconds: true, limit: 1);
    expect(secs.single.map((x) => x.amount), [32]);
  });

  test('exportAll covers every table with SQL column names', () async {
    await db.putSetting('cable_step', '5');
    await db.upsertDaily(
      '2026-12-07',
      const DailyLogCompanion(sleepH: Value(7)),
    );
    final all = await db.exportAll();
    expect(
      all.keys,
      containsAll([
        'daily_log',
        'set_log',
        'run_log',
        'settings',
        'plan_override',
      ]),
    );
    expect(all.length, db.allTables.length);
    expect(all['daily_log']!.single['sleep_h'], 7);
    expect(all['settings']!.single, {'key': 'cable_step', 'value': '5'});
  });

  test('toCsv quotes commas, quotes and newlines; nulls are empty', () {
    expect(
      toCsv(
        ['a', 'b'],
        [
          {'a': 'x,y', 'b': null},
          {'a': 'say "hi"', 'b': 'l1\nl2'},
        ],
      ),
      'a,b\r\n"x,y",\r\n"say ""hi""","l1\nl2"',
    );
  });

  test('clearPlanOverrides deactivates active rows and keeps them', () async {
    for (final (kind, active) in [
      ('kcal', true),
      ('steps', true),
      ('kcal', false),
    ]) {
      await db
          .into(db.planOverride)
          .insert(
            PlanOverrideCompanion.insert(
              date: '2026-12-20',
              kind: kind,
              delta: -100,
              active: Value(active),
            ),
          );
    }
    expect(await db.clearPlanOverrides(), 2);
    final rows = await db.select(db.planOverride).get();
    expect(rows, hasLength(3));
    expect(rows.any((r) => r.active), isFalse);
    expect(await db.clearPlanOverrides(), 0);
  });

  test('seedDebugData fills 28 days, enough weigh-ins for a check-in, and re-seeding does not duplicate', () async {
    final today = DateTime.utc(2027, 1, 4);
    await seedDebugData(db, today);
    await seedDebugData(db, today);
    final daily = await db.select(db.dailyLog).get();
    expect(daily, hasLength(28));
    expect(
      daily.map((d) => d.date).reduce((a, b) => a.compareTo(b) < 0 ? a : b),
      '2026-12-07',
    );
    expect(
      daily.map((d) => d.date).reduce((a, b) => a.compareTo(b) > 0 ? a : b),
      '2027-01-03',
    );
    expect(daily.every((d) => d.weightKg != null), isTrue);
    expect(
      await db.select(db.workoutSession).get(),
      hasLength(10),
    ); // days 0,3,..,27
    expect(await db.select(db.setLog).get(), hasLength(30));
    expect(await db.select(db.measurement).get(), hasLength(2));
  });
}
