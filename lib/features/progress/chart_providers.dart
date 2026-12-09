import 'package:fl_chart/fl_chart.dart';

import '../../core/clock.dart';
import '../../core/range.dart';
import '../../data/database.dart' show DailyLogData, dateKey;
import '../../engine/checkin.dart';
import '../../engine/nutrition.dart';
import '../../engine/plan_clock.dart';
import '../../engine/target_band.dart';
import '../../plan/plan.dart';
import '../../ui/theme/app_colors.dart';
import 'progress_chart.dart';
import 'progress_providers.dart';

const chartMetrics = [
  'weight',
  'waist',
  'lifts',
  'cigarettes',
  'steps',
  'sleep',
  'water',
];

/// Everything one chart screen shows, built from the Progress data (no rules in widgets).
class ChartSpec {
  const ChartSpec({
    required this.title,
    required this.headline,
    required this.context,
    required this.lines,
    required this.legend,
    required this.entries,
    required this.semantics,
    this.band,
    this.deload = const [],
    this.targets = const [],
    this.markers = const [],
  });
  final String title, headline, context, semantics;
  final List<ChartLine> lines;
  final List<String> legend;
  final (List<FlSpot>, List<FlSpot>)? band;
  final List<int> deload;
  final List<double> targets, markers;

  /// (date key, value text), newest first, inside the chosen range.
  final List<(String, String)> entries;
}

String _n(double v, [int digits = 1]) =>
    v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(digits);

/// [days] 0 = all. Dates before the range start are dropped from lines and entries.
ChartSpec buildChartSpec(
  String metric,
  Plan plan,
  ProgressData d,
  DateTime today,
  AppColors c, {
  int days = 28,
  int stepOffset = 0,
}) {
  final todayX = today.difference(plan.startDate).inDays;
  final minX = days == 0 ? double.negativeInfinity : todayX - days + 1.0;
  double x(String date) =>
      parseDate(date).difference(plan.startDate).inDays.toDouble();

  ChartSpec simple(
    String title,
    String unit,
    Map<String, double> series, {
    List<double> targets = const [],
    List<double> markers = const [],
    (List<FlSpot>, List<FlSpot>)? band,
    bool average = false,
    int digits = 1,
    List<ChartLine>? extra,
    String Function(double)? fmt,
  }) {
    String f(double v) => fmt?.call(v) ?? _n(v, digits);
    final all = series.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    final inRange = [
      for (final e in all)
        if (x(e.key) >= minX) e,
    ];
    final last = all.lastOrNull;
    final avg = last == null || !average
        ? null
        : windowMean(series, parseDate(last.key), days: 7, min: 1);
    final inBand = band != null && last != null
        ? _inBand(plan, last.value, x(last.key))
        : null;
    return ChartSpec(
      title: title,
      headline: last == null ? '—' : '${f(last.value)} $unit',
      context: last == null
          ? 'No entries yet'
          : [
              if (last.key == dateKey(today)) 'today' else 'latest',
              if (avg != null) '7-day avg ${f(avg)}',
            ].join(' · '),
      lines: [
        ChartLine(
          [for (final e in all) FlSpot(x(e.key), e.value)],
          c.brand,
          dots: true,
          width: average ? 1 : 2,
        ),
        if (average)
          ChartLine([
            for (final e in all)
              if (windowMean(series, parseDate(e.key), days: 7, min: 1)
                  case final m?)
                FlSpot(x(e.key), m),
          ], c.brand),
        ...?extra,
      ],
      legend: [title, if (average) '7-day average'],
      band: band,
      targets: targets,
      markers: markers,
      entries: [
        for (final e in inRange.reversed) (e.key, '${f(e.value)} $unit'),
      ],
      semantics:
          '$title chart: ${all.length} entries'
          '${last == null ? '' : ', first ${f(all.first.value)}, last ${f(last.value)} $unit'}'
          '${inBand == null
              ? ''
              : inBand
              ? ', inside the target band'
              : ', outside the target band'}',
    );
  }

  Map<String, double> daily(double? Function(DailyLogData) f) => {
    for (final r in d.daily) r.date: ?f(r),
  };

  switch (metric) {
    case 'weight':
      final start = (plan.profile['weightKg'] as num?) ?? 66;
      List<FlSpot> edge(num Function(Range) f) => [
        for (final wk in weightBandWeeks(plan.milestones))
          FlSpot(
            wk * 7.0,
            f(weightBand(plan.milestones, start, wk)).toDouble(),
          ),
      ];
      return simple(
        'Weight',
        'kg',
        daily((r) => r.weightKg),
        average: true,
        band: (edge((r) => r.min), edge((r) => r.max)),
        markers: [for (final m in plan.milestones) (m['week'] as num) * 7.0],
      );
    case 'waist':
      return simple(
        'Waist',
        'cm',
        d.waists,
        targets: [
          for (final m in plan.milestones)
            if ((m['waistCmMax'] ?? m['waistCm']) case final Object v)
              Range.fromJson(v).max.toDouble(),
        ],
      );
    case 'cigarettes':
      return simple(
        'Cigarettes',
        'a day',
        daily((r) => r.cigarettes?.toDouble()),
      );
    case 'steps':
      return simple(
        'Steps',
        'steps',
        daily((r) => r.steps?.toDouble()),
        targets: [
          stepsTarget(
            plan,
            planDay(plan, today).week.clamp(1, 52),
            stepOffset: stepOffset,
          ).toDouble(),
        ],
        fmt: (v) => '${v.round()}',
      );
    case 'sleep':
      return simple(
        'Sleep',
        'h',
        daily((r) => r.sleepH?.toDouble()),
        targets: const [7],
      );
    case 'water':
      return simple(
        'Water',
        'L',
        daily((r) => r.waterL?.toDouble()),
        digits: 2,
      );
    case 'lifts':
      final squat = d.sets.any((s) => s.exerciseId == 'squat')
          ? 'squat'
          : 'goblet_squat';
      final lifts = [
        (squat, squat == 'squat' ? 'Squat' : 'Goblet squat'),
        ('deadlift', 'Deadlift'),
        ('bb_bench', 'Bench'),
        ('db_ohp', 'Overhead press'),
      ];
      final palette = [c.brand, c.food, c.training, c.habits];
      final series = [for (final (id, _) in lifts) e1rmSeries(d.sets, id)];
      final entries = [
        for (final (i, s) in series.indexed)
          for (final e in s)
            if (x(e.key) >= minX) (e.key, '${lifts[i].$2} ${_n(e.value)} kg'),
      ]..sort((a, b) => b.$1.compareTo(a.$1));
      final latest = [
        for (final (i, s) in series.indexed)
          if (s.isNotEmpty) (s.last.key, lifts[i].$2, s.last.value),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
      return ChartSpec(
        title: 'Estimated 1RM',
        headline: latest.isEmpty ? '—' : '${_n(latest.last.$3)} kg',
        context: latest.isEmpty
            ? 'No sets logged yet'
            : '${latest.last.$2} e1RM, latest session',
        lines: [
          for (final (i, (id, _)) in lifts.indexed)
            ChartLine(
              [for (final e in series[i]) FlSpot(x(e.key), e.value)],
              palette[i],
              dots: true,
              filledX: {
                for (final p in d.pbs)
                  if (p.exerciseId == id && p.kind == 'e1rm') x(p.date),
              },
            ),
        ],
        legend: [for (final (_, l) in lifts) l],
        deload: plan.deloadWeeks,
        entries: entries,
        semantics:
            'Estimated 1RM chart: ${entries.length} entries'
            '${latest.isEmpty ? '' : ', latest ${latest.last.$2} ${_n(latest.last.$3)} kg'}',
      );
  }
  throw ArgumentError('Unknown metric $metric');
}

bool _inBand(Plan plan, double kg, double x) {
  final b = weightBand(
    plan.milestones,
    (plan.profile['weightKg'] as num?) ?? 66,
    x / 7,
  );
  return kg >= b.min && kg <= b.max;
}

int rangeMinDays(String label) => switch (label) {
  '12 wk' => 84,
  'All' => 0,
  _ => 28,
};
