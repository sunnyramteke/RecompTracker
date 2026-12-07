import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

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
  @override
  Set<Column> get primaryKey => {date};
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
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'recomp'));

  @override
  int get schemaVersion => 1;

  // Migration stub: add `onUpgrade` steps here when schemaVersion goes up.
  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (m) => m.createAll());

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

  // ---- meals and supplements: one row per date + slot / supplement ----
  Stream<List<MealLogData>> watchMeals(String date) =>
      (select(mealLog)..where((t) => t.date.equals(date))).watch();

  Future<void> putMeal(String date, String slot, MealLogCompanion c) =>
      transaction(() async {
        final n = await (update(
          mealLog,
        )..where((t) => t.date.equals(date) & t.slot.equals(slot))).write(c);
        if (n == 0)
          await into(mealLog)
              .insert(c.copyWith(date: Value(date), slot: Value(slot)));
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
    if (n == 0)
      await into(supplementLog)
          .insert(c.copyWith(date: Value(date), supplementId: Value(id)));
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

  Future<void> finishSession(int id, DateTime at) =>
      (update(workoutSession)..where((t) => t.id.equals(id))).write(
        WorkoutSessionCompanion(finishedAt: Value(at)),
      );

  Stream<List<SetLogData>> watchSets(int sessionId) =>
      (select(setLog)
            ..where((t) => t.sessionId.equals(sessionId))
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .watch();

  Future<void> addSet(SetLogCompanion c) => into(setLog).insert(c);

  Future<void> deleteSet(int id) =>
      (delete(setLog)..where((t) => t.id.equals(id))).go();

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
