import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/app.dart';
import '../../app/providers.dart';
import '../../content/content.dart';
import '../../engine/batch_cook.dart';
import '../../engine/plan_clock.dart';
import '../../engine/recipe_filters.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';

const _thisWeek = 'This week';
const _mealTimes = {
  RecipeFilter.breakfast,
  RecipeFilter.lunch,
  RecipeFilter.dinner,
  RecipeFilter.snack,
};
final _chipLabels = [_thisWeek, ...recipeFilterLabels.values];

/// Recipes segment of Food home (05 Recipes view). Body only: the host owns the top bar.
class RecipesView extends ConsumerStatefulWidget {
  const RecipesView({super.key});

  @override
  ConsumerState<RecipesView> createState() => _RecipesViewState();
}

class _RecipesViewState extends ConsumerState<RecipesView> {
  final _search = TextEditingController();
  String? _chip = _thisWeek; // null = all recipes

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PlanBuilder(
    builder: (context, plan) => ref
        .watch(contentProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => EmptyState(
            icon: Icons.error_outline,
            message: 'Content could not be loaded\n\n$e',
          ),
          data: (c) => _body(context, plan, c.recipes),
        ),
  );

  Widget _body(BuildContext context, Plan plan, Recipes r) {
    final day = planDay(plan, ref.watch(todayProvider));
    final thisWeek = recipesThisWeek(plan, r, day.week < 1 ? 1 : day.week);
    final filter = {
      for (final e in recipeFilterLabels.entries) e.value: e.key,
    }[_chip];
    final shown = [
      for (final x in filterRecipes(
        plan,
        r,
        query: _search.text,
        filters: {?filter},
      ))
        if (_chip != _thisWeek || thisWeek.contains(x.id)) x,
    ];
    final batchWk = batchWeek(day);
    final batchN = batchCook(plan, r, batchWk).length;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.screen,
        MediaQuery.paddingOf(context).top + AppSpace.s,
        AppSpace.screen,
        AppSpace.screen + pillClearance(context),
      ),
      children: [
        SearchField(
          controller: _search,
          hint: 'Search recipes',
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpace.m),
        ChipRow(
          options: _chipLabels,
          selected: _chip,
          onSelected: (v) => setState(() => _chip = v),
        ),
        const SizedBox(height: AppSpace.m),
        _BatchCard(plan, batchWk, batchN),
        const SizedBox(height: AppSpace.m),
        if (shown.isEmpty)
          const EmptyState(icon: Icons.search_off, message: 'No recipes match')
        else
          ListCard(children: [for (final x in shown) _RecipeRow(plan, r, x)]),
      ],
    );
  }
}

class _BatchCard extends StatelessWidget {
  const _BatchCard(this.plan, this.week, this.count);
  final Plan plan;
  final int week, count;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final start = plan.startDate.add(Duration(days: (week - 1) * 7));
    final end = start.add(const Duration(days: 6));
    final range = start.month == end.month
        ? '${start.day}–${DateFormat('d MMM').format(end)}'
        : '${DateFormat('d MMM').format(start)} – ${DateFormat('d MMM').format(end)}';
    return Material(
      color: c.surface2,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/food/batch'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.l),
            child: Row(
              children: [
                const CategorySwatch(SwatchCategory.food),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sunday batch cook',
                        style: t.titleMedium?.copyWith(color: c.ink),
                      ),
                      Text(
                        'For $range · $count recipes',
                        style: tabular(t.bodyMedium?.copyWith(color: c.muted)),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecipeRow extends StatelessWidget {
  const _RecipeRow(this.plan, this.r, this.x);
  final Plan plan;
  final Recipes r;
  final Recipe x;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final times = [
      for (final f in _mealTimes)
        if (recipeMealTimes(plan, r, x).contains(f)) recipeFilterLabels[f]!,
    ].join(' · ');
    return InkWell(
      onTap: () => context.push('/food/recipe/${x.id}'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.l,
            vertical: AppSpace.s,
          ),
          child: Row(
            children: [
              const CategorySwatch(SwatchCategory.food),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(x.name, style: t.bodyLarge?.copyWith(color: c.ink)),
                    if (times.isNotEmpty)
                      Text(
                        times,
                        style: t.bodyMedium?.copyWith(color: c.muted),
                      ),
                  ],
                ),
              ),
              if (x.timeMin != null) ...[
                const SizedBox(width: AppSpace.m),
                Text(
                  '${x.timeMin} min',
                  style: tabular(t.bodyMedium?.copyWith(color: c.muted)),
                ),
              ],
              Icon(Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}
