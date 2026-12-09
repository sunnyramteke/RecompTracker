import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app.dart';
import '../../app/routes.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart' show dateKey;
import '../../engine/nutrition.dart';
import '../../engine/plan_clock.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';
import '../meals/meals_screen.dart';
import '../today/today_actions.dart' show undoSnackBar;
import '../today/today_providers.dart' show todaySnapshotProvider;

/// Slot names from the plan's meal timing table.
const slotNames = {
  'pre': 'On waking',
  'bf': 'Breakfast',
  'mm': 'Mid-morning',
  'lunch': 'Lunch',
  'eve': 'Evening snack',
  'dinner': 'Dinner',
  'late': 'After class',
};

/// Meal detail (05, restyled 02 A). Route /food/meal/:slot.
class MealDetailScreen extends StatelessWidget {
  const MealDetailScreen(this.slot, {super.key});
  final String slot;

  @override
  Widget build(BuildContext context) =>
      PlanBuilder(builder: (context, plan) => _MealDetail(plan, slot));
}

class _MealDetail extends ConsumerWidget {
  const _MealDetail(this.plan, this.slotId);
  final Plan plan;
  final String slotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = planDay(plan, ref.watch(todayProvider));
    final rows =
        ref.watch(mealLogsProvider(dateKey(day.date))).value ?? const [];
    final slot = day.status == PlanStatus.active
        ? menuFor(
            plan,
            day,
            swaps: swapsOf(rows),
          ).where((s) => s.slot == slotId).firstOrNull
        : null;
    final name = slotNames[slotId] ?? slotId;
    if (slot == null) {
      return Scaffold(
        appBar: AppBar(title: Text(name)),
        body: const EmptyState(
          icon: Icons.restaurant,
          message: 'No meal plan today',
        ),
      );
    }
    final foods = ref.watch(contentProvider).value?.recipes.foods ?? const {};
    final eaten = eatenOf(rows).contains(slotId);
    final m = slot.macros;
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final supps =
        ref
            .watch(todaySnapshotProvider)
            .value
            ?.timeline
            .where((i) => i.mealSlot == slotId)
            .expand((i) => i.supplements)
            .toList() ??
        const <Supplement>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpace.l),
            child: Center(
              child: Text(
                slot.swapped ? '${slot.time} · Swapped' : slot.time,
                style: tabular(text.bodyMedium?.copyWith(color: c.muted)),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.screen,
          AppSpace.s,
          AppSpace.screen,
          AppSpace.screen + pillClearance(context),
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpace.l),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${m.kcal.round()} kcal', style: AppText.statValue),
                Text(
                  '${m.proteinG.round()} g protein · ${m.carbG.round()} g carbs · '
                  '${m.fatG.round()} g fat',
                  style: tabular(text.bodyMedium?.copyWith(color: c.muted)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.cardGap),
          ListCard(
            children: [
              if (slot.items.isEmpty) const ListRow(title: '300 ml water'),
              for (final item in slot.items)
                _DishRow(
                  item,
                  foods[item.foodId]?.recipeId,
                  foods[item.foodId]?.prep,
                ),
              for (final s in supps)
                ListRow(
                  title: s.name,
                  subtitle: s.dose,
                  trailing: eaten ? '✓' : null,
                ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  large: true,
                  variant: AppButtonVariant.secondary,
                  icon: Icons.swap_horiz,
                  label: 'Swap an item',
                  onPressed: () async {
                    final ids = await showDialog<List<String>>(
                      context: context,
                      builder: (_) => SwapDialog(plan, slot.foodIds),
                    );
                    if (ids != null) {
                      await saveMeal(ref, plan, day, slotId, swap: Value(ids));
                    }
                  },
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: eaten
                    ? AppButton(
                        large: true,
                        variant: AppButtonVariant.secondary,
                        label: 'Eaten ✓ · Undo',
                        onPressed: () => unmarkMeal(ref, plan, day, slotId),
                      )
                    : AppButton(
                        large: true,
                        icon: Icons.check,
                        label: 'Mark eaten',
                        onPressed: () async {
                          final undo = await markMealEaten(
                            ref,
                            plan,
                            day,
                            slotId,
                          );
                          if (context.mounted) {
                            undoSnackBar(context, '$name eaten', undo);
                          }
                        },
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A food with a recipe opens it; one without shows "no recipe".
class _DishRow extends StatelessWidget {
  const _DishRow(this.item, this.recipeId, this.prep);
  final MenuItem item;
  final String? recipeId;
  final String? prep;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final f = item.food;
    final n = item.count;
    final sub = [
      '${(f.kcal * n).round()} kcal · ${(f.proteinG * n).round()} g protein',
      ?prep,
      if (recipeId == null) 'no recipe',
    ].join(' · ');
    return InkWell(
      onTap: recipeId == null
          ? null
          : () => context.push(AppRoutes.foodRecipe(recipeId!)),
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
                    Text(
                      n > 1 ? '$n × ${f.name}' : f.name,
                      style: t.bodyLarge?.copyWith(color: c.ink),
                    ),
                    Text(
                      sub,
                      style: tabular(t.bodyMedium?.copyWith(color: c.muted)),
                    ),
                  ],
                ),
              ),
              if (recipeId != null)
                Icon(Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}
