import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/data/debug_seed.dart';
import 'package:recomp_tracker/data/timeline_queries.dart';
import 'package:recomp_tracker/engine/personal_best.dart';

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

  test(
    'v1 → v2 migration keeps sessions and sets, adds the new columns',
    () async {
      final old = AppDatabase(
        NativeDatabase.memory(
          setup: (raw) {
            raw.execute(
              'CREATE TABLE workout_session (id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'date TEXT NOT NULL, workout_id TEXT NOT NULL, phase INTEGER NOT NULL, '
              'week INTEGER NOT NULL, is_deload INTEGER NOT NULL DEFAULT 0, '
              'is_light_day INTEGER NOT NULL DEFAULT 0, started_at INTEGER NOT NULL, '
              'finished_at INTEGER, notes TEXT)',
            );
            raw.execute(
              'CREATE TABLE set_log (id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'session_id INTEGER NOT NULL, exercise_id TEXT NOT NULL, set_no INTEGER NOT NULL, '
              'weight_kg REAL, reps INTEGER, seconds INTEGER, rpe REAL, '
              'is_substitute INTEGER NOT NULL DEFAULT 0)',
            );
            raw.execute(
              // later migrations touch it
              'CREATE TABLE daily_log (date TEXT NOT NULL PRIMARY KEY, weight_kg REAL, '
              'waking_hr INTEGER, sleep_h REAL, steps INTEGER, water_l REAL, '
              'cigarettes INTEGER, protein_hit INTEGER, kcal INTEGER, '
              'energy_1_10 INTEGER, notes TEXT)',
            );
            raw.execute(
              "INSERT INTO workout_session VALUES (1,'2026-12-07','P1_FBA',1,1,0,0,1796000000,NULL,'hi')",
            );
            raw.execute(
              "INSERT INTO set_log VALUES (1,1,'squat',1,60,8,NULL,8,0)",
            );
            raw.execute('PRAGMA user_version = 1');
          },
        ),
      );
      final s = (await old.select(old.workoutSession).get()).single;
      expect([s.notes, s.energy], ['hi', null]);
      final set = (await old.select(old.setLog).get()).single;
      expect([set.weightKg, set.reps, set.loggedAt], [60, 8, null]);
      expect(await old.select(old.personalBest).get(), isEmpty); // table exists
      await old.close();
    },
  );

  test('v2 → v3 migration turns daily cigarette counts into entries at 12:00, totals unchanged', () async {
    final old = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(
            'CREATE TABLE workout_session (id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, workout_id TEXT NOT NULL, phase INTEGER NOT NULL, week INTEGER NOT NULL, is_deload INTEGER NOT NULL DEFAULT 0, is_light_day INTEGER NOT NULL DEFAULT 0, started_at INTEGER NOT NULL, finished_at INTEGER, notes TEXT, energy INTEGER)',
          ); // v5 shape for the v6 step
          raw.execute(
            'CREATE TABLE daily_log (date TEXT NOT NULL PRIMARY KEY, weight_kg REAL, '
            'waking_hr INTEGER, sleep_h REAL, steps INTEGER, water_l REAL, '
            'cigarettes INTEGER, protein_hit INTEGER, kcal INTEGER, '
            'energy_1_10 INTEGER, notes TEXT)',
          );
          raw.execute(
            "INSERT INTO daily_log (date, cigarettes) VALUES "
            "('2026-12-07', 9), ('2026-12-08', 0), ('2026-12-09', NULL), ('2026-12-10', 3)",
          );
          raw.execute('PRAGMA user_version = 2');
        },
      ),
    );
    final logs = await old
        .watchCigarettesBetween('2026-12-01', '2026-12-31')
        .first;
    final perDay = <String, int>{};
    for (final l in logs) {
      perDay[l.date] = (perDay[l.date] ?? 0) + 1;
    }
    expect(perDay, {'2026-12-07': 9, '2026-12-10': 3});
    expect(logs.every((l) => l.trigger == null), isTrue);
    expect(
      logs.first.at.toUtc(),
      DateTime.utc(2026, 12, 7, 6, 30),
    ); // 12:00 IST
    final days = await old.select(old.dailyLog).get();
    expect(
      {for (final d in days) d.date: d.cigarettes},
      {'2026-12-07': 9, '2026-12-08': 0, '2026-12-09': null, '2026-12-10': 3},
    );
    expect([days.first.bedtime, days.first.wakeTime], [null, null]);
    expect(await old.watchWeeklySummaries().first, isEmpty);
    await old.close();
  });

  test('v3 → v4 migration adds the shopping tables and keeps data', () async {
    final old = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(
            'CREATE TABLE workout_session (id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, workout_id TEXT NOT NULL, phase INTEGER NOT NULL, week INTEGER NOT NULL, is_deload INTEGER NOT NULL DEFAULT 0, is_light_day INTEGER NOT NULL DEFAULT 0, started_at INTEGER NOT NULL, finished_at INTEGER, notes TEXT, energy INTEGER)',
          ); // v5 shape for the v6 step
          raw.execute(
            'CREATE TABLE settings (key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL)',
          );
          raw.execute("INSERT INTO settings VALUES ('a', '1')");
          raw.execute('PRAGMA user_version = 3');
        },
      ),
    );
    expect(await old.allSettings(), {'a': '1'});
    final id = await old
        .into(old.shoppingList)
        .insert(
          ShoppingListCompanion.insert(
            createdAt: DateTime.utc(2026, 12, 13),
            periodType: 'week',
            startDate: '2026-12-13',
            endDate: '2026-12-19',
            settingsSnapshot: '{}',
          ),
        );
    await old
        .into(old.shoppingItem)
        .insert(
          ShoppingItemCompanion.insert(
            listId: id,
            ingredientId: 'onion',
            section: 'buyNow',
            qtyNeeded: 1220,
            qtyToBuy: 1250,
            displayText: '1.25 kg loose',
          ),
        );
    await old
        .into(old.shoppingHave)
        .insert(
          ShoppingHaveCompanion.insert(
            ingredientId: 'salt',
            validUntil: '2026-12-19',
          ),
        );
    final item = (await old.select(old.shoppingItem).get()).single;
    expect([item.ticked, item.lowUse], [false, false]);
    expect((await old.select(old.shoppingHave).get()).single.haveEnough, false);
    await old.close();
  });

  test('v4 → v5 migration adds timeline_log and keeps data', () async {
    final old = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(
            'CREATE TABLE workout_session (id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, workout_id TEXT NOT NULL, phase INTEGER NOT NULL, week INTEGER NOT NULL, is_deload INTEGER NOT NULL DEFAULT 0, is_light_day INTEGER NOT NULL DEFAULT 0, started_at INTEGER NOT NULL, finished_at INTEGER, notes TEXT, energy INTEGER)',
          ); // v5 shape for the v6 step
          raw.execute(
            'CREATE TABLE settings (key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL)',
          );
          raw.execute("INSERT INTO settings VALUES ('a', '1')");
          raw.execute('PRAGMA user_version = 4');
        },
      ),
    );
    expect(await old.allSettings(), {'a': '1'});
    const d = '2026-12-07';
    final until = DateTime.utc(2026, 12, 7, 9);
    await old.markTimeline(d, 'meal:bf', TimelineMark.done);
    await old.markTimeline(d, 'session', TimelineMark.skipped, reason: 'sick');
    await old.markTimeline(
      d,
      'walk:14:00',
      TimelineMark.snoozed,
      snoozeUntil: until,
    );
    await old.markTimeline(d, 'meal:bf', TimelineMark.skipped); // upsert
    await old.markTimeline('2026-12-09', 'session', TimelineMark.skipped);
    final rows = {for (final r in await old.timelineFor(d)) r.itemKey: r};
    expect(rows.keys.toSet(), {'meal:bf', 'session', 'walk:14:00'});
    expect(rows['meal:bf']!.state, 'skipped');
    expect(rows['session']!.reason, 'sick');
    expect(rows['walk:14:00']!.snoozeUntil!.isAtSameMomentAs(until), isTrue);
    final skips = await old.skipsBetween(d, '2026-12-08');
    expect(skips.map((r) => r.itemKey).toSet(), {'meal:bf', 'session'});
    await old.clearTimeline(d, 'meal:bf');
    expect(await old.timelineFor(d), hasLength(2));
    await old.close();
  });

  test('logCigarette / undo / setCigarettes keep the log and the daily total in step', () async {
    const d = '2026-12-07';
    Future<(int, int?)> state() async => (
      (await db.watchCigarettesBetween(d, d).first).length,
      (await db.watchDay(d).first)?.cigarettes,
    );
    final id = await db.logCigarette(d, DateTime.utc(2026, 12, 7, 3));
    await db.logCigarette(d, DateTime.utc(2026, 12, 7, 4));
    await db.setCigaretteTrigger(id, 'tea');
    expect(await state(), (2, 2));
    expect((await db.watchCigarettesBetween(d, d).first).first.trigger, 'tea');
    await db.undoCigarette(d);
    expect(await state(), (1, 1));
    await db.setCigarettes(d, 4);
    expect(await state(), (4, 4));
    await db.setCigarettes(d, 0);
    expect(await state(), (0, 0));
    await db.undoCigarette(d); // nothing to undo
    expect(await state(), (0, 0));
  });

  test(
    'weekly summary: one row per week, regenerate keeps dismissed',
    () async {
      final t = DateTime.utc(2026, 12, 14);
      await db.putWeeklySummary(1, '{"a":1}', t);
      await db.dismissWeeklySummary(1);
      await db.putWeeklySummary(1, '{"a":2}', t);
      await db.putWeeklySummary(2, '{}', t);
      final rows = await db.watchWeeklySummaries().first;
      expect(rows.map((r) => (r.week, r.json, r.dismissed)), [
        (2, '{}', false),
        (1, '{"a":2}', true),
      ]);
    },
  );

  test('cravings are stored by date', () async {
    await db.logCraving(
      '2026-12-07',
      DateTime.utc(2026, 12, 7, 5),
      resisted: true,
      action: 'water',
    );
    await db.logCraving(
      '2026-12-08',
      DateTime.utc(2026, 12, 8, 5),
      resisted: false,
    );
    final c = await db.watchCravingsBetween('2026-12-07', '2026-12-07').first;
    expect(c.map((e) => (e.resisted, e.action)), [(true, 'water')]);
  });

  test(
    'personal bests are stored with their set and removed with it',
    () async {
      final id = await db.startSession(
        WorkoutSessionCompanion.insert(
          date: '2026-12-07',
          workoutId: 'W',
          phase: 1,
          week: 1,
          startedAt: DateTime.utc(2026, 12, 7, 1),
        ),
      );
      final setId = await db.addSet(
        SetLogCompanion.insert(sessionId: id, exerciseId: 'bench', setNo: 1),
      );
      await db.addPbs(setId, 'bench', '2026-12-07', const [
        Pb(PbKind.e1rm, 80),
        Pb(PbKind.repsAtWeight, 9),
      ]);
      final pbs = await db.watchSessionPbs(id).first;
      expect(pbs.map((p) => (p.kind, p.value, p.setId, p.date)), [
        ('e1rm', 80.0, setId, '2026-12-07'),
        ('repsAtWeight', 9.0, setId, '2026-12-07'),
      ]);
      await db.deleteSet(setId);
      expect(await db.watchSessionPbs(id).first, isEmpty);
    },
  );

  test('closeStaleSessions closes at the last set after 4 h idle, leaves fresh ones', () async {
    Future<int> open(DateTime start) => db.startSession(
      WorkoutSessionCompanion.insert(
        date: '2026-12-07',
        workoutId: 'W',
        phase: 1,
        week: 1,
        startedAt: start,
      ),
    );
    final t0 = DateTime.utc(2026, 12, 7, 1);
    final stale = await open(t0);
    await db.addSet(
      SetLogCompanion.insert(
        sessionId: stale,
        exerciseId: 'a',
        setNo: 1,
        loggedAt: Value(t0.add(const Duration(minutes: 30))),
      ),
    );
    final fresh = await open(t0.add(const Duration(hours: 4)));
    final now = t0.add(
      const Duration(hours: 5),
    ); // 4.5 h after the stale session's last set
    expect(await db.closeStaleSessions(now), 1);
    final rows = {
      for (final r in await db.select(db.workoutSession).get()) r.id: r,
    };
    expect(
      rows[stale]!.finishedAt!.isAtSameMomentAs(
        t0.add(const Duration(minutes: 30)),
      ),
      isTrue,
    );
    expect(rows[fresh]!.finishedAt, isNull);
  });
}
