import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart' show dateKey;
import '../../engine/nutrition.dart';
import '../../engine/plan_clock.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';
import '../meals/meals_screen.dart';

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

/// Meal detail (02 A, US-38). Route /food/meal/:slot.
class MealDetailScreen extends StatelessWidget {
  const MealDetailScreen(this.slot, {super.key});
  final String slot;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(slotNames[slot] ?? slot)),
    body: PlanBuilder(builder: (context, plan) => _MealDetail(plan, slot)),
  );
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
    if (slot == null) {
      return const EmptyState(
        icon: Icons.restaurant,
        message: 'No meal plan today',
      );
    }
    final foods = ref.watch(contentProvider).value?.recipes.foods ?? const {};
    final eaten = eatenOf(rows).contains(slotId);
    final m = slot.macros;
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: EdgeInsets.fromLTRB(AppSpace.screen, AppSpace.screen,
          AppSpace.screen, AppSpace.screen + pillClearance(context)),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                slot.swapped ? '${slot.time} · Swapped' : slot.time,
                style: text.titleMedium,
              ),
            ),
            Text('${m.kcal.round()} kcal', style: tabular(text.titleMedium)),
          ],
        ),
        Text(
          '${m.proteinG.round()} g protein · ${m.carbG.round()} g carbs · '
          '${m.fatG.round()} g fat',
          style: text.bodyLarge,
        ),
        const Divider(height: AppSpace.xl),
        if (slot.items.isEmpty) const ListTile(title: Text('300 ml water')),
        for (final item in slot.items)
          _ItemTile(
            item,
            foods[item.foodId]?.recipeId,
            foods[item.foodId]?.prep,
          ),
        const Divider(height: AppSpace.xl),
        Wrap(
          spacing: AppSpace.m,
          runSpacing: AppSpace.s,
          alignment: WrapAlignment.spaceBetween,
          children: [
            AppButton(
              icon: Icons.swap_horiz,
              variant: AppButtonVariant.secondary,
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
            AppButton(
              icon: eaten ? Icons.check_circle : Icons.check,
              label: eaten ? 'Eaten' : 'Mark eaten',
              onPressed: () => saveMeal(ref, plan, day, slotId, eaten: !eaten),
            ),
          ],
        ),
      ],
    );
  }
}

/// A food with a recipe opens it; one without shows its prep note inline.
class _ItemTile extends StatelessWidget {
  const _ItemTile(this.item, this.recipeId, this.prep);
  final MenuItem item;
  final String? recipeId;
  final String? prep;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(
      item.count > 1 ? '${item.count} × ${item.food.name}' : item.food.name,
    ),
    subtitle: prep == null ? null : Text(prep!),
    trailing: recipeId == null ? null : const Icon(Icons.chevron_right),
    onTap: recipeId == null
        ? null
        : () => context.push('/food/recipe/$recipeId'),
  );
}
