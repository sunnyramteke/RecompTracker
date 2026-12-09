import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../engine/nutrition.dart';
import '../../engine/plan_clock.dart';
import '../../plan/plan.dart';
import '../../data/timeline_queries.dart';
import '../today/today_actions.dart' show Undo, markTimelineItem;
import '../today/today_providers.dart' show todayLogsProvider;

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

String macrosText(Macros m) =>
    '${m.kcal.round()} kcal · P ${m.proteinG.round()} · C ${m.carbG.round()} · F ${m.fatG.round()} g';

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

/// Slot ids marked skipped in `timeline_log` for [date] (key `meal:<slot>`).
final skippedSlotsProvider = StreamProvider.autoDispose
    .family<Set<String>, String>(
      (ref, date) => ref
          .watch(databaseProvider)
          .watchTimeline(date)
          .map(
            (rows) => {
              for (final r in rows)
                if (r.state == TimelineMark.skipped.name &&
                    r.itemKey.startsWith('meal:'))
                  r.itemKey.substring(5),
            },
          ),
    );

/// Mark a meal eaten: meal log + `timeline_log` done. Returns the undo.
Future<Undo> markMealEaten(
  WidgetRef ref,
  Plan plan,
  PlanDay day,
  String slot,
) async {
  final db = ref.read(databaseProvider);
  final key = dateKey(day.date);
  final item = 'meal:$slot';
  final prev = await db.timelineRow(key, item);
  final was = eatenOf(await db.watchMeals(key).first).contains(slot);
  await saveMeal(ref, plan, day, slot, eaten: true);
  await markTimelineItem(ref, key, item, TimelineMark.done);
  return () async {
    await db.restoreTimeline(key, item, prev);
    await saveMeal(ref, plan, day, slot, eaten: was);
    ref.invalidate(todayLogsProvider(key));
  };
}

/// Back to not eaten (clears the `timeline_log` row too).
Future<void> unmarkMeal(
  WidgetRef ref,
  Plan plan,
  PlanDay day,
  String slot,
) async {
  final key = dateKey(day.date);
  await saveMeal(ref, plan, day, slot, eaten: false);
  await ref.read(databaseProvider).clearTimeline(key, 'meal:$slot');
  ref.invalidate(todayLogsProvider(key));
}
