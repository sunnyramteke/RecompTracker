import 'dart:math';

import '../plan/plan.dart';
import 'day_timeline.dart';
import 'plan_clock.dart';

// CONTRACT (base commit): public names shared by US-42/43/48. Bodies owned by US-42.

enum NextUpKind { stop, weighIn, session, meal, checkIn, shopping, item, none }

class NextUp {
  const NextUp(this.kind, {this.item, this.stop, this.title = '', this.minute});
  final NextUpKind kind;
  final TimelineItem? item;

  /// The supplement whose `stopIf` card is active (rule 1).
  final Supplement? stop;
  final String title;
  final int? minute;
}

/// The 7 Next Up rules, first match wins (04 Next Up).
NextUp nextUp({
  required DateTime now,
  required PlanDay day,
  required List<TimelineItem> timeline,
  List<Supplement> activeStops = const [],
  bool checkInDone = false,
  bool shoppingTopUpDue = false,
}) {
  if (activeStops.isNotEmpty) {
    final s = activeStops.first;
    return NextUp(NextUpKind.stop, stop: s, title: 'Stop ${s.name}');
  }
  final nowMin = minuteOf(now);
  // Open = not done or skipped, and not snoozed past [now].
  final open = timeline.where(
    (i) =>
        (i.status == TimelineStatus.current ||
            i.status == TimelineStatus.upcoming) &&
        (i.snoozeUntil == null || !i.snoozeUntil!.isAfter(now)),
  );
  NextUp of(NextUpKind kind, TimelineItem i) =>
      NextUp(kind, item: i, title: i.title, minute: i.minute);

  final weighIn = open.where((i) => i.kind == TimelineKind.weighIn).firstOrNull;
  if (weighIn != null && nowMin < 9 * 60 + 30) {
    return of(NextUpKind.weighIn, weighIn);
  }
  final session = open
      .where((i) => i.kind == TimelineKind.session && i.title != restTitle)
      .firstOrNull;
  // Window: before 09:00, or 2 h from a later (moved) start time.
  if (session != null && nowMin < max(9 * 60, session.minute + 120)) {
    return of(NextUpKind.session, session);
  }
  final meal = open
      .where(
        (i) => i.kind == TimelineKind.meal && (i.minute - nowMin).abs() <= 90,
      )
      .firstOrNull;
  if (meal != null) return of(NextUpKind.meal, meal);
  if (day.isCheckInDay && !checkInDone) {
    return const NextUp(NextUpKind.checkIn, title: 'Check-in');
  }
  if (shoppingTopUpDue) {
    return const NextUp(NextUpKind.shopping, title: 'Fresh top-up');
  }
  // The item due most recently, else the first one still ahead.
  final next =
      open.where((i) => i.status == TimelineStatus.current).lastOrNull ??
      open.firstOrNull;
  return next == null
      ? const NextUp(NextUpKind.none)
      : of(NextUpKind.item, next);
}
