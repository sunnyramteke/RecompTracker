import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/app.dart';
import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../engine/milestone_status.dart';
import '../../ui/ui.dart';
import 'metric_grid.dart';
import 'milestone_card.dart';
import 'progress_providers.dart';
import 'weekly_summary_card.dart';

/// Progress tab root (06): summary, milestone, six tiles, PBs, streaks.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBodyBehindAppBar: true,
    appBar: GlassAppBar(controller: _scroll, title: const _Title()),
    body: PlanBuilder(builder: (context, plan) => _Body(_scroll)),
  );
}

class _Title extends ConsumerWidget {
  const _Title();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(progressHomeProvider)?.week;
    return Row(
      children: [
        Expanded(
          child: Text(
            'Progress',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        if (week != null)
          Text(
            'Week $week of 52',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.of(context).muted),
          ),
      ],
    );
  }
}

final _dayMonth = DateFormat('d MMM');

class _Body extends ConsumerWidget {
  const _Body(this.controller);
  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(progressHomeProvider);
    final d = ref.watch(progressDataProvider).value;
    final stats = ref.watch(progressStatsProvider);
    final plan = ref.watch(planProvider).value;
    if (home == null || d == null || stats == null || plan == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final summaries = ref.watch(weeklySummariesProvider).value ?? const [];
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final names = exerciseNames(plan);
    final pad = MediaQuery.paddingOf(context);
    const gap = SizedBox(height: AppSpace.cardGap);

    return SingleChildScrollView(
      controller: controller,
      padding: EdgeInsets.fromLTRB(
        AppSpace.screen,
        pad.top + kToolbarHeight + AppSpace.s,
        AppSpace.screen,
        pad.bottom + AppSpace.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (summaries.isEmpty) ...[
            Container(
              padding: const EdgeInsets.all(AppSpace.l),
              decoration: BoxDecoration(
                color: c.surface2,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Text(
                firstSummaryText(plan.startDate),
                style: t.bodyMedium,
              ),
            ),
            gap,
          ] else
            const WeeklySummaryCard(),
          if (home.milestone case final m?) ...[MilestoneCard(m), gap],
          const SectionLabel('This week', trailing: 'tap a tile for its chart'),
          MetricGrid(home.tiles),
          const SectionLabel('Personal bests'),
          if (d.pbs.isEmpty)
            Text(
              'None yet: they show up as you beat earlier sets.',
              style: t.bodyMedium?.copyWith(color: c.muted),
            )
          else
            ListCard(
              children: [
                for (final p in d.pbs.reversed.take(5))
                  ListRow(
                    title: pbText(names, p),
                    trailing: _dayMonth.format(parseDate(p.date)),
                  ),
              ],
            ),
          const SectionLabel('Streaks', trailing: 'current · best'),
          ListCard(
            children: [
              for (final MapEntry(key: name, value: s) in stats.streaks.entries)
                ListRow(
                  title: name == 'Logging' ? 'Logging (weight)' : name,
                  trailing:
                      '${s.current} ${name == 'Training' ? 'wk' : 'd'} · ${s.best}',
                ),
            ],
          ),
          TextButton(
            onPressed: () => context.push(AppRoutes.summaries),
            child: const Text('Past weekly summaries'),
          ),
        ],
      ),
    );
  }
}
