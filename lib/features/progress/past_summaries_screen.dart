import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/app.dart';
import '../../app/providers.dart';
import '../../engine/checkin.dart';
import '../../engine/plan_clock.dart';
import '../../ui/ui.dart';
import 'progress_providers.dart';
import 'weekly_summary_card.dart';

final _dayMonth = DateFormat('d MMM');

/// Earlier weekly summaries and milestone results (06 Weekly summary, Milestone).
class PastSummariesScreen extends ConsumerWidget {
  const PastSummariesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Past summaries')),
    body: PlanBuilder(
      builder: (context, plan) {
        final c = AppColors.of(context);
        final t = Theme.of(context).textTheme;
        final d = ref.watch(progressDataProvider).value;
        final summaries = ref.watch(weeklySummariesProvider).value ?? const [];
        final week = planDay(plan, ref.watch(todayProvider)).week;
        if (d == null) return const Center(child: CircularProgressIndicator());
        final done = [
          for (final m in plan.milestones.reversed)
            if ((m['week'] as num) < week) m,
        ];
        return ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.screen,
            AppSpace.s,
            AppSpace.screen,
            AppSpace.screen + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            const SectionLabel('Weekly summaries'),
            if (summaries.isEmpty)
              Text(
                'The first one arrives after week 1.',
                style: t.bodyMedium?.copyWith(color: c.muted),
              )
            else
              for (final (row, s) in summaries)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.cardGap),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Week ${row.week} · '
                          '${_dayMonth.format(weekDates(plan, row.week).first)}',
                          style: t.titleMedium,
                        ),
                        const SizedBox(height: AppSpace.s),
                        WeekSummaryView(s),
                      ],
                    ),
                  ),
                ),
            const SectionLabel('Milestones'),
            if (done.isEmpty)
              Text(
                'Week ${plan.milestones.first['week']} is the first milestone.',
                style: t.bodyMedium?.copyWith(color: c.muted),
              )
            else
              for (final m in done)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.cardGap),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Week ${m['week']} result', style: t.titleMedium),
                        const SizedBox(height: AppSpace.s),
                        for (final r in milestoneRowsAt(
                          d,
                          m,
                          weekEnd(plan, m['week'] as int),
                        ))
                          Text(
                            '${r.label} ${r.target}: ${r.current} · '
                            '${switch (r.status) {
                              MilestoneStatus.met => '✓ Met',
                              MilestoneStatus.unknown => 'No data',
                              _ => 'Not met',
                            }}',
                            style: t.bodyMedium,
                          ),
                      ],
                    ),
                  ),
                ),
          ],
        );
      },
    ),
  );
}
