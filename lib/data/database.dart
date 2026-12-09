import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../core/clock.dart';
import '../engine/personal_best.dart';
import '../engine/progression.dart';

part 'database.g.dart';

// SPEC §6. Dates are 'yyyy-MM-dd' text (plan calendar dates, no timezone).

class DailyLog extends Table {
  TextColumn get date => text()();
  RealColumn get weightKg => real().nullable()();
  IntColumn get wakingHr => integer().nullable()();
  RealColumn get sleepH => real().nullable()();
  IntColumn get steps => integer().nullable()();
  RealColumn get waterL => real().nullable()();
  IntColumn get cigarettes => integer().nullable()();
  BoolColumn get proteinHit => boolean().nullable()();
  IntColumn get kcal => integer().nullable()();
  IntColumn get energy_1_10 => integer().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get bedtime => text().nullable()(); // 'HH:mm' (07 Sleep)
  TextColumn get wakeTime => text().nullable()(); // 'HH:mm'
  @override
  Set<Column> get primaryKey => {date};
}

/// One cigarette (07 Storage). `daily_log.cigarettes` stays as the day's cached
/// total, written only through [AppDatabase.logCigarette] and friends.
class CigaretteLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()(); // plan calendar date of [at]
  DateTimeColumn get at => dateTime()();
  TextColumn get trigger =>
      text().nullable()(); // tea | meal | stress | boredom | friends | other
}

class CravingLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  DateTimeColumn get at => dateTime()();
  BoolColumn get resisted => boolean()();
  TextColumn get action => text().nullable()(); // water | squats | walk
}

/// A generated shopping list (03 Storage).
class ShoppingList extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get periodType =>
      text()(); // week | twoWeeks | month | calendarMonth
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  TextColumn get settingsSnapshot => text()(); // JSON
}

class ShoppingItem extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get listId => integer().references(ShoppingList, #id)();
  TextColumn get ingredientId => text()();
  TextColumn get section => text()(); // buyNow | topup1w | topup2w | pantry
  RealColumn get qtyNeeded => real()();
  RealColumn get qtyToBuy => real()();
  TextColumn get displayText => text()();
  BoolColumn get lowUse => boolean().withDefault(const Constant(false))();
  BoolColumn get ticked => boolean().withDefault(const Constant(false))();
}

class ShoppingHave extends Table {
  TextColumn get ingredientId => text()();
  BoolColumn get haveEnough => boolean().withDefault(const Constant(false))();
  RealColumn get qty => real().nullable()();
  TextColumn get validUntil =>
      text()(); // 'yyyy-MM-dd', end of the list's period
  @override
  Set<Column> get primaryKey => {ingredientId};
}

/// The Monday summary of plan week [week] (06); [json] is the engine's output.
class WeeklySummary extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get week => integer().unique()();
  TextColumn get json => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get dismissed => boolean().withDefault(const Constant(false))();
}

/// Today timeline ticks, skips and snoozes (04 Timeline, Decision 1).
class TimelineLog extends Table {
  TextColumn get date => text()();
  TextColumn get itemKey => text()();
  TextColumn get state => text()(); // done | skipped | snoozed
  TextColumn get reason => text().nullable()();
  DateTimeColumn get snoozeUntil => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {date, itemKey};
}

class WorkoutSession extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  TextColumn get workoutId => text()();
  IntColumn get phase => integer()();
  IntColumn get week => integer()();
  BoolColumn get isDeload => boolean().withDefault(const Constant(false))();
  BoolColumn get isLightDay => boolean().withDefault(const Constant(false))();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get energy => integer().nullable()(); // 1-5, asked on the summary
  TextColumn get endReason =>
      text().nullable()(); // SessionEndReason; null on old rows
}

/// How a workout session ended (Phase 3 03 Data).
enum SessionEndReason { completed, endedEarly, stopped, autoClosed }

/// A Today stop card dismissed for [date]; expires by date (02 Data).
class StopCardDismissal extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  TextColumn get trigger => text()();
  DateTimeColumn get at => dateTime()();
}

class SetLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer().references(WorkoutSession, #id)();
  TextColumn get exerciseId => text()();
  IntColumn get setNo => integer()();
  RealColumn get weightKg => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get seconds => integer().nullable()();
  RealColumn get rpe => real().nullable()();
  BoolColumn get isSubstitute => boolean().withDefault(const Constant(false))();
  DateTimeColumn get loggedAt =>
      dateTime().nullable()(); // wall-clock audit stamp
}

/// A personal best set by [setId] (05 "Personal bests"); [kind] is a PbKind name.
class PersonalBest extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get exerciseId => text()();
  TextColumn get date => text()();
  TextColumn get kind => text()(); // e1rm | repsAtWeight
  RealColumn get value => real()();
  IntColumn get setId => integer().nullable()();
}

class RunLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  TextColumn get type =>
      text()(); // runwalk | easy | interval | tempo | long | test
  RealColumn get distanceKm => real().nullable()();
  RealColumn get durationMin => real().nullable()();
  TextColumn get notes => text().nullable()();
}

class ActivityLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  TextColumn get type => text()(); // walk | sport | swim | yoga | mobility
  IntColumn get minutes => integer().nullable()();
}

class MealLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  TextColumn get slot => text()();
  BoolColumn get eaten => boolean().withDefault(const Constant(false))();
  TextColumn get swappedFoodIds => text().nullable()(); // JSON list
  IntColumn get kcal => integer().nullable()();
  RealColumn get proteinG => real().nullable()();
}

class SupplementLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  TextColumn get supplementId => text()();
  BoolColumn get taken => boolean().withDefault(const Constant(false))();
  TextColumn get time => text().nullable()();
}

class Measurement extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  RealColumn get waistCm => real().nullable()();
  RealColumn get hipCm => real().nullable()();
  RealColumn get chestCm => real().nullable()();
  RealColumn get armCm => real().nullable()();
  RealColumn get thighCm => real().nullable()();
  RealColumn get shoulderCm => real().nullable()();
  RealColumn get bodyfatScalePct => real().nullable()();
}

class PerformanceTest extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  IntColumn get maxPushups => integer().nullable()();
  IntColumn get maxPullups => integer().nullable()();
  IntColumn get plankS => integer().nullable()();
  RealColumn get sitReachCm => real().nullable()();
  RealColumn get fiveKMin => real().nullable()();
}

class Checkin extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  IntColumn get week => integer()();
  RealColumn get dWeight => real().nullable()();
  RealColumn get dWaist => real().nullable()();
  TextColumn get ruleFired => text().nullable()();
  TextColumn get suggestion => text().nullable()();
  BoolColumn get accepted => boolean().withDefault(const Constant(false))();
  TextColumn get reportText => text().nullable()();
}

class PhotoSummary extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  RealColumn get bfLow => real().nullable()();
  RealColumn get bfHigh => real().nullable()();
  TextColumn get apt => text().nullable()();
  TextColumn get roundedShoulders => text().nullable()();
  TextColumn get topPriority => text().nullable()();
  TextColumn get rawLine => text()();
}

class LabResult extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  TextColumn get marker => text()();
  RealColumn get value => real()();
  TextColumn get unit => text().nullable()();
}

class PlanOverride extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  TextColumn get kind => text()(); // kcal | steps
  IntColumn get delta => integer()();
  TextColumn get reason => text().nullable()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    DailyLog,
    WorkoutSession,
    SetLog,
    RunLog,
    ActivityLog,
    MealLog,
    SupplementLog,
    Measurement,
    PerformanceTest,
    Checkin,
    PhotoSummary,
    LabResult,
    PlanOverride,
    PersonalBest,
    Settings,
    CigaretteLog,
    CravingLog,
    WeeklySummary,
    ShoppingList,
    ShoppingItem,
    ShoppingHave,
    TimelineLog,
    StopCardDismissal,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'recomp'));

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(personalBest);
        await m.addColumn(workoutSession, workoutSession.energy);
        await m.addColumn(setLog, setLog.loggedAt);
      }
      if (from < 3) {
        await m.createTable(cigaretteLog);
        await m.createTable(cravingLog);
        await m.createTable(weeklySummary);
        await m.addColumn(dailyLog, dailyLog.bedtime);
        await m.addColumn(dailyLog, dailyLog.wakeTime);
        // Phase 1 daily counts become one entry each at 12:00 IST (06:30 UTC).
        await customStatement(
          'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 200) '
          'INSERT INTO cigarette_log (date, at, "trigger") '
          "SELECT d.date, CAST(strftime('%s', d.date || ' 06:30:00') AS INTEGER), NULL "
          'FROM daily_log d JOIN n ON n.i <= d.cigarettes ORDER BY d.date',
        );
      }
      if (from < 4) {
        await m.createTable(shoppingList);
        await m.createTable(shoppingItem);
        await m.createTable(shoppingHave);
      }
      if (from < 5) await m.createTable(timelineLog);
      if (from < 6) {
        await m.addColumn(workoutSession, workoutSession.endReason);
        await m.createTable(stopCardDismissal);
      }
    },
  );

  // ---- settings ----
  Future<Map<String, String>> allSettings() async => {
    for (final r in await select(settings).get()) r.key: r.value,
  };

  Future<void> putSetting(String key, String value) => into(settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  // ---- daily log ----
  Future<void> upsertDaily(String date, DailyLogCompanion c) =>
      into(dailyLog).insertOnConflictUpdate(c.copyWith(date: Value(date)));

  Stream<List<DailyLogData>> watchDailySince(String fromDate) => (select(
    dailyLog,
  )..where((t) => t.date.isBiggerOrEqualValue(fromDate))).watch();

  Stream<DailyLogData?> watchDay(String date) =>
      (select(dailyLog)..where((t) => t.date.equals(date))).watchSingleOrNull();

  /// Adds [delta] to a numeric column in one statement (fast taps never lose a
  /// count), never below 0; creates the day's row if missing.
  Future<void> addToDaily(
    String date,
    GeneratedColumn<Object> column,
    num delta,
  ) {
    final c = column.name;
    return customUpdate(
      'INSERT INTO daily_log (date, $c) VALUES (?, max(0, ?)) '
      'ON CONFLICT(date) DO UPDATE SET $c = max(0, coalesce($c, 0) + ?)',
      variables: [
        Variable.withString(date),
        Variable.withReal(delta.toDouble()),
        Variable.withReal(delta.toDouble()),
      ],
      updates: {dailyLog},
    );
  }

  /// Latest date up to [upTo] with at least one cigarette.
  Stream<String?> watchLastSmokeDate(String upTo) {
    final last = dailyLog.date.max();
    return (selectOnly(dailyLog)
          ..addColumns([last])
          ..where(
            dailyLog.cigarettes.isBiggerThanValue(0) &
                dailyLog.date.isSmallerOrEqualValue(upTo),
          ))
        .map((r) => r.read(last))
        .watchSingle();
  }

  // ---- cigarettes and cravings (07) ----
  /// Logs one cigarette and bumps the day's cached total. Returns the entry id
  /// (for [setCigaretteTrigger], asked after the tap).
  Future<int> logCigarette(String date, DateTime at, {String? trigger}) =>
      transaction(() async {
        final id = await into(cigaretteLog).insert(
          CigaretteLogCompanion.insert(
            date: date,
            at: at,
            trigger: Value(trigger),
          ),
        );
        await addToDaily(date, dailyLog.cigarettes, 1);
        return id;
      });

  Future<void> setCigaretteTrigger(int id, String? trigger) =>
      (update(cigaretteLog)..where((t) => t.id.equals(id))).write(
        CigaretteLogCompanion(trigger: Value(trigger)),
      );

  /// Removes the day's newest cigarette, if any.
  Future<void> undoCigarette(String date) => transaction(() async {
    final last =
        await (select(cigaretteLog)
              ..where((t) => t.date.equals(date))
              ..orderBy([(t) => OrderingTerm.desc(t.id)])
              ..limit(1))
            .getSingleOrNull();
    if (last == null) return;
    await (delete(cigaretteLog)..where((t) => t.id.equals(last.id))).go();
    await addToDaily(date, dailyLog.cigarettes, -1);
  });

  /// Sets the day's total to [count] (daily-log form): adds entries at 12:00
  /// IST with no trigger, or removes the newest ones. Null clears the day.
  Future<void> setCigarettes(String date, int? count) => transaction(() async {
    final have =
        await (select(cigaretteLog)
              ..where((t) => t.date.equals(date))
              ..orderBy([(t) => OrderingTerm.desc(t.id)]))
            .get();
    final want = count ?? 0;
    if (have.length > want) {
      await (delete(cigaretteLog)..where(
            (t) => t.id.isIn(have.take(have.length - want).map((e) => e.id)),
          ))
          .go();
    }
    final noon = parseDate(date).add(const Duration(hours: 6, minutes: 30));
    for (var i = have.length; i < want; i++) {
      await into(cigaretteLog)
          .insert(CigaretteLogCompanion.insert(date: date, at: noon));
    }
    await upsertDaily(date, DailyLogCompanion(cigarettes: Value(count)));
  });

  /// Cigarettes with `from <= date <= to`, oldest first.
  Stream<List<CigaretteLogData>> watchCigarettesBetween(
    String from,
    String to,
  ) =>
      (select(cigaretteLog)
            ..where((t) => t.date.isBetweenValues(from, to))
            ..orderBy([(t) => OrderingTerm.asc(t.at)]))
          .watch();

  Future<int> logCraving(
    String date,
    DateTime at, {
    required bool resisted,
    String? action,
  }) => into(cravingLog).insert(
    CravingLogCompanion.insert(
      date: date,
      at: at,
      resisted: resisted,
      action: Value(action),
    ),
  );

  Stream<List<CravingLogData>> watchCravingsBetween(String from, String to) =>
      (select(cravingLog)
            ..where((t) => t.date.isBetweenValues(from, to))
            ..orderBy([(t) => OrderingTerm.asc(t.at)]))
          .watch();

  // ---- weekly summary (06) ----
  /// Stores the summary of plan week [week]; regenerating replaces it and
  /// keeps its dismissed flag.
  Future<void> putWeeklySummary(int week, String json, DateTime createdAt) =>
      into(weeklySummary).insert(
        WeeklySummaryCompanion.insert(
          week: week,
          json: json,
          createdAt: createdAt,
        ),
        onConflict: DoUpdate(
          (_) => WeeklySummaryCompanion(json: Value(json)),
          target: [weeklySummary.week],
        ),
      );

  /// Newest week first.
  Stream<List<WeeklySummaryData>> watchWeeklySummaries() => (select(
    weeklySummary,
  )..orderBy([(t) => OrderingTerm.desc(t.week)])).watch();

  Future<void> dismissWeeklySummary(int week) =>
      (update(weeklySummary)..where((t) => t.week.equals(week))).write(
        const WeeklySummaryCompanion(dismissed: Value(true)),
      );

  // ---- meals and supplements: one row per date + slot / supplement ----
  Stream<List<MealLogData>> watchMeals(String date) =>
      (select(mealLog)..where((t) => t.date.equals(date))).watch();

  Future<void> putMeal(String date, String slot, MealLogCompanion c) =>
      transaction(() async {
        final n = await (update(
          mealLog,
        )..where((t) => t.date.equals(date) & t.slot.equals(slot))).write(c);
        if (n == 0) {
          await into(mealLog)
              .insert(c.copyWith(date: Value(date), slot: Value(slot)));
        }
      });

  Stream<List<SupplementLogData>> watchSupplements(String date) =>
      (select(supplementLog)..where((t) => t.date.equals(date))).watch();

  Future<void> putSupplement(
    String date,
    String id, {
    required bool taken,
    String? time,
  }) => transaction(() async {
    final c = SupplementLogCompanion(taken: Value(taken), time: Value(time));
    final n = await (update(
      supplementLog,
    )..where((t) => t.date.equals(date) & t.supplementId.equals(id))).write(c);
    if (n == 0) {
      await into(supplementLog)
          .insert(c.copyWith(date: Value(date), supplementId: Value(id)));
    }
  });

  // ---- workouts ----
  Stream<WorkoutSessionData?> watchOpenSession(String date, String workoutId) =>
      (select(workoutSession)
            ..where((t) => t.date.equals(date) & t.workoutId.equals(workoutId))
            ..orderBy([(t) => OrderingTerm.desc(t.id)])
            ..limit(1))
          .watchSingleOrNull();

  Future<int> startSession(WorkoutSessionCompanion c) =>
      into(workoutSession).insert(c);

  Future<void> finishSession(int id, DateTime at, {SessionEndReason? reason}) =>
      (update(workoutSession)..where((t) => t.id.equals(id))).write(
        WorkoutSessionCompanion(
          finishedAt: Value(at),
          endReason: reason == null ? const Value.absent() : Value(reason.name),
        ),
      );

  /// Sets or corrects why a session ended (summary "Done", stop card).
  Future<void> setSessionEndReason(int id, SessionEndReason reason) =>
      (update(workoutSession)..where((t) => t.id.equals(id))).write(
        WorkoutSessionCompanion(endReason: Value(reason.name)),
      );

  /// The summary's optional note and 1-5 energy rating.
  Future<void> setSessionReview(int id, {String? notes, int? energy}) =>
      (update(workoutSession)..where((t) => t.id.equals(id))).write(
        WorkoutSessionCompanion(
          notes: Value(notes == null || notes.isEmpty ? null : notes),
          energy: Value(energy),
        ),
      );

  /// Unfinished sessions, newest first (resume prompt).
  Stream<List<WorkoutSessionData>> watchUnfinishedSessions() =>
      (select(workoutSession)
            ..where((t) => t.finishedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.id)]))
          .watch();

  /// Closes sessions with no activity for [after]: finished at their last set
  /// (or their start if none). Returns how many were closed.
  Future<int> closeStaleSessions(
    DateTime now, {
    Duration after = const Duration(hours: 4),
  }) async {
    var closed = 0;
    for (final s in await (select(
      workoutSession,
    )..where((t) => t.finishedAt.isNull())).get()) {
      final last =
          await (selectOnly(setLog)
                ..addColumns([setLog.loggedAt.max()])
                ..where(setLog.sessionId.equals(s.id)))
              .map((r) => r.read(setLog.loggedAt.max()))
              .getSingle();
      final active = last != null && last.isAfter(s.startedAt)
          ? last
          : s.startedAt;
      if (now.difference(active) > after) {
        await finishSession(s.id, active, reason: SessionEndReason.autoClosed);
        closed++;
      }
    }
    return closed;
  }

  Stream<List<SetLogData>> watchSets(int sessionId) =>
      (select(setLog)
            ..where((t) => t.sessionId.equals(sessionId))
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .watch();

  Future<int> addSet(SetLogCompanion c) => into(setLog).insert(c);

  /// Stores the personal bests that set [setId] made.
  Future<void> addPbs(
    int setId,
    String exerciseId,
    String date,
    List<Pb> pbs,
  ) async {
    for (final p in pbs) {
      await into(personalBest).insert(
        PersonalBestCompanion.insert(
          exerciseId: exerciseId,
          date: date,
          kind: p.kind.name,
          value: p.value,
          setId: Value(setId),
        ),
      );
    }
  }

  Future<void> deleteSet(int id) async {
    await (delete(personalBest)..where((t) => t.setId.equals(id))).go();
    await (delete(setLog)..where((t) => t.id.equals(id))).go();
  }

  /// Personal bests set in [sessionId], by set id.
  Stream<List<PersonalBestData>> watchSessionPbs(int sessionId) =>
      (select(personalBest)..where(
            (t) => t.setId.isInQuery(
              selectOnly(setLog)
                ..addColumns([setLog.id])
                ..where(setLog.sessionId.equals(sessionId)),
            ),
          ))
          .watch();

  /// Past sessions of [exerciseId], newest first, at most [limit]. [unit] picks
  /// reps vs seconds as the amount. The open session [excludeSessionId] is skipped.
  Future<List<List<LoggedSet>>> exerciseHistory(
    String exerciseId, {
    required bool seconds,
    int? excludeSessionId,
    int limit = 3,
  }) async {
    final q =
        select(setLog).join([
            innerJoin(
              workoutSession,
              workoutSession.id.equalsExp(setLog.sessionId),
            ),
          ])
          ..where(
            setLog.exerciseId.equals(exerciseId) &
                workoutSession.id.equals(excludeSessionId ?? -1).not(),
          )
          ..orderBy([
            OrderingTerm.desc(workoutSession.startedAt),
            OrderingTerm.asc(setLog.setNo),
          ]);
    final bySession = <int, List<LoggedSet>>{};
    for (final row in await q.get()) {
      final s = row.readTable(setLog);
      final amount = (seconds ? s.seconds : s.reps) ?? 0;
      (bySession[s.sessionId] ??= []).add(
        LoggedSet(s.weightKg ?? 0, amount, s.rpe),
      );
    }
    return bySession.values.take(limit).toList();
  }

  /// Deactivates every accepted adjustment (rows stay for history and export). Returns how many changed.
  Future<int> clearPlanOverrides() =>
      (update(planOverride)..where((t) => t.active.equals(true))).write(
        const PlanOverrideCompanion(active: Value(false)),
      );

  // ---- export (SPEC §11) ----
  /// Every table's rows as stored (SQL column names; bools 0/1, timestamps unix seconds).
  Future<Map<String, List<Map<String, Object?>>>> exportAll() async => {
    for (final t in allTables)
      t.actualTableName: [
        for (final r in await customSelect(
          'SELECT * FROM "${t.actualTableName}"',
        ).get())
          r.data,
      ],
  };
}

/// RFC 4180 CSV of [rows] with a header from [columns].
String toCsv(List<String> columns, List<Map<String, Object?>> rows) {
  String cell(Object? v) {
    final s = v?.toString() ?? '';
    return s.contains(RegExp('[",\r\n]')) ? '"${s.replaceAll('"', '""')}"' : s;
  }

  return [
    columns,
    for (final r in rows) [for (final c in columns) r[c]],
  ].map((row) => row.map(cell).join(',')).join('\r\n');
}

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
