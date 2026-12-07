import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/database.dart' show dateKey;
import '../../core/range.dart';
import '../../engine/checkin.dart';
import '../../engine/plan_clock.dart';
import '../../engine/target_band.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';
import 'progress_chart.dart';
import 'progress_providers.dart';
import 'weekly_summary_card.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Progress')),
    body: PlanBuilder(builder: (context, plan) => _Progress(plan)),
  );
}

const _tabs = ['Weight', 'Waist', 'Lifts', 'Run', 'Body'];
final _dayMonth = DateFormat('d MMM');

class _Progress extends ConsumerStatefulWidget {
  const _Progress(this.plan);
  final Plan plan;

  @override
  ConsumerState<_Progress> createState() => _ProgressState();
}

class _ProgressState extends ConsumerState<_Progress> {
  int _days = 28; // 0 = all
  String _tab = _tabs.first;

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final d = ref.watch(progressDataProvider).value;
    if (d == null) return const Center(child: CircularProgressIndicator());
    final today = ref.watch(todayProvider);
    final stepOffset = ref.watch(stepOffsetProvider);
    final summaries = ref.watch(weeklySummariesProvider).value ?? const [];
    final week = planDay(plan, today).week;
    final t = Theme.of(context).textTheme;
    final todayX = today.difference(plan.startDate).inDays;
    final next = nextMilestone(plan.milestones, max(week, 1));
    final streaks = streaksFor(plan, d, today, stepOffset: stepOffset);
    final names = exerciseNames(plan);

    Widget header(String text) => Padding(
      padding: const EdgeInsets.only(top: AppSpace.l, bottom: AppSpace.s),
      child: Text(text.toUpperCase(), style: t.labelLarge),
    );

    return ListView(
      padding: const EdgeInsets.all(AppSpace.screen),
      children: [
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 28, label: Text('4 wk')),
            ButtonSegment(value: 84, label: Text('12 wk')),
            ButtonSegment(value: 0, label: Text('All')),
          ],
          selected: {_days},
          onSelectionChanged: (s) => setState(() => _days = s.first),
        ),
        if (week >= 1 && week <= 52) ...[
          header('This week'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (label, text) in summaryFor(
                  plan,
                  d,
                  week,
                  today,
                  stepOffset: stepOffset,
                ).lines)
                  Text('$label  $text', style: tabular(t.bodyMedium)),
              ],
            ),
          ),
        ],
        if (next != null && (next['week'] as num) >= week) ...[
          header(
            'Milestone: Week ${next['week']} '
            '(${_dayMonth.format(weekEnd(plan, next['week'] as int))})',
          ),
          _MilestoneBars(milestoneRowsAt(d, next, today), plan.profile),
        ],
        for (final m in plan.milestones.reversed)
          if ((m['week'] as num) < week) ...[
            header('Week ${m['week']} result'),
            _MilestoneResult(
              milestoneRowsAt(d, m, weekEnd(plan, m['week'] as int)),
            ),
          ],
        header('Charts'),
        Wrap(
          spacing: AppSpace.s,
          children: [
            for (final tab in _tabs)
              ChoiceChip(
                label: Text(tab),
                selected: _tab == tab,
                onSelected: (_) => setState(() => _tab = tab),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.s),
        ..._charts(
          plan,
          d,
          minX: _days == 0 ? null : (todayX - _days + 1).toDouble(),
          phase: planDay(plan, today).phase?.id ?? 0,
        ),
        header('Personal bests'),
        if (d.pbs.isEmpty)
          const Text('None yet: they show up as you beat earlier sets.')
        else
          for (final p in d.pbs.reversed.take(5))
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(pbText(names, p)),
              trailing: Text(_dayMonth.format(parseDate(p.date))),
            ),
        header('Streaks'),
        for (final MapEntry(key: name, value: s) in streaks.entries)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(name),
            trailing: Text(
              '${s.current} ${name == 'Training' ? 'wk' : 'd'} (best ${s.best})',
              style: tabular(t.bodyMedium),
            ),
          ),
        if (summaries.isNotEmpty) ...[
          header('Weekly summaries'),
          for (final (row, s) in summaries)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                'Week ${row.week} '
                '(${_dayMonth.format(weekDates(plan, row.week).first)})',
              ),
              subtitle: Text(s.focus),
              childrenPadding: const EdgeInsets.only(bottom: AppSpace.m),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [WeekSummaryView(s)],
            ),
        ],
      ],
    );
  }

  List<Widget> _charts(
    Plan plan,
    ProgressData d, {
    required double? minX,
    required int phase,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final palette = [
      scheme.primary,
      context.accents.food,
      context.accents.training,
      context.accents.habits,
    ];
    double x(String date) =>
        parseDate(date).difference(plan.startDate).inDays.toDouble();
    ProgressChart chart(
      String title,
      List<ChartLine> lines, {
      List<String>? legend,
      (List<FlSpot>, List<FlSpot>)? band,
      List<int> deload = const [],
      List<double> targets = const [],
      List<double> markers = const [],
      bool invert = false,
    }) => ProgressChart(
      title: title,
      lines: lines,
      start: plan.startDate,
      minX: minX,
      legend: legend,
      band: band,
      deloadWeeks: deload,
      targets: targets,
      markers: markers,
      invert: invert,
      // shortcut: opens the daily log on today; needs a date route parameter to open that day.
      onLongPress: (d) => context.go('/more/log?date=${dateKey(d)}'),
    );

    switch (_tab) {
      case 'Weight':
        final w = {
          for (final r in d.daily)
            if (r.weightKg != null) r.date: r.weightKg!,
        };
        final start = (plan.profile['weightKg'] as num?) ?? 66;
        List<FlSpot> edge(num Function(Range) f) => [
          for (final wk in weightBandWeeks(plan.milestones))
            FlSpot(
              wk * 7.0,
              f(weightBand(plan.milestones, start, wk)).toDouble(),
            ),
        ];
        return [
          chart(
            'Weight (kg) — daily and 7-day average',
            [
              ChartLine(
                [for (final e in w.entries) FlSpot(x(e.key), e.value)],
                scheme.outline,
                dots: true,
                width: 1,
              ),
              ChartLine(
                [
                  for (final e in w.entries)
                    if (windowMean(w, parseDate(e.key), days: 7, min: 1)
                        case final m?)
                      FlSpot(x(e.key), m),
                ],
                scheme.primary,
                width: 3,
              ),
            ],
            band: (edge((r) => r.min), edge((r) => r.max)),
            markers: [
              for (final m in plan.milestones) (m['week'] as num) * 7.0,
            ],
          ),
        ];
      case 'Waist':
        return [
          chart(
            'Waist (cm)',
            [
              ChartLine(
                [for (final e in d.waists.entries) FlSpot(x(e.key), e.value)],
                scheme.primary,
                dots: true,
              ),
            ],
            targets: [
              for (final m in plan.milestones)
                if ((m['waistCmMax'] ?? m['waistCm']) case final Object v)
                  Range.fromJson(v).max.toDouble(),
            ],
          ),
        ];
      case 'Lifts':
        final squat = d.sets.any((s) => s.exerciseId == 'squat')
            ? 'squat'
            : 'goblet_squat';
        final lifts = [
          (squat, squat == 'squat' ? 'Squat' : 'Goblet squat'),
          ('deadlift', 'Deadlift'),
          ('bb_bench', 'Bench'),
          ('db_ohp', 'Overhead press'),
        ];
        final pullups = <String, int>{};
        for (final s in d.sets.where((s) => s.exerciseId == 'pullup')) {
          if (s.reps > (pullups[s.date] ?? 0)) pullups[s.date] = s.reps;
        }
        return [
          chart(
            'Estimated 1RM (kg); filled dots are PBs',
            [
              for (final (i, (id, _)) in lifts.indexed)
                ChartLine(
                  [
                    for (final e in e1rmSeries(d.sets, id))
                      FlSpot(x(e.key), e.value),
                  ],
                  palette[i],
                  dots: true,
                  filledX: {
                    for (final p in d.pbs)
                      if (p.exerciseId == id && p.kind == 'e1rm') x(p.date),
                  },
                ),
            ],
            legend: [for (final (_, label) in lifts) label],
            deload: plan.deloadWeeks,
          ),
          const SizedBox(height: AppSpace.cardGap),
          chart('Pull-ups (max reps)', [
            ChartLine(
              [
                for (final e in pullups.entries)
                  FlSpot(x(e.key), e.value.toDouble()),
              ],
              scheme.primary,
              dots: true,
            ),
          ], deload: plan.deloadWeeks),
        ];
      case 'Run':
        return [
          if (phase <= 1)
            chart('Continuous jog (min)', [
              ChartLine(
                [
                  // Run-walk and interval sessions log total time, not one continuous jog.
                  for (final r in d.runs)
                    if (r.type != 'runwalk' &&
                        r.type != 'interval' &&
                        r.durationMin != null)
                      FlSpot(x(r.date), r.durationMin!),
                ],
                scheme.primary,
                dots: true,
              ),
            ])
          else
            chart('5 km time (min, lower is better)', [
              ChartLine(
                [
                  for (final r in d.tests)
                    if (r.fiveKMin != null) FlSpot(x(r.date), r.fiveKMin!),
                ],
                scheme.primary,
                dots: true,
              ),
            ], invert: true),
        ];
      default: // Body
        final bf = d.photos.where((p) => p.bfLow != null && p.bfHigh != null);
        final low = [for (final p in bf) FlSpot(x(p.date), p.bfLow!)];
        final high = [for (final p in bf) FlSpot(x(p.date), p.bfHigh!)];
        return [
          chart('Shoulder-to-waist ratio', [
            ChartLine(
              [
                for (final m in d.measurements)
                  if (m.shoulderCm != null && m.waistCm != null)
                    FlSpot(x(m.date), m.shoulderCm! / m.waistCm!),
              ],
              scheme.primary,
              dots: true,
            ),
          ]),
          const SizedBox(height: AppSpace.cardGap),
          chart(
            'Body fat % (photo analysis range)',
            [
              ChartLine(low, palette[1], dots: true, width: 1),
              ChartLine(high, palette[1], dots: true, width: 1),
            ],
            band: (low, high),
          ),
        ];
    }
  }
}

/// Fill of a milestone bar: higher-is-better fields against the target;
/// lower-is-better ones from the profile start value (when known) to the target.
double? _fraction(MilestoneRow r, Map<String, dynamic> profile) {
  final cur = double.tryParse(r.current);
  final nums = [
    for (final m in RegExp(r'\d+(\.\d+)?').allMatches(r.target))
      double.parse(m[0]!),
  ];
  if (cur == null || nums.isEmpty) return null;
  if (r.status == MilestoneStatus.met) return 1;
  if (r.label.startsWith('Pull') || r.label.startsWith('Push')) {
    return cur / nums.first;
  }
  final bound = nums.last;
  final start = (profile[_startKeys[r.label.split(' ').first]] as num?)
      ?.toDouble();
  return start != null && start > bound
      ? (start - cur) / (start - bound)
      : bound / cur;
}

const _startKeys = {
  'Weight': 'weightKg',
  'Waist': 'waistCm',
  'Resting': 'restingHrBpm',
};

Color _statusColor(BuildContext context, MilestoneStatus s) => switch (s) {
  MilestoneStatus.met => context.accents.success,
  MilestoneStatus.close => context.accents.warning,
  MilestoneStatus.behind => context.accents.danger,
  MilestoneStatus.unknown => Theme.of(context).colorScheme.outline,
};

class _MilestoneBars extends StatelessWidget {
  const _MilestoneBars(this.rows, this.profile);
  final List<MilestoneRow> rows;
  final Map<String, dynamic> profile;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        children: [
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: Text('${r.label} ${r.target}', style: t.bodySmall),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (_fraction(r, profile) ?? 0).clamp(0.0, 1.0),
                      color: _statusColor(context, r.status),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                  ),
                  SizedBox(
                    width: 96,
                    child: Text(
                      r.status == MilestoneStatus.unknown
                          ? r.current
                          : '${r.current} ${r.status.name}',
                      textAlign: TextAlign.end,
                      style: tabular(t.bodySmall),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MilestoneResult extends StatelessWidget {
  const _MilestoneResult(this.rows);
  final List<MilestoneRow> rows;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final r in rows)
          Text(
            '${r.label} ${r.target}: ${r.current} — '
            '${r.status == MilestoneStatus.met
                ? 'met'
                : r.status == MilestoneStatus.unknown
                ? 'no data'
                : 'not met'}',
            style: TextStyle(color: _statusColor(context, r.status)),
          ),
      ],
    ),
  );
}
