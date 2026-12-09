import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../engine/day_timeline.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';
import '../meals/meals_screen.dart';
import 'today_actions.dart';
import 'today_next_up.dart';
import 'today_providers.dart';
import 'today_snapshot.dart';

/// "TODAY" label, folded DoneGroup and the card of remaining rows (02 §Layout 5-6).
class TodayTimeline extends ConsumerWidget {
  const TodayTimeline(
    this.plan,
    this.t,
    this.timeline,
    this.currentKey, {
    super.key,
  });
  final Plan plan;
  final TodayDay t;
  final List<TimelineItem> timeline;

  /// The row Next Up points at; else the first remaining row.
  final String? currentKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final label = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: c.muted);
    final done = [
      for (final i in timeline)
        if (i.status == TimelineStatus.done) i,
    ];
    final remaining = [
      for (final i in timeline)
        if (i.status != TimelineStatus.done) i,
    ]..sort((a, b) => displayMinute(a) - displayMinute(b));
    final cur = remaining.any((i) => i.key == currentKey)
        ? currentKey
        : remaining.firstOrNull?.key;
    final swipes =
        int.tryParse(ref.watch(appSettingsProvider)[kSwipeHintCount] ?? '') ??
        0;
    Widget row(TimelineItem i) => _Row(plan, t, i, current: i.key == cur);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('TODAY', style: label?.copyWith(letterSpacing: 1.2)),
            const Spacer(),
            if (swipes < kSwipeHintMax)
              Flexible(
                child: Text(
                  'Swipe a row → done · ← more',
                  style: label,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.s),
        if (done.isNotEmpty) ...[
          DoneGroup(
            titles: [for (final i in done) _shortTitle(i, t)],
            rows: [for (final i in done) row(i)],
          ),
          const SizedBox(height: AppSpace.s),
        ],
        TimelineCard(children: [for (final i in remaining) row(i)]),
      ],
    );
  }
}

String _shortTitle(TimelineItem i, TodayDay t) => itemTitle(i, t);

class _Row extends ConsumerWidget {
  const _Row(this.plan, this.t, this.item, {required this.current});
  final Plan plan;
  final TodayDay t;
  final TimelineItem item;
  final bool current;

  void _open(BuildContext context, WidgetRef ref) => switch (item.kind) {
    TimelineKind.meal when item.mealSlot != null => context.push(
      AppRoutes.foodMeal(item.mealSlot!),
    ),
    TimelineKind.session => openSession(context, ref, t),
    TimelineKind.weighIn => context.push(AppRoutes.log()),
    TimelineKind.mobility => checklistSheet(
      context,
      ref,
      t,
      item.key,
      plan.dailyMobility,
    ),
    _ => null,
  };

  Future<void> _done(BuildContext context, WidgetRef ref) async {
    countSwipe(ref);
    final undo = await markDone(ref, plan, t, item);
    if (context.mounted) {
      showMarkedDoneSnackBar(context, itemTitle(item, t), undo);
    }
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    if (item.status == TimelineStatus.done) {
      await markNotDone(ref, plan, t, item);
    } else {
      final undo = await markDone(ref, plan, t, item);
      if (context.mounted) {
        showMarkedDoneSnackBar(context, itemTitle(item, t), undo);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = dateKey(t.day.date);
    final taken = {
      for (final l in ref.watch(supplementLogsProvider(key)).value ?? const [])
        if (l.taken) l.supplementId,
    };
    final snoozed = item.snoozeUntil != null && !isFinished(item);
    final state = switch (item.status) {
      TimelineStatus.done => TimelineRowState.done,
      TimelineStatus.skipped => TimelineRowState.skipped,
      _ when current => TimelineRowState.current,
      _ when snoozed => TimelineRowState.snoozed,
      _ => TimelineRowState.upcoming,
    };
    final now = ref.watch(nowProvider);
    // Only "now": "in N min" would crowd the row (the Next Up card shows it).
    final meta = switch (state) {
      TimelineRowState.current
          when whenLabel(displayMinute(item), now) == 'now' =>
        'now',
      TimelineRowState.snoozed => '+${snoozedMinutes(item)} min',
      _ => null,
    };
    return TimelineRow(
      title: itemTitle(item, t),
      state: state,
      time: hm(displayMinute(item)),
      meta: meta,
      categoryColor: CategorySwatch.fillOf(
        AppColors.of(context),
        categoryOf(item.kind),
      ),
      chips: [
        for (final s in item.supplements)
          InfoChip(
            s.name.split(RegExp(r'[ -]')).first.toLowerCase(),
            done: taken.contains(s.id),
            onTap: () => ref
                .read(databaseProvider)
                .putSupplement(
                  key,
                  s.id,
                  taken: !taken.contains(s.id),
                  time: taken.contains(s.id)
                      ? null
                      : istTime(ref.read(clockProvider).now()),
                ),
          ),
      ],
      onToggle: () => _toggle(context, ref),
      onDone: () => _done(context, ref),
      onMore: () {
        countSwipe(ref);
        _actions(context, ref);
      },
      onTap: () => _open(context, ref),
    );
  }

  Future<void> _actions(BuildContext context, WidgetRef ref) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => _ActionSheet(
        title: itemTitle(item, t),
        time: hm(displayMinute(item)),
        canSnooze: snoozedMinutes(item) < 180,
        canSwap: item.kind == TimelineKind.meal,
        canMove: item.kind == TimelineKind.session,
      ),
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'snooze':
        final r = await snoozeItem(ref, t, item);
        if (r != null && context.mounted) {
          undoSnackBar(
            context,
            '${itemTitle(item, t)} moved to ${hm(r.$2)}',
            r.$1,
          );
        }
      case 'skip':
        final reason = await showModalBottomSheet<(String?,)>(
          context: context,
          isScrollControlled: true,
          builder: (_) => _SkipSheet(itemTitle(item, t)),
        );
        if (reason == null || !context.mounted) return;
        final undo = await skipItem(ref, t, item, reason: reason.$1);
        if (context.mounted) {
          undoSnackBar(context, '${itemTitle(item, t)} skipped', undo);
        }
      case 'swap':
        final slot = t.menu.firstWhere((s) => s.slot == item.mealSlot);
        final ids = await showDialog<List<String>>(
          context: context,
          builder: (_) => SwapDialog(plan, slot.foodIds),
        );
        if (ids != null) {
          await saveMeal(ref, plan, t.day, slot.slot, swap: Value(ids));
        }
      case 'move':
        moveSessionToNow(ref, dateKey(t.day.date));
    }
  }
}

/// Swipe-left sheet: Snooze 30 min, Skip, Swap meal (food rows), Move session to now.
class _ActionSheet extends StatelessWidget {
  const _ActionSheet({
    required this.title,
    required this.time,
    required this.canSnooze,
    required this.canSwap,
    required this.canMove,
  });
  final String title, time;
  final bool canSnooze, canSwap, canMove;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget button(String id, IconData icon, String label) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s),
      child: AppButton(
        variant: AppButtonVariant.secondary,
        label: label,
        icon: icon,
        onPressed: () => Navigator.pop(context, id),
      ),
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: t.titleMedium)),
                Text(time, style: tabular(t.bodyMedium)),
              ],
            ),
            const SizedBox(height: AppSpace.m),
            if (canSnooze)
              button('snooze', Icons.timer_outlined, 'Snooze 30 min'),
            button('skip', Icons.skip_next_rounded, 'Skip'),
            if (canSwap) button('swap', Icons.swap_horiz_rounded, 'Swap meal'),
            if (canMove)
              button(
                'move',
                Icons.schedule_send_rounded,
                'Move session to now',
              ),
          ],
        ),
      ),
    );
  }
}

/// Optional reason (80 chars). Pops `(reason,)`; a null reason = skip without one.
class _SkipSheet extends StatefulWidget {
  const _SkipSheet(this.title);
  final String title;

  @override
  State<_SkipSheet> createState() => _SkipSheetState();
}

class _SkipSheetState extends State<_SkipSheet> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      AppSpace.l,
      AppSpace.l,
      AppSpace.l,
      AppSpace.l + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Skip ${widget.title}?',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpace.s),
        TextField(
          controller: _reason,
          maxLength: 80,
          decoration: const InputDecoration(labelText: 'Reason (optional)'),
        ),
        const SizedBox(height: AppSpace.s),
        Row(
          children: [
            Expanded(
              child: AppButton(
                variant: AppButtonVariant.secondary,
                label: 'Skip without reason',
                onPressed: () => Navigator.pop(context, (null,)),
              ),
            ),
            const SizedBox(width: AppSpace.s),
            Expanded(
              child: AppButton(
                label: 'Save',
                onPressed: () => Navigator.pop(context, (
                  _reason.text.trim().isEmpty ? null : _reason.text.trim(),
                )),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
