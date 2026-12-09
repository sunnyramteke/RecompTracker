import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/app.dart';
import '../../app/providers.dart';
import '../../content/content.dart';
import '../../engine/batch_cook.dart';
import '../../engine/plan_clock.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';

final _dayMonth = DateFormat('d MMM');

String _qty(num q) =>
    q == q.roundToDouble() ? '${q.round()}' : q.toStringAsFixed(1);

/// Sunday batch-cook plan (02 D, US-39). Route /food/batch.
class BatchCookScreen extends ConsumerWidget {
  const BatchCookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: const GlassAppBar(title: 'Batch cook'),
    body: PlanBuilder(
      builder: (context, plan) => ref
          .watch(contentProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => EmptyState(
              icon: Icons.error_outline,
              message: 'Content could not be loaded\n\n$e',
            ),
            data: (c) => _body(context, ref, plan, c.recipes),
          ),
    ),
  );

  Widget _body(BuildContext context, WidgetRef ref, Plan plan, Recipes r) {
    final week = batchWeek(planDay(plan, ref.watch(todayProvider)));
    final start = plan.startDate.add(Duration(days: (week - 1) * 7));
    final end = start.add(const Duration(days: 6));
    final items = batchCook(plan, r, week);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.screen,
        AppSpace.screen,
        AppSpace.screen,
        AppSpace.screen + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Text(
          'Batch cook for ${_dayMonth.format(start)} – ${_dayMonth.format(end)}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(
          'Week $week',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.of(context).muted),
        ),
        const SizedBox(height: AppSpace.m),
        if (items.isEmpty)
          const EmptyState(
            icon: Icons.kitchen,
            message: 'Nothing to batch-cook this week',
          ),
        for (final b in items)
          AppCard(
            onTap: () => context.push('/food/recipe/${b.recipe.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CategorySwatch(SwatchCategory.food),
                    const SizedBox(width: AppSpace.s),
                    Expanded(
                      child: Text(
                        '${b.recipe.name} × ${b.servings}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                Text(
                  [
                    for (final MapEntry(key: id, value: q) in b.main.entries)
                      '${_qty(q)} ${r.ingredients[id]?.unit ?? ''} ${r.ingredients[id]?.name ?? id}',
                  ].join(' · '),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  b.recipe.batchCook!,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.of(context).muted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
