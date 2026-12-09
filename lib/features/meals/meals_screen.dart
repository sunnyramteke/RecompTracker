import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app.dart';
import '../../app/nav_state.dart';
import '../../app/routes.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../engine/nutrition.dart';
import '../../engine/plan_clock.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';

/// Logged swaps for a day: slot → food ids (SPEC §6 `swapped_food_ids`).
Map<String, List<String>> swapsOf(List<MealLogData> rows) => {
  for (final r in rows)
    if (r.swappedFoodIds != null)
      r.slot: (jsonDecode(r.swappedFoodIds!) as List).cast<String>(),
};

Set<String> eatenOf(List<MealLogData> rows) => {
  for (final r in rows)
    if (r.eaten) r.slot,
};

/// Writes a slot's tick and/or swap ([swap] null value = back to the plan), then
/// refreshes the slot's kcal/protein snapshot and the day's eaten kcal in daily_log.
Future<void> saveMeal(
  WidgetRef ref,
  Plan plan,
  PlanDay day,
  String slot, {
  bool? eaten,
  Value<List<String>?> swap = const Value.absent(),
}) async {
  final db = ref.read(databaseProvider);
  final date = dateKey(day.date);
  await db.putMeal(
    date,
    slot,
    MealLogCompanion(
      eaten: eaten == null ? const Value.absent() : Value(eaten),
      swappedFoodIds: swap.present
          ? Value(swap.value == null ? null : jsonEncode(swap.value))
          : const Value.absent(),
    ),
  );
  final rows = await db.watchMeals(date).first;
  final menu = menuFor(plan, day, swaps: swapsOf(rows));
  final m = menu.firstWhere((s) => s.slot == slot).macros;
  await db.putMeal(
    date,
    slot,
    MealLogCompanion(kcal: Value(m.kcal.round()), proteinG: Value(m.proteinG)),
  );
  await db.upsertDaily(
    date,
    DailyLogCompanion(
      kcal: Value(dayTotals(menu, eaten: eatenOf(rows)).kcal.round()),
    ),
  );
}

String _items(MenuSlot s) => s.items.isEmpty
    ? '300 ml water'
    : s.items
          .map((i) => i.count > 1 ? '${i.count}× ${i.food.name}' : i.food.name)
          .join('\n');

String macrosText(Macros m) =>
    '${m.kcal.round()} kcal · P ${m.proteinG.round()} · C ${m.carbG.round()} · F ${m.fatG.round()} g';

/// A meal slot with its tick box. [detailed] adds macros and the swap controls.
class MealSlotTile extends ConsumerWidget {
  const MealSlotTile(
    this.plan,
    this.day,
    this.slot, {
    super.key,
    required this.eaten,
    this.detailed = false,
  });
  final Plan plan;
  final PlanDay day;
  final MenuSlot slot;
  final bool eaten;
  final bool detailed;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CheckboxListTile(
    dense: !detailed,
    value: eaten,
    onChanged: (v) => saveMeal(ref, plan, day, slot.slot, eaten: v),
    secondary: Text(slot.time),
    title: Text(_items(slot)),
    subtitle: detailed
        ? Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [
              Text(
                '${slot.swapped ? 'Swapped · ' : ''}${macrosText(slot.macros)}',
              ),
              TextButton.icon(
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Swap'),
                onPressed: () async {
                  final ids = await showDialog<List<String>>(
                    context: context,
                    builder: (_) => SwapDialog(plan, slot.foodIds),
                  );
                  if (ids != null) {
                    await saveMeal(ref, plan, day, slot.slot, swap: Value(ids));
                  }
                },
              ),
              if (slot.swapped)
                TextButton(
                  onPressed: () => saveMeal(
                    ref,
                    plan,
                    day,
                    slot.slot,
                    swap: const Value(null),
                  ),
                  child: const Text('Back to plan'),
                ),
              TextButton.icon(
                icon: const Icon(Icons.chevron_right),
                label: const Text('Details'),
                onPressed: () => context.push(AppRoutes.foodMeal(slot.slot)),
              ),
            ],
          )
        : slot.swapped
        ? const Text('Swapped')
        : null,
  );
}

/// Pick foods for a slot; each tap on + adds a serving. Pops the chosen food ids.
class SwapDialog extends ConsumerStatefulWidget {
  const SwapDialog(this.plan, this.initial, {super.key});
  final Plan plan;
  final List<String> initial;

  @override
  ConsumerState<SwapDialog> createState() => _SwapDialogState();
}

class _SwapDialogState extends ConsumerState<SwapDialog> {
  late final _counts = <String, int>{
    for (final id in widget.initial)
      id: widget.initial.where((x) => x == id).length,
  };
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final foods = widget.plan.foods.entries
        .where(
          (e) => e.value.name.toLowerCase().contains(_filter.toLowerCase()),
        )
        .toList();
    final recipes = ref.watch(contentProvider).value?.recipes;
    // 02 Swaps: an option with a recipe shows its cooking time
    String time(String id) {
      final min = recipes?.recipes[recipes.foods[id]?.recipeId]?.timeMin;
      return min == null ? '' : ' · ⏱ $min min';
    }

    final total = sumMacros([
      for (final MapEntry(key: id, value: n) in _counts.entries)
        for (var i = 0; i < n; i++) foodMacros(widget.plan.foods[id]!),
    ]);
    return AlertDialog(
      title: const Text('Swap foods'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Filter',
              ),
              onChanged: (v) => setState(() => _filter = v),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final MapEntry(key: id, value: food) in foods)
                    ListTile(
                      dense: true,
                      title: Text(food.name),
                      subtitle: Text(
                        '${food.kcal.round()} kcal · P ${food.proteinG} g${time(id)}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Remove a serving',
                            icon: const Icon(Icons.remove),
                            onPressed: (_counts[id] ?? 0) == 0
                                ? null
                                : () => setState(
                                    () => _counts.update(id, (n) => n - 1),
                                  ),
                          ),
                          Text('${_counts[id] ?? 0}'),
                          IconButton(
                            tooltip: 'Add a serving',
                            icon: const Icon(Icons.add),
                            onPressed: () => setState(
                              () => _counts.update(
                                id,
                                (n) => n + 1,
                                ifAbsent: () => 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Text(macrosText(total)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, [
            for (final MapEntry(key: id, value: n) in _counts.entries)
              for (var i = 0; i < n; i++) id,
          ]),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

/// Today's menu with macros, ticks, swaps and day totals vs target (SPEC §7 Meals).
class MealsScreen extends StatelessWidget {
  const MealsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Meals'),
      actions: [
        IconButton(
          tooltip: 'Recipes',
          icon: const Icon(Icons.menu_book),
          onPressed: () => selectFoodSegment(context, FoodSegment.recipes),
        ),
        IconButton(
          tooltip: 'Batch cook',
          icon: const Icon(Icons.kitchen),
          onPressed: () => context.push(AppRoutes.foodBatch),
        ),
        IconButton(
          tooltip: 'Shopping',
          icon: const Icon(Icons.shopping_cart),
          onPressed: () => selectFoodSegment(context, FoodSegment.shopping),
        ),
      ],
    ),
    body: PlanBuilder(builder: (context, plan) => _Meals(plan)),
  );
}

class _Meals extends ConsumerWidget {
  const _Meals(this.plan);
  final Plan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = planDay(plan, ref.watch(todayProvider));
    if (day.status != PlanStatus.active) {
      return const Center(child: Text('No meal plan today'));
    }
    final date = dateKey(day.date);
    final rows = ref.watch(mealLogsProvider(date)).value ?? const [];
    final menu = menuFor(plan, day, swaps: swapsOf(rows));
    final eaten = eatenOf(rows);
    final planned = dayTotals(menu), logged = dayTotals(menu, eaten: eaten);
    final target = nutritionTargetFor(plan, day.week);
    final kcal = kcalTarget(
      plan,
      day.week,
      kcalOffset: ref.watch(kcalOffsetProvider),
    );
    final manual = ref.watch(dayLogProvider(date)).value?.proteinHit ?? false;
    final auto = proteinHit(logged.proteinG, target);
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + pillClearance(context)),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Eaten: ${macrosText(logged)}', style: text.titleMedium),
                Text('Planned: ${macrosText(planned)}'),
                Text(
                  'Target: ${kcal.talkToDoctor ? 'talk to your doctor' : '${kcal.kcal} kcal'} · protein ${target.proteinG} g',
                ),
              ],
            ),
          ),
        ),
        CheckboxListTile(
          title: const Text('Protein target hit'),
          subtitle: Text(
            auto ? 'From logged meals' : 'Tick if you hit it another way',
          ),
          value: auto || manual,
          onChanged: auto
              ? null
              : (v) => ref
                    .read(databaseProvider)
                    .upsertDaily(date, DailyLogCompanion(proteinHit: Value(v))),
        ),
        for (final slot in menu)
          MealSlotTile(
            plan,
            day,
            slot,
            eaten: eaten.contains(slot.slot),
            detailed: true,
          ),
        for (final line in week31Additions(plan, day.week))
          ListTile(
            dense: true,
            leading: const Icon(Icons.add),
            title: Text(line),
          ),
      ],
    );
  }
}
