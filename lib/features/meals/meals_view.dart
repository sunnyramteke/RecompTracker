import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../data/database.dart' show dateKey;
import '../../data/timeline_queries.dart';
import '../../engine/day_nutrition.dart';
import '../../engine/nutrition.dart';
import '../../engine/plan_clock.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';
import '../food/meal_detail_screen.dart' show slotNames;
import '../today/today_actions.dart' show markTimelineItem, undoSnackBar;
import 'meals_screen.dart';

String _n(num v) => v.round().toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+(?!\d))'),
  (_) => ',',
);

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday', //
];

/// Meals segment of Food home (05 Meals view).
class MealsView extends StatelessWidget {
  const MealsView({super.key});

  @override
  Widget build(BuildContext context) =>
      PlanBuilder(builder: (context, plan) => _Meals(plan));
}

class _Meals extends ConsumerWidget {
  const _Meals(this.plan);
  final Plan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = planDay(plan, ref.watch(todayProvider));
    if (day.status != PlanStatus.active) {
      return const EmptyState(
        icon: Icons.restaurant,
        message: 'No meal plan today',
      );
    }
    final date = dateKey(day.date);
    final rows = ref.watch(mealLogsProvider(date)).value ?? const [];
    final n = dayNutrition(
      plan,
      day,
      swaps: swapsOf(rows),
      eaten: eatenOf(rows),
      skipped: ref.watch(skippedSlotsProvider(date)).value ?? const {},
    );
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final extra = week31Additions(plan, day.week);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.screen,
        MediaQuery.paddingOf(context).top + AppSpace.s,
        AppSpace.screen,
        AppSpace.screen + pillClearance(context),
      ),
      children: [
        _Summary(n),
        SectionLabel(
          "${_weekdays[day.date.weekday - 1]}'s meals",
          trailing: 'tap a meal for details',
        ),
        ListCard(
          children: [
            for (final s in n.slots)
              _SlotRow(s, onLongPress: () => _actions(context, ref, day, s)),
          ],
        ),
        if (extra.isNotEmpty) ...[
          const SectionLabel('From week 31'),
          ListCard(
            children: [
              for (final l in extra)
                Padding(
                  padding: const EdgeInsets.all(AppSpace.l),
                  child: Text(l, style: t.bodyMedium?.copyWith(color: c.ink)),
                ),
            ],
          ),
        ],
      ],
    );
  }

  /// Long-press: Skip or Swap (no Snooze here).
  Future<void> _actions(
    BuildContext context,
    WidgetRef ref,
    PlanDay day,
    SlotRow s,
  ) async {
    final name = slotNames[s.slot] ?? s.slot;
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(name, style: Theme.of(sheet).textTheme.titleLarge),
              const SizedBox(height: AppSpace.m),
              AppButton(
                variant: AppButtonVariant.secondary,
                icon: Icons.skip_next_rounded,
                label: 'Skip',
                onPressed: () => Navigator.pop(sheet, 'skip'),
              ),
              const SizedBox(height: AppSpace.s),
              AppButton(
                variant: AppButtonVariant.secondary,
                icon: Icons.swap_horiz,
                label: 'Swap an item',
                onPressed: () => Navigator.pop(sheet, 'swap'),
              ),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    final key = dateKey(day.date);
    if (choice == 'skip') {
      final db = ref.read(databaseProvider);
      final prev = await db.timelineRow(key, 'meal:${s.slot}');
      await markTimelineItem(ref, key, 'meal:${s.slot}', TimelineMark.skipped);
      if (context.mounted) {
        undoSnackBar(context, '$name skipped', () async {
          await db.restoreTimeline(key, 'meal:${s.slot}', prev);
        });
      }
    } else {
      final rows = ref.read(mealLogsProvider(key)).value ?? const [];
      final slot = menuFor(
        plan,
        day,
        swaps: swapsOf(rows),
      ).firstWhere((m) => m.slot == s.slot);
      final ids = await showDialog<List<String>>(
        context: context,
        builder: (_) => SwapDialog(plan, slot.foodIds),
      );
      if (ids != null) {
        await saveMeal(ref, plan, day, s.slot, swap: Value(ids));
      }
    }
  }
}

class _Summary extends StatelessWidget {
  const _Summary(this.n);
  final DayNutrition n;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final over = n.overBy > 0;
    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: AppSpace.s,
            children: [
              Text(_n(n.leftKcal), style: AppText.statValue),
              Text(
                over
                    ? '${_n(n.overBy)} kcal over plan · ${_n(n.eatenKcal)} of ${_n(n.plannedKcal)} planned'
                    : 'kcal left · ${_n(n.eatenKcal)} of ${_n(n.plannedKcal)} planned',
                style: t.bodyMedium?.copyWith(color: c.muted),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.m),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Macro(
                'Protein',
                n.proteinEatenG,
                n.proteinTargetG,
                n.proteinHit ? c.success : c.food,
                hit: n.proteinHit,
              ),
              const SizedBox(width: AppSpace.m),
              _Macro('Carbs', n.carbsEatenG, n.carbsPlannedG, c.muted),
              const SizedBox(width: AppSpace.m),
              _Macro('Fat', n.fatEatenG, n.fatPlannedG, c.muted),
            ],
          ),
        ],
      ),
    );
  }
}

class _Macro extends StatelessWidget {
  const _Macro(
    this.label,
    this.eaten,
    this.target,
    this.color, {
    this.hit = false,
  });
  final String label;
  final double eaten, target;
  final Color color;
  final bool hit;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final s = Theme.of(context).textTheme.labelSmall;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: s?.copyWith(color: c.muted)),
          Text(
            '${hit ? '✓ ' : ''}${eaten.round()}/${target.round()} g',
            style: tabular(s?.copyWith(color: c.ink)),
          ),
          const SizedBox(height: AppSpace.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: target <= 0 ? 0 : (eaten / target).clamp(0, 1).toDouble(),
              minHeight: 4,
              color: color,
              backgroundColor: c.track,
            ),
          ),
        ],
      ),
    );
  }
}

class _SlotRow extends StatelessWidget {
  const _SlotRow(this.s, {required this.onLongPress});
  final SlotRow s;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final eaten = s.state == SlotState.eaten;
    final current = s.state == SlotState.current;
    final fade = eaten ? 0.62 : 1.0;
    final (icon, color, label) = switch (s.state) {
      SlotState.eaten => (Icons.check_circle_rounded, c.success, 'eaten'),
      SlotState.current => (Icons.radio_button_checked, c.brand, 'current'),
      SlotState.upcoming => (Icons.radio_button_unchecked, c.muted, 'upcoming'),
      SlotState.skipped => (
        Icons.do_not_disturb_on_outlined,
        c.muted,
        'skipped',
      ),
    };
    final name = slotNames[s.slot] ?? s.slot;
    return Semantics(
      label: '$name, $label',
      child: Material(
        color: current ? c.surface2 : c.surface,
        child: InkWell(
          onTap: () => context.push(AppRoutes.foodMeal(s.slot)),
          onLongPress: onLongPress,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.l,
                vertical: AppSpace.s,
              ),
              child: Row(
                children: [
                  Icon(icon, color: color, size: 22),
                  const SizedBox(width: AppSpace.m),
                  SizedBox(
                    width: 44,
                    child: Text(
                      s.time,
                      style: tabular(t.bodyMedium?.copyWith(color: c.muted)),
                    ),
                  ),
                  Expanded(
                    child: Opacity(
                      opacity: fade,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.state == SlotState.skipped
                                ? '$name · Skipped'
                                : name,
                            style: t.bodyLarge?.copyWith(
                              color: c.ink,
                              fontWeight: current ? FontWeight.w500 : null,
                            ),
                          ),
                          Text(
                            s.dishes.join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodyMedium?.copyWith(color: c.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s),
                  Text(
                    s.kcal.round().toString(),
                    style: tabular(t.bodyMedium?.copyWith(color: c.muted)),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
