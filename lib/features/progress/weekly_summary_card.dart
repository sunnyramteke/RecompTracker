import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../engine/weekly_summary.dart';
import '../../ui/ui.dart';
import 'progress_providers.dart';

/// Monday card on Today with last week's summary until dismissed (06, US-44).
class WeeklySummaryTodayCard extends ConsumerWidget {
  const WeeklySummaryTodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    if (today.weekday != DateTime.monday) return const SizedBox.shrink();
    final plan = ref.watch(planProvider).value;
    final list = ref.watch(weeklySummariesProvider).value;
    if (plan == null || list == null) return const SizedBox.shrink();
    // The plan week that just ended.
    final week = today.difference(plan.startDate).inDays ~/ 7;
    final row = list
        .where((e) => e.$1.week == week && !e.$1.dismissed)
        .firstOrNull;
    if (row == null) return const SizedBox.shrink();
    return AppCard(
      accent: Theme.of(context).colorScheme.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Week $week summary',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpace.xs),
          Text('Focus next week: ${row.$2.focus}'),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpace.xl),
                    child: WeekSummaryView(row.$2),
                  ),
                ),
                child: const Text('Details'),
              ),
              TextButton(
                onPressed: () async {
                  await ref.read(databaseProvider).dismissWeeklySummary(week);
                  ref.invalidate(weeklySummariesProvider);
                },
                child: const Text('Dismiss'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The summary's lines, highlight and one focus.
class WeekSummaryView extends StatelessWidget {
  const WeekSummaryView(this.s, {super.key});
  final WeekSummary s;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, text) in s.lines)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.xs),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$label  ', style: t.labelLarge),
                  TextSpan(text: text, style: tabular(t.bodyMedium)),
                ],
              ),
            ),
          ),
        if (s.highlight != null) ...[
          const SizedBox(height: AppSpace.xs),
          BadgeChip(s.highlight!, color: context.accents.success),
        ],
        const SizedBox(height: AppSpace.s),
        Text('Focus next week: ${s.focus}', style: t.titleSmall),
      ],
    );
  }
}
