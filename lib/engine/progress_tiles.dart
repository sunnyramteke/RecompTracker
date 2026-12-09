import '../core/clock.dart';
import 'checkin.dart';
import 'milestone_status.dart';
import 'progression.dart';
import 'target_band.dart';

// Progress metric tiles (06 Metric tiles). Pure Dart.

enum Tone { good, neutral } // never a "bad" tone: nothing is shown red

class TileChange {
  const TileChange(this.text, this.tone);
  final String text;
  final Tone tone;
}

class MetricTileModel {
  const MetricTileModel({
    required this.id,
    required this.label,
    this.value,
    required this.unit,
    required this.change,
    required this.spark,
    required this.color,
    required this.chart,
  });
  final String id, label, unit, color, chart;
  final double? value; // null: nothing logged yet, show "—"
  final TileChange change;
  final List<double> spark; // last 28 days, oldest first; hide under 2 points
}

/// One logged set of a lift on [date].
class LiftSet {
  const LiftSet(this.exerciseId, this.date, this.weightKg, this.reps);
  final String exerciseId;
  final DateTime date;
  final double weightKg;
  final int reps;
}

const _minus = '−';

String _signed(double d) {
  final c = double.parse(d.toStringAsFixed(1));
  return c == 0 ? '±0' : '${c > 0 ? '+' : _minus}${c.abs().toStringAsFixed(1)}';
}

String _n1(double d) => d.toStringAsFixed(1);

List<double> _spark(Map<String, double> m, DateTime today) => [
  for (var i = 27; i >= 0; i--) ?m[isoDate(today.subtract(Duration(days: i)))],
];

/// The six tiles, in grid order. All dates are plan calendar dates; [today]
/// is injected. Maps are keyed 'yyyy-MM-dd'. [week] is the plan week of
/// [planStart]-based [today]. [liftNames] maps exercise id → display name,
/// in preference order for ties (main lifts only).
List<MetricTileModel> buildTiles({
  required DateTime today,
  required DateTime planStart,
  required int week,
  required List<Map<String, dynamic>> milestones,
  required double startWeightKg,
  required double startWaistCm,
  required Map<String, double> weights,
  required Map<String, double> waists,
  DateTime? nextCheckIn,
  required List<LiftSet> liftSets,
  required Map<String, String> liftNames,
  required Map<String, int> cigarettes,
  required int baselineCigarettes,
  required Map<String, double> steps,
  required int stepsTarget,
  required Map<String, double> sleep,
}) {
  final todayKey = isoDate(today);
  final dayKeys = [
    for (var i = 0; i < 7; i++) isoDate(today.subtract(Duration(days: i))),
  ];

  // Weight
  final wKeys = weights.keys.where((k) => k.compareTo(todayKey) <= 0).toList()
    ..sort();
  final wLatest = wKeys.isEmpty ? null : weights[wKeys.last]!;
  TileChange weightChange = const TileChange('No weigh-ins yet', Tone.neutral);
  if (wLatest != null) {
    final avgNow = windowMean(weights, today, days: 7, min: 1);
    final avgPrev = windowMean(weights, today, days: 7, min: 1, offset: 7);
    final double d;
    final String text;
    if (wKeys.length >= 14 && avgNow != null && avgPrev != null) {
      d = avgNow - avgPrev;
      text = '${_signed(d)} vs last week (7-day avg)';
    } else {
      d = wLatest - startWeightKg;
      text = '${_signed(d)} since start';
    }
    final band = weightBand(milestones, startWeightKg, week);
    final good =
        band.contains(wLatest) || double.parse(d.toStringAsFixed(1)) < 0;
    weightChange = TileChange(text, good ? Tone.good : Tone.neutral);
  }

  // Waist
  final mKeys = waists.keys.where((k) => k.compareTo(todayKey) <= 0).toList()
    ..sort();
  final waistLatest = mKeys.isEmpty ? startWaistCm : waists[mKeys.last]!;
  final TileChange waistChange;
  if (mKeys.length < 2) {
    final since = mKeys.isEmpty ? null : waistLatest - startWaistCm;
    waistChange = since != null && since != 0
        ? TileChange(
            '${_signed(since)} since start',
            since < 0 ? Tone.good : Tone.neutral,
          )
        : TileChange(
            nextCheckIn == null
                ? 'Baseline'
                : 'Baseline · next ${dayMonth(nextCheckIn)}',
            Tone.neutral,
          );
  } else {
    final d = waistLatest - waists[mKeys[mKeys.length - 2]]!;
    waistChange = TileChange(
      '${_signed(d)} since last',
      d < 0 ? Tone.good : Tone.neutral,
    );
  }

  // Strength: main lift trained most recently.
  final done = liftSets.where(
    (s) => liftNames.containsKey(s.exerciseId) && !s.date.isAfter(today),
  );
  String? lift;
  DateTime? last;
  for (final id in liftNames.keys) {
    for (final s in done.where((s) => s.exerciseId == id)) {
      if (last == null || s.date.isAfter(last)) {
        last = s.date;
        lift = id;
      }
    }
  }
  var strength = const MetricTileModel(
    id: 'strength',
    label: 'Strength',
    unit: 'kg',
    change: TileChange('No sets yet', Tone.neutral),
    spark: [],
    color: 'training',
    chart: 'lifts',
  );
  if (lift != null) {
    final perDay = <String, double>{};
    for (final s in done.where((s) => s.exerciseId == lift)) {
      final e = e1rm(s.weightKg, s.reps);
      final k = isoDate(s.date);
      if (e != null && e > (perDay[k] ?? 0)) perDay[k] = e;
    }
    final days = perDay.keys.toList()..sort();
    final cur = days.isEmpty ? null : perDay[days.last];
    final prevDay = days.length < 2 ? null : days[days.length - 2];
    final d = cur == null || prevDay == null ? null : cur - perDay[prevDay]!;
    strength = MetricTileModel(
      id: 'strength',
      label: '${liftNames[lift]} e1RM',
      value: cur,
      unit: 'kg',
      change: d == null
          ? const TileChange('First session', Tone.neutral)
          : TileChange(
              '${d >= 0 ? '▲' : '▼'} ${_n1(d.abs())} since '
              '${weekdayShort[parseDate(prevDay!).weekday - 1]}',
              d > 0 ? Tone.good : Tone.neutral,
            ),
      spark: [
        for (final k in days)
          if (parseDate(k).isAfter(today.subtract(const Duration(days: 28))))
            perDay[k]!,
      ],
      color: 'training',
      chart: 'lifts',
    );
  }

  // Cigarettes: complete days of this plan week (today excluded).
  final weekStart = planStart.add(Duration(days: (week - 1) * 7));
  final complete = [
    for (
      var d = weekStart;
      d.isBefore(today);
      d = d.add(const Duration(days: 1))
    )
      cigarettes[isoDate(d)] ??
          0, // nothing logged = smoke-free (as the summary)
  ];
  final cigSpark = _spark({
    for (final e in cigarettes.entries) e.key: e.value.toDouble(),
  }, today);
  final MetricTileModel cig;
  if (week >= 10) {
    final free = complete.where((c) => c == 0).length;
    cig = MetricTileModel(
      id: 'cigarettes',
      label: 'Smoke-free days',
      value: complete.isEmpty ? null : free.toDouble(),
      unit: 'days',
      change: TileChange(
        'of ${complete.length} this week',
        free > 0 ? Tone.good : Tone.neutral,
      ),
      spark: cigSpark,
      color: 'habits',
      chart: 'cigarettes',
    );
  } else {
    final avg = complete.isEmpty
        ? null
        : complete.reduce((a, b) => a + b) / complete.length;
    final d = avg == null ? null : avg - baselineCigarettes;
    cig = MetricTileModel(
      id: 'cigarettes',
      label: 'Cigarettes a day',
      value: avg,
      unit: '',
      change: d == null
          ? TileChange('Baseline $baselineCigarettes', Tone.neutral)
          : TileChange(
              '${d <= 0 ? '▼' : '▲'} ${_n1(d.abs())} vs baseline $baselineCigarettes',
              d < 0 ? Tone.good : Tone.neutral,
            ),
      spark: cigSpark,
      color: 'habits',
      chart: 'cigarettes',
    );
  }

  // Steps and sleep: 7-day average of the days logged.
  double? avg7(Map<String, double> m) {
    final v = [for (final k in dayKeys) ?m[k]];
    return v.isEmpty ? null : v.reduce((a, b) => a + b) / v.length;
  }

  final stepsAvg = avg7(steps), sleepAvg = avg7(sleep);
  final k = stepsTarget / 1000;

  return [
    MetricTileModel(
      id: 'weight',
      label: 'Weight',
      value: wLatest,
      unit: 'kg',
      change: weightChange,
      spark: _spark(weights, today),
      color: 'brand',
      chart: 'weight',
    ),
    MetricTileModel(
      id: 'waist',
      label: 'Waist',
      value: waistLatest,
      unit: 'cm',
      change: waistChange,
      spark: _spark(waists, today),
      color: 'brand',
      chart: 'waist',
    ),
    strength,
    cig,
    MetricTileModel(
      id: 'steps',
      label: 'Steps a day',
      value: stepsAvg,
      unit: '',
      change: TileChange(
        'Target ${k == k.roundToDouble() ? k.round() : k}k',
        stepsAvg != null && stepsAvg >= stepsTarget ? Tone.good : Tone.neutral,
      ),
      spark: _spark(steps, today),
      color: 'training',
      chart: 'steps',
    ),
    MetricTileModel(
      id: 'sleep',
      label: 'Sleep',
      value: sleepAvg,
      unit: 'h',
      change: TileChange(
        'Avg this week',
        sleepAvg != null && sleepAvg >= 7 ? Tone.good : Tone.neutral,
      ),
      spark: _spark(sleep, today),
      color: 'habits',
      chart: 'sleep',
    ),
  ];
}
