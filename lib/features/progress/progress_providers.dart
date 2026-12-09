import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../data/progress_queries.dart';
import '../../data/timeline_queries.dart';
import '../../engine/checkin.dart';
import '../../engine/milestone_status.dart' hide MilestoneStatus;
import '../../engine/progress_tiles.dart';
import '../../engine/nutrition.dart';
import '../../engine/plan_clock.dart';
import '../../engine/schedule_resolver.dart';
import '../../engine/streaks.dart';
import '../../engine/weekly_summary.dart';
import '../../plan/plan.dart';

// Hand-written providers (no codegen), like lib/app/db_providers.dart.

/// Everything Progress reads, loaded once per change of the daily/set streams.
class ProgressData {
  ProgressData({
    required List<DailyLogData> daily,
    required this.measurements,
    required this.tests,
    required this.sets,
    required this.trained,
    required this.pbs,
    required this.photos,
    required this.runs,
    this.skipReasons = const {},
  }) : daily = [...daily]..sort((a, b) => a.date.compareTo(b.date));

  final List<DailyLogData> daily; // oldest first
  final List<MeasurementData> measurements;
  final List<PerformanceTestData> tests;
  final List<SetPoint> sets;
  final Set<String> trained;
  final List<PersonalBestData> pbs;
  final List<PhotoSummaryData> photos;
  final List<RunLogData> runs;

  /// Session skip reasons by date from `timeline_log` (sick-day streak rule).
  final Map<String, String> skipReasons;

  late final facts = {
    for (final d in daily)
      d.date: DayFacts(
        weightKg: d.weightKg,
        steps: d.steps,
        proteinHit: d.proteinHit,
        cigarettes: d.cigarettes,
        sleepH: d.sleepH,
      ),
  };
  late final waists = {
    for (final m in measurements)
      if (m.waistCm != null) m.date: m.waistCm!,
  };
}

final progressDataProvider = FutureProvider.autoDispose<ProgressData>((
  ref,
) async {
  final db = ref.watch(databaseProvider);
  final daily = ref.watch(allDailyProvider.future);
  final measurements = ref.watch(measurementsProvider.future);
  final tests = ref.watch(testsProvider.future);
  final sets = ref.watch(setPointsProvider.future);
  return ProgressData(
    daily: await daily,
    measurements: await measurements,
    tests: await tests,
    sets: await sets,
    trained: await db.trainedDates(),
    pbs: await db.personalBests(),
    photos: await db.photoSummaries(),
    runs: await db.runs(),
    skipReasons: {
      for (final r in await db.skipsBetween('0000-01-01', '9999-12-31'))
        if (r.itemKey == 'session' && r.reason != null) r.date: r.reason!,
    },
  );
});

List<DateTime> weekDates(Plan plan, int week) => [
  for (var i = 0; i < 7; i++)
    plan.startDate.add(Duration(days: (week - 1) * 7 + i)),
];

/// Days with a strength or run session in the plan (deload days included).
Set<String> scheduledDates(Plan plan, Iterable<DateTime> dates) => {
  for (final d in dates)
    if (resolveSession(
      plan,
      planDay(plan, d),
    ).parts.any((p) => p is WorkoutPart || p is RunPart))
      dateKey(d),
};

int _stepsTarget(Plan plan, int week, int stepOffset) =>
    stepsTarget(plan, week.clamp(1, 52), stepOffset: stepOffset);

/// Current and best streaks as of [today] (06 Streaks).
Map<String, Streak> streaksFor(
  Plan plan,
  ProgressData d,
  DateTime today, {
  int stepOffset = 0,
}) {
  final from = plan.startDate;
  DayFacts at(DateTime x) => d.facts[dateKey(x)] ?? const DayFacts();
  final week = planDay(plan, today).week;
  final weeks = [
    for (var w = 1; w <= min(week, 52); w++)
      switch (trainingWeek(
        scheduledDates(plan, weekDates(plan, w)),
        d.trained,
        d.skipReasons,
      )) {
        false when w == week => null, // this week isn't over yet
        final r => r,
      },
  ];
  return {
    'Training': streakOf(weeks),
    'Protein': dayStreak(from, today, (x) => at(x).proteinHit == true),
    'Smoke-free': dayStreak(
      from,
      today,
      (x) => (at(x).cigarettes ?? 0) == 0,
      waitForDayEnd: true,
    ),
    'Steps': dayStreak(
      from,
      today,
      (x) =>
          (at(x).steps ?? 0) >=
          _stepsTarget(plan, planDay(plan, x).week, stepOffset),
    ),
    'Logging': dayStreak(from, today, (x) => at(x).weightKg != null),
  };
}

/// Milestone rows from the latest data on or before [upTo] (Phase 1 rule).
List<MilestoneRow> milestoneRowsAt(
  ProgressData d,
  Map<String, dynamic> m,
  DateTime upTo,
) {
  final key = dateKey(upTo);
  bool upToKey(String date) => date.compareTo(key) <= 0;
  final daily = d.daily.where((x) => upToKey(x.date));
  final tests = d.tests.where((t) => upToKey(t.date));
  final hrs = {
    for (final x in daily)
      if (x.wakingHr != null) x.date: x.wakingHr!.toDouble(),
  };
  return milestoneRows(
    m,
    weightKg: daily.where((x) => x.weightKg != null).lastOrNull?.weightKg,
    waistCm: d.measurements
        .where((x) => upToKey(x.date) && x.waistCm != null)
        .lastOrNull
        ?.waistCm,
    pullups: tests.where((t) => t.maxPullups != null).lastOrNull?.maxPullups,
    pushups: tests.where((t) => t.maxPushups != null).lastOrNull?.maxPushups,
    fiveKMin: tests.where((t) => t.fiveKMin != null).lastOrNull?.fiveKMin,
    restingHr: hrs.isEmpty
        ? null
        : windowMean(hrs, parseDate(hrs.keys.last), days: 7, min: 1),
  );
}

/// Last day of plan [week].
DateTime weekEnd(Plan plan, int week) =>
    plan.startDate.add(Duration(days: week * 7 - 1));

String pbText(Map<String, String> names, PersonalBestData p) {
  final v = p.value == p.value.roundToDouble()
      ? '${p.value.round()}'
      : p.value.toStringAsFixed(1);
  return '${names[p.exerciseId] ?? p.exerciseId} '
      '${p.kind == 'e1rm' ? 'e1RM $v kg' : '$v reps'}';
}

/// Summary of plan [week] up to [today] (a whole week once it's over).
WeekSummary summaryFor(
  Plan plan,
  ProgressData d,
  int week,
  DateTime today, {
  int stepOffset = 0,
  int cravingsResisted = 0,
  Set<String> classNights = const {},
  Map<String, Streak>?
  streaks, // pass when already computed for the same [today]
}) {
  final dates = weekDates(plan, week).where((x) => !x.isAfter(today)).toList();
  final from = dateKey(dates.first), to = dateKey(dates.last);
  final names = exerciseNames(plan);
  final milestone = plan.milestones
      .where((m) => m['week'] == week && dates.length == 7)
      .firstOrNull;
  final rows = milestone == null
      ? const <MilestoneRow>[]
      : milestoneRowsAt(
          d,
          milestone,
          dates.last,
        ).where((r) => r.status != MilestoneStatus.unknown).toList();
  final dayStreaks = {
    ...(streaks ?? streaksFor(plan, d, today, stepOffset: stepOffset)),
  }..remove('Training'); // counts weeks; the highlight compares days
  return summarizeWeek(
    week: week,
    dates: dates,
    days: d.facts,
    waists: d.waists,
    scheduled: scheduledDates(plan, dates),
    trained: d.trained,
    stepsTarget: _stepsTarget(plan, week, stepOffset),
    cravingsResisted: cravingsResisted,
    classNights: classNights,
    pbs: [
      for (final p in d.pbs.reversed)
        if (p.date.compareTo(from) >= 0 && p.date.compareTo(to) <= 0)
          pbText(names, p),
    ],
    milestoneMet:
        rows.isNotEmpty && rows.every((r) => r.status == MilestoneStatus.met)
        ? 'Week $week milestone'
        : null,
    streaks: {for (final e in dayStreaks.entries) e.key: e.value.current},
  );
}

/// Stored weekly summaries, newest first. Generates the one for the plan week
/// that just ended when it's missing (06: every Monday, lazily).
final weeklySummariesProvider =
    FutureProvider.autoDispose<List<(WeeklySummaryData, WeekSummary)>>((
      ref,
    ) async {
      final db = ref.watch(databaseProvider);
      final today = ref.watch(todayProvider);
      final stepOffset = ref.watch(stepOffsetProvider);
      final plan = await ref.watch(planProvider.future);
      final last = planDay(plan, today).week - 1;
      var rows = await db.weeklySummaries();
      if (last >= 1 && last <= 52 && !rows.any((r) => r.week == last)) {
        final dates = weekDates(plan, last);
        final d = await ref.watch(progressDataProvider.future);
        final keys = dates.map(dateKey);
        // Nothing logged that week: nothing to summarise (yet; a backfill generates it).
        if (!keys.any((k) => d.facts.containsKey(k) || d.trained.contains(k))) {
          return _parse(rows);
        }
        final s = summaryFor(
          plan,
          d,
          last,
          today,
          stepOffset: stepOffset,
          cravingsResisted: await db.cravingsResisted(
            dateKey(dates.first),
            dateKey(dates.last),
          ),
          classNights: {
            ...?ref.read(appSettingsProvider)[kClassNights]?.split(','),
          }..remove(''),
        );
        await db.putWeeklySummary(
          last,
          jsonEncode(s.toJson()),
          ref.read(clockProvider).now(),
        );
        rows = await db.weeklySummaries();
      }
      return _parse(rows);
    });

List<(WeeklySummaryData, WeekSummary)> _parse(List<WeeklySummaryData> rows) => [
  for (final r in rows)
    (r, WeekSummary.fromJson(jsonDecode(r.json) as Map<String, dynamic>)),
];

/// Streaks and this week's summary for Progress, recomputed when the data changes,
/// not on every chart-tab or range tap (each walks every plan day).
final progressStatsProvider =
    Provider.autoDispose<({Map<String, Streak> streaks, WeekSummary? week})?>((
      ref,
    ) {
      final plan = ref.watch(planProvider).value;
      final d = ref.watch(progressDataProvider).value;
      if (plan == null || d == null) return null;
      final today = ref.watch(todayProvider);
      final stepOffset = ref.watch(stepOffsetProvider);
      final week = planDay(plan, today).week;
      final streaks = streaksFor(plan, d, today, stepOffset: stepOffset);
      return (
        streaks: streaks,
        week: week >= 1 && week <= 52
            ? summaryFor(
                plan,
                d,
                week,
                today,
                stepOffset: stepOffset,
                streaks: streaks,
              )
            : null,
      );
    });

/// Everything the Progress home renders besides streaks and PBs (US-67 engine).
typedef ProgressHome = ({
  int week,
  MilestoneCardModel? milestone,
  List<MetricTileModel> tiles,
});

/// Main lifts for the Strength tile, in tie-break order (06 Metric tiles).
const mainLiftNames = {
  'squat': 'Squat',
  'goblet_squat': 'Goblet squat',
  'deadlift': 'Deadlift',
  'bb_bench': 'Bench',
  'db_ohp': 'Overhead press',
};

final progressHomeProvider = Provider.autoDispose<ProgressHome?>((ref) {
  final plan = ref.watch(planProvider).value;
  final d = ref.watch(progressDataProvider).value;
  if (plan == null || d == null) return null;
  final today = ref.watch(todayProvider);
  final stepOffset = ref.watch(stepOffsetProvider);
  final week = planDay(plan, today).week.clamp(1, 52);
  final profile = plan.profile;
  double? prof(String k) => (profile[k] as num?)?.toDouble();
  double? last(Iterable<double?> v) => v.nonNulls.lastOrNull;
  final hrs = {
    for (final x in d.daily)
      if (x.wakingHr != null) x.date: x.wakingHr!.toDouble(),
  };
  final jogs = [
    for (final r in d.runs)
      if (r.type != 'runwalk' && r.type != 'interval' && r.durationMin != null)
        r.durationMin!,
  ];
  final fives = [
    for (final t in d.tests)
      if (t.fiveKMin != null) t.fiveKMin!,
  ];
  final current = MilestoneCurrent(
    weightKg: last(d.daily.map((x) => x.weightKg)),
    waistCm: d.waists.isEmpty ? null : d.waists.entries.last.value,
    pullups: d.tests.map((t) => t.maxPullups).nonNulls.lastOrNull,
    pushups: d.tests.map((t) => t.maxPushups).nonNulls.lastOrNull,
    jogMin: jogs.isEmpty ? null : jogs.reduce(max),
    fiveKmMin: fives.isEmpty ? null : fives.reduce(min),
    restingHr: hrs.isEmpty
        ? null
        : windowMean(hrs, parseDate(hrs.keys.last), days: 7, min: 1),
  );
  final every = plan.tracking.checkInEveryDays;
  final k = max(
    1,
    ((today.difference(plan.startDate).inDays + 1) / every).ceil(),
  );
  return (
    week: week,
    milestone: milestoneCard(
      milestones: plan.milestones,
      planStart: plan.startDate,
      today: today,
      week: week,
      current: current,
      baseline: MilestoneCurrent(
        weightKg: prof('weightKg'),
        waistCm: prof('waistCm'),
        restingHr: prof('restingHrBpm'),
        pullups: 0,
        pushups: 0,
      ),
      betaBlocker: ref.watch(betaBlockerProvider),
    ),
    tiles: buildTiles(
      today: today,
      planStart: plan.startDate,
      week: week,
      milestones: plan.milestones,
      startWeightKg: prof('weightKg') ?? 66,
      startWaistCm: prof('waistCm') ?? 90,
      weights: {
        for (final x in d.daily)
          if (x.weightKg != null) x.date: x.weightKg!,
      },
      waists: d.waists,
      nextCheckIn: plan.startDate.add(Duration(days: k * every - 1)),
      liftSets: [
        for (final s in d.sets)
          LiftSet(s.exerciseId, parseDate(s.date), s.weightKg, s.reps),
      ],
      liftNames: mainLiftNames,
      cigarettes: {
        for (final x in d.daily)
          if (x.cigarettes != null) x.date: x.cigarettes!,
      },
      baselineCigarettes: plan.smoking.baselinePerDay,
      steps: {
        for (final x in d.daily)
          if (x.steps != null) x.date: x.steps!.toDouble(),
      },
      stepsTarget: stepsTarget(plan, week, stepOffset: stepOffset),
      sleep: {
        for (final x in d.daily)
          if (x.sleepH != null) x.date: x.sleepH!,
      },
    ),
  );
});
