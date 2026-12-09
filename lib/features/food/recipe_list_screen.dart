import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app.dart';
import '../../app/providers.dart';
import '../../content/content.dart';
import '../../engine/plan_clock.dart';
import '../../engine/recipe_filters.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';

const _mealTimes = {
  RecipeFilter.breakfast,
  RecipeFilter.lunch,
  RecipeFilter.dinner,
  RecipeFilter.snack,
};

/// Recipe list (02 C, US-39). Route /food/recipes.
class RecipeListScreen extends ConsumerStatefulWidget {
  const RecipeListScreen({super.key});

  @override
  ConsumerState<RecipeListScreen> createState() => _RecipeListState();
}

class _RecipeListState extends ConsumerState<RecipeListScreen> {
  String _query = '';
  final _filters = <RecipeFilter>{};

  void _toggle(RecipeFilter f, bool on) => setState(() {
    // one meal time at a time; batch and quick combine with it
    if (_mealTimes.contains(f)) _filters.removeAll(_mealTimes);
    if (on) {
      _filters.add(f);
    } else {
      _filters.remove(f);
    }
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Recipes')),
    body: PlanBuilder(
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
    ),
  );

  Widget _body(BuildContext context, Plan plan, Recipes r) {
    final week = planDay(plan, ref.watch(todayProvider)).week;
    final thisWeek = recipesThisWeek(plan, r, week < 1 ? 1 : week);
    final shown = filterRecipes(plan, r, query: _query, filters: _filters);
    final first = shown.where((x) => thisWeek.contains(x.id)).toList();
    final rest = shown.where((x) => !thisWeek.contains(x.id)).toList();
    final accent = AppColors.of(context).food;

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.screen,
        AppSpace.l,
        AppSpace.screen,
        AppSpace.xs,
      ),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
    Widget tile(Recipe x) => ListTile(
      leading: Icon(Icons.restaurant_menu, color: accent),
      title: Text(x.name),
      subtitle: Text(
        [
          if (x.timeMin != null) '⏱ ${x.timeMin} min',
          if (x.batchCook != null) 'Batch-cookable',
        ].join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/food/recipe/${x.id}'),
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpace.screen),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search recipes',
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
          child: Row(
            children: [
              for (final MapEntry(key: f, value: label)
                  in recipeFilterLabels.entries)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpace.s),
                  child: SelectChip(
                    label: label,
                    selected: _filters.contains(f),
                    onTap: () => _toggle(f, !_filters.contains(f)),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? const EmptyState(
                  icon: Icons.search_off,
                  message: 'No recipes match',
                )
              : ListView(
                  children: [
                    if (first.isNotEmpty) ...[
                      header('This week'),
                      ...first.map(tile),
                    ],
                    if (rest.isNotEmpty) ...[
                      header('Other recipes'),
                      ...rest.map(tile),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
