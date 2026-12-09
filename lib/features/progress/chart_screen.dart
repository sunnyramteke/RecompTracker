import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../core/clock.dart';
import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../ui/ui.dart';
import 'chart_providers.dart';
import 'progress_chart.dart';
import 'progress_providers.dart';

const _names = {
  'weight': 'Weight',
  'waist': 'Waist',
  'lifts': 'Lifts',
  'cigarettes': 'Cigarettes',
  'steps': 'Steps',
  'sleep': 'Sleep',
  'water': 'Water',
};

/// Pushed chart for one metric (06 Chart screen).
class ChartScreen extends ConsumerStatefulWidget {
  const ChartScreen({super.key, required this.metric});
  final String metric; // weight waist lifts cigarettes steps sleep water

  @override
  ConsumerState<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends ConsumerState<ChartScreen> {
  String _range = '4 wk';

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(_names[widget.metric] ?? 'Chart')),
      body: !chartMetrics.contains(widget.metric)
          ? const EmptyState(icon: Icons.show_chart, message: 'No such chart')
          : PlanBuilder(
              builder: (context, plan) {
                final d = ref.watch(progressDataProvider).value;
                if (d == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                final spec = buildChartSpec(
                  widget.metric,
                  plan,
                  d,
                  ref.watch(todayProvider),
                  c,
                  days: rangeMinDays(_range),
                  stepOffset: ref.watch(stepOffsetProvider),
                );
                final days = rangeMinDays(_range);
                final todayX = ref
                    .watch(todayProvider)
                    .difference(plan.startDate)
                    .inDays;
                return ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpace.screen,
                    AppSpace.s,
                    AppSpace.screen,
                    AppSpace.screen + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    ChipRow(
                      options: const ['4 wk', '12 wk', 'All'],
                      selected: _range,
                      onSelected: (v) => setState(() => _range = v ?? _range),
                    ),
                    const SizedBox(height: AppSpace.m),
                    ProgressChart(
                      title: spec.title,
                      headline: spec.headline,
                      context: spec.context,
                      semantics: spec.semantics,
                      lines: spec.lines,
                      legend: spec.legend,
                      band: spec.band,
                      deloadWeeks: spec.deload,
                      targets: spec.targets,
                      markers: spec.markers,
                      start: plan.startDate,
                      minX: days == 0 ? null : (todayX - days + 1).toDouble(),
                      onLongPress: (day) => context.push(
                        AppRoutes.log(DateFormat('yyyy-MM-dd').format(day)),
                      ),
                    ),
                    const SectionLabel(
                      'Entries',
                      trailing: 'hold to open the day',
                    ),
                    if (spec.entries.isEmpty)
                      Text(
                        'Nothing logged in this range.',
                        style: t.bodyMedium?.copyWith(color: c.muted),
                      )
                    else
                      ListCard(
                        children: [
                          for (final (date, value) in spec.entries)
                            GestureDetector(
                              onLongPress: () =>
                                  context.push(AppRoutes.log(date)),
                              child: ListRow(
                                title: DateFormat('EEE d MMM')
                                    .format(parseDate(date)),
                                trailing: value,
                              ),
                            ),
                        ],
                      ),
                  ],
                );
              },
            ),
    );
  }
}
