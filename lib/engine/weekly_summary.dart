import '../core/clock.dart';
import 'checkin.dart';
import 'sleep.dart';

// Weekly summary (06 Weekly summary). Pure Dart.

/// The daily-log fields the summary and streaks read, for one date.
class DayFacts {
  const DayFacts({
    this.weightKg,
    this.steps,
    this.proteinHit,
    this.cigarettes,
    this.sleepH,
  });
  final double? weightKg, sleepH;
  final int? steps, cigarettes;
  final bool? proteinHit;
}

class WeekSummary {
  const WeekSummary({
    required this.week,
    required this.days,
    this.weightAvg,
    this.weightPrevAvg,
    this.waist,
    this.waistPrev,
    required this.sessionsDone,
    required this.sessionsScheduled,
    required this.proteinDays,
    this.stepsAvg,
    required this.stepsTarget,
    required this.cigarettesPerDay,
    required this.smokeFreeDays,
    this.sleepAvg,
    this.sleepClassNights,
    this.sleepOtherNights,
    this.cravingsResisted = 0,
    this.highlight,
    required this.focus,
  });

  final int week, days; // days covered (7 once the week is over)
  final double? weightAvg, weightPrevAvg, waist, waistPrev, stepsAvg, sleepAvg;
  final double? sleepClassNights, sleepOtherNights; // 07 Sleep weekly insight
  final int sessionsDone, sessionsScheduled, proteinDays, stepsTarget;
  final double cigarettesPerDay;
  final int smokeFreeDays, cravingsResisted;
  final String? highlight;
  final String focus;

  Map<String, Object?> toJson() => {
    'week': week,
    'days': days,
    'weightAvg': weightAvg,
    'weightPrevAvg': weightPrevAvg,
    'waist': waist,
    'waistPrev': waistPrev,
    'sessionsDone': sessionsDone,
    'sessionsScheduled': sessionsScheduled,
    'proteinDays': proteinDays,
    'stepsAvg': stepsAvg,
    'stepsTarget': stepsTarget,
    'cigarettesPerDay': cigarettesPerDay,
    'smokeFreeDays': smokeFreeDays,
    'sleepAvg': sleepAvg,
    'sleepClassNights': sleepClassNights,
    'sleepOtherNights': sleepOtherNights,
    'cravingsResisted': cravingsResisted,
    'highlight': highlight,
    'focus': focus,
  };

  factory WeekSummary.fromJson(Map<String, dynamic> j) {
    double? d(String k) => (j[k] as num?)?.toDouble();
    return WeekSummary(
      week: j['week'] as int,
      days: j['days'] as int,
      weightAvg: d('weightAvg'),
      weightPrevAvg: d('weightPrevAvg'),
      waist: d('waist'),
      waistPrev: d('waistPrev'),
      sessionsDone: j['sessionsDone'] as int,
      sessionsScheduled: j['sessionsScheduled'] as int,
      proteinDays: j['proteinDays'] as int,
      stepsAvg: d('stepsAvg'),
      stepsTarget: j['stepsTarget'] as int,
      cigarettesPerDay: d('cigarettesPerDay')!,
      smokeFreeDays: j['smokeFreeDays'] as int,
      sleepAvg: d('sleepAvg'),
      sleepClassNights: d('sleepClassNights'),
      sleepOtherNights: d('sleepOtherNights'),
      cravingsResisted: j['cravingsResisted'] as int? ?? 0,
      highlight: j['highlight'] as String?,
      focus: j['focus'] as String,
    );
  }

  /// Label → text, in the spec's order.
  List<(String, String)> get lines {
    String n(num v, [int digits = 1]) => v.toStringAsFixed(digits);
    String delta(double a, double b) {
      final c = double.parse((a - b).toStringAsFixed(1));
      return c == 0 ? '±0' : '${c > 0 ? '+' : '−'}${n(c.abs())}';
    }

    return [
      (
        'Weight',
        weightAvg == null
            ? 'no weigh-ins'
            : '${n(weightAvg!)} kg avg'
                  '${weightPrevAvg == null ? '' : ' (${delta(weightAvg!, weightPrevAvg!)})'}',
      ),
      (
        'Waist',
        waist == null
            ? 'not measured in the last 14 days'
            : '${n(waist!)} cm'
                  '${waistPrev == null ? '' : ' (${delta(waist!, waistPrev!)})'}',
      ),
      ('Training', '$sessionsDone/$sessionsScheduled sessions'),
      ('Protein', '$proteinDays/$days days'),
      (
        'Steps',
        stepsAvg == null
            ? 'not logged (target $stepsTarget)'
            : 'avg ${n(stepsAvg!, 0)} vs $stepsTarget',
      ),
      (
        'Habits',
        [
          '${n(cigarettesPerDay)} cigarettes/day',
          '$smokeFreeDays smoke-free days',
          if (sleepAvg != null)
            'sleep ${n(sleepAvg!)} h'
                '${sleepClassNights != null && sleepOtherNights != null ? ' (class nights ${n(sleepClassNights!)}, others ${n(sleepOtherNights!)})' : ''}',
          if (cravingsResisted > 0) '$cravingsResisted cravings resisted',
        ].join(' · '),
      ),
    ];
  }
}

/// Summary of plan [week] over [dates] (its days so far, oldest first).
///
/// [days] holds daily-log facts by 'yyyy-MM-dd' (earlier weeks too, for the
/// previous weight average); [waists] is waist cm by date. A session counts as
/// done when its date in [scheduled] is also in [trained]. [pbs] are this
/// week's personal bests as display text; [milestoneMet] names a milestone met
/// this week; [streaks] are current streaks in days (label → days).
/// Missing cigarette counts are 0 (a day with nothing logged is smoke-free).
WeekSummary summarizeWeek({
  required int week,
  required List<DateTime> dates,
  required Map<String, DayFacts> days,
  Map<String, double> waists = const {},
  required Set<String> scheduled,
  required Set<String> trained,
  required int stepsTarget,
  int cravingsResisted = 0,
  Set<String> classNights = const {}, // weekday short names, e.g. {'Mon','Wed'}
  List<String> pbs = const [],
  String? milestoneMet,
  Map<String, int> streaks = const {},
}) {
  final end = dates.last;
  final keys = dates.map(isoDate).toList();
  final facts = [for (final k in keys) days[k] ?? const DayFacts()];
  double? mean(Iterable<num?> xs) {
    final v = xs.nonNulls.toList();
    return v.isEmpty ? null : v.reduce((a, b) => a + b) / v.length;
  }

  final weights = {
    for (final e in days.entries)
      if (e.value.weightKg != null) e.key: e.value.weightKg!,
  };
  final weightAvg = windowMean(weights, end, days: dates.length, min: 1);
  final weightPrevAvg = windowMean(
    weights,
    dates.first.subtract(const Duration(days: 1)),
    days: 7,
    min: 1,
  );

  final endKey = isoDate(end);
  final measured = waists.keys.where((k) => k.compareTo(endKey) <= 0).toList()
    ..sort();
  final recent =
      measured.isNotEmpty &&
      end.difference(parseDate(measured.last)).inDays < 14;
  final waist = recent ? waists[measured.last] : null;
  final waistPrev = recent && measured.length > 1
      ? waists[measured[measured.length - 2]]
      : null;

  final sessionsScheduled = scheduled.length;
  final sessionsDone = scheduled.where(trained.contains).length;
  final proteinDays = facts.where((f) => f.proteinHit == true).length;
  final stepsAvg = mean(facts.map((f) => f.steps));
  final sleepAvg = mean(facts.map((f) => f.sleepH));
  final sleep = sleepInsight({
    for (final k in keys) k: ?days[k]?.sleepH,
  }, classNights);
  final cigs = facts.map((f) => f.cigarettes ?? 0).toList();

  final longest = streaks.entries
      .where((e) => e.value > 1)
      .fold<MapEntry<String, int>?>(
        null,
        (a, e) => a == null || e.value > a.value ? e : a,
      );
  final waistDrop = waist != null && waistPrev != null && waist < waistPrev
      ? waistPrev - waist
      : null;
  final highlight = pbs.isNotEmpty
      ? 'New PB: ${pbs.first}'
      : milestoneMet != null
      ? '$milestoneMet met'
      : longest != null
      ? '${longest.key} streak: ${longest.value} days'
      : waistDrop != null
      ? 'Waist down ${waistDrop.toStringAsFixed(1)} cm'
      : null;

  final focus = proteinDays < 5
      ? 'Hit protein on 6 days'
      : sessionsScheduled > 0 && sessionsDone < 0.8 * sessionsScheduled
      ? 'Get all sessions in'
      : stepsAvg != null && stepsAvg < 0.9 * stepsTarget
      ? 'Add the post-lunch walk'
      : sleepAvg != null && sleepAvg < 6.5
      ? 'In bed by 23:15 on class nights'
      : 'Keep going';

  return WeekSummary(
    week: week,
    days: dates.length,
    weightAvg: weightAvg,
    weightPrevAvg: weightPrevAvg,
    waist: waist,
    waistPrev: waistPrev,
    sessionsDone: sessionsDone,
    sessionsScheduled: sessionsScheduled,
    proteinDays: proteinDays,
    stepsAvg: stepsAvg,
    stepsTarget: stepsTarget,
    cigarettesPerDay: cigs.reduce((a, b) => a + b) / cigs.length,
    smokeFreeDays: cigs.where((c) => c == 0).length,
    sleepAvg: sleepAvg,
    sleepClassNights: sleep.classNights,
    sleepOtherNights: sleep.otherNights,
    cravingsResisted: cravingsResisted,
    highlight: highlight,
    focus: focus,
  );
}
