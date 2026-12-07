import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../engine/checkin.dart';
import '../../engine/plan_clock.dart';
import '../../plan/plan.dart';
import '../../ui/theme/app_theme.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Progress')),
    body: PlanBuilder(builder: (context, plan) => _Progress(plan)),
  );
}

class _Progress extends ConsumerWidget {
  const _Progress(this.plan);
  final Plan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daily = ref.watch(allDailyProvider).value ?? const [];
    final ms = ref.watch(measurementsProvider).value ?? const [];
    final tests = ref.watch(testsProvider).value ?? const [];
    final sets = ref.watch(setPointsProvider).value ?? const [];
    final today = ref.watch(todayProvider);
    final week = planDay(plan, today).week;

    double x(String date) =>
        parseDate(date).difference(plan.startDate).inDays.toDouble();
    List<FlSpot> spots<T>(
      Iterable<T> rows,
      String Function(T) date,
      num? Function(T) v,
    ) => [
      for (final r in rows)
        if (v(r) != null) FlSpot(x(date(r)), v(r)!.toDouble()),
    ];

    final weights = {
      for (final d in daily)
        if (d.weightKg != null) d.date: d.weightKg!,
    };
    final lifts = {
      for (final id in mainLifts)
        id: [for (final e in e1rmSeries(sets, id)) FlSpot(x(e.key), e.value)],
    };
    // Pull-ups are bodyweight: chart best reps per session instead of e1RM.
    final pullups = <String, int>{};
    for (final s in sets.where((s) => s.exerciseId == 'pullup')) {
      if (s.reps > (pullups[s.date] ?? 0)) pullups[s.date] = s.reps;
    }

    final latestWeight = daily
        .where((d) => d.weightKg != null)
        .lastOrNull
        ?.weightKg;
    final hrs = {
      for (final d in daily)
        if (d.wakingHr != null) d.date: d.wakingHr!.toDouble(),
    };
    final milestone = nextMilestone(plan.milestones, week);
    final primary = Theme.of(context).colorScheme.primary;
    final palette = _palette(context);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _Chart('Weight (kg) — daily and 7-day average', [
          _Line(
            spots(weights.entries, (e) => e.key, (e) => e.value),
            Theme.of(context).colorScheme.outline,
            dots: true,
          ),
          _Line([
            for (final e in weights.entries)
              if (windowMean(weights, parseDate(e.key), days: 7, min: 1)
                  case final m?)
                FlSpot(x(e.key), m),
          ], primary),
        ]),
        _Chart('Waist (cm)', [
          _Line(
            spots(ms, (m) => m.date, (m) => m.waistCm),
            primary,
            dots: true,
          ),
        ]),
        _Chart(
          'Estimated 1RM (kg)',
          [
            for (final (i, id) in mainLifts.indexed)
              _Line(lifts[id]!, palette[i], dots: true),
          ],
          legend: const ['Squat', 'Deadlift', 'Bench'],
        ),
        _Chart('Pull-ups (best reps)', [
          _Line(
            [
              for (final e in pullups.entries)
                FlSpot(x(e.key), e.value.toDouble()),
            ],
            primary,
            dots: true,
          ),
        ]),
        _Chart('5 km time (min)', [
          _Line(
            spots(tests, (t) => t.date, (t) => t.fiveKMin),
            primary,
            dots: true,
          ),
        ]),
        _Chart('Cigarettes per day', [
          _Line(
            spots(daily, (d) => d.date, (d) => d.cigarettes),
            primary,
            dots: true,
          ),
        ]),
        if (milestone != null)
          _Milestones(
            milestone['week'] as num,
            milestoneRows(
              milestone,
              weightKg: latestWeight,
              waistCm: ms.where((m) => m.waistCm != null).lastOrNull?.waistCm,
              pullups: tests
                  .where((t) => t.maxPullups != null)
                  .lastOrNull
                  ?.maxPullups,
              pushups: tests
                  .where((t) => t.maxPushups != null)
                  .lastOrNull
                  ?.maxPushups,
              fiveKMin: tests
                  .where((t) => t.fiveKMin != null)
                  .lastOrNull
                  ?.fiveKMin,
              restingHr: hrs.isEmpty
                  ? null
                  : windowMean(
                      hrs,
                      hrs.keys
                          .map(parseDate)
                          .reduce((a, b) => a.isAfter(b) ? a : b),
                      days: 7,
                      min: 1,
                    ),
            ),
          ),
      ],
    );
  }
}

List<Color> _palette(BuildContext context) => [
  Theme.of(context).colorScheme.primary,
  context.accents.food,
  context.accents.training,
];

class _Line {
  const _Line(this.spots, this.color, {this.dots = false});
  final List<FlSpot> spots;
  final Color color;
  final bool dots;
}

class _Chart extends StatelessWidget {
  const _Chart(this.title, this.lines, {this.legend});
  final String title;
  final List<_Line> lines;
  final List<String>? legend;

  @override
  Widget build(BuildContext context) {
    final empty = lines.every((l) => l.spots.isEmpty);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            if (legend != null)
              Wrap(
                spacing: 12,
                children: [
                  for (final (i, l) in legend!.indexed)
                    Text(
                      l,
                      style: TextStyle(
                        color: _palette(context)[i],
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 8),
            SizedBox(
              height: 160,
              child: empty
                  ? const Center(child: Text('No data yet'))
                  : LineChart(
                      LineChartData(
                        titlesData: const FlTitlesData(
                          topTitles: AxisTitles(),
                          rightTitles: AxisTitles(),
                          bottomTitles: AxisTitles(
                            axisNameWidget: Text(
                              'days since plan start',
                              style: TextStyle(fontSize: 10),
                            ),
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 22,
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                            ),
                          ),
                        ),
                        lineBarsData: [
                          for (final l in lines)
                            if (l.spots.isNotEmpty)
                              LineChartBarData(
                                spots: l.spots,
                                color: l.color,
                                barWidth: l.dots ? 1.5 : 3,
                                dotData: FlDotData(
                                  show: l.dots && l.spots.length < 60,
                                ),
                              ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Milestones extends StatelessWidget {
  const _Milestones(this.week, this.rows);
  final num week;
  final List<MilestoneRow> rows;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Color of(MilestoneStatus s) => switch (s) {
      MilestoneStatus.met => context.accents.success,
      MilestoneStatus.close => context.accents.warning,
      MilestoneStatus.behind => colors.error,
      MilestoneStatus.unknown => colors.outline,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Milestones — week $week',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            DataTable(
              columns: const [
                DataColumn(label: Text('')),
                DataColumn(label: Text('Target')),
                DataColumn(label: Text('Now')),
                DataColumn(label: Text('')),
              ],
              rows: [
                for (final r in rows)
                  DataRow(
                    cells: [
                      DataCell(Text(r.label)),
                      DataCell(Text(r.target)),
                      DataCell(Text(r.current)),
                      DataCell(
                        Text(
                          r.status.name,
                          style: TextStyle(color: of(r.status)),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
