import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../data/timeline_queries.dart';
import '../../engine/day_timeline.dart';
import '../../engine/schedule_resolver.dart';
import '../../plan/plan.dart';
import '../food/meal_detail_screen.dart' show slotNames;
import '../meals/meals_screen.dart';
import 'today_providers.dart';
import 'today_snapshot.dart';

String hm(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

bool restDay(TodaySession s) =>
    !s.parts.any((p) => p is WorkoutPart || p is RunPart || p is ActivityPart);

/// The row title: slot name for meals, "Rest + 30-min yoga" on rest days (02 Edge cases).
String itemTitle(TimelineItem item, TodayDay t) {
  if (item.kind == TimelineKind.meal && item.mealSlot != null) {
    return slotNames[item.mealSlot] ?? item.title;
  }
  return item.kind == TimelineKind.session &&
          restDay(t.session) &&
          t.session.token.contains('YOGA')
      ? 'Rest + 30-min yoga'
      : item.title;
}

/// Dishes of a meal, " · " separated (the engine's meal title); null for other kinds.
String? itemSubtitle(TimelineItem item) =>
    item.kind == TimelineKind.meal ? item.title : item.subtitle;

/// Minute the row shows: the snoozed time if snoozed, else the planned time.
int displayMinute(TimelineItem i) =>
    i.snoozeUntil == null ? i.minute : minuteOf(i.snoozeUntil!);

/// The instant of [minute] (IST) on plan date [date].
DateTime plannedAt(DateTime date, int minute) => date
    .add(Duration(minutes: minute))
    .subtract(const Duration(hours: 5, minutes: 30));

bool isFinished(TimelineItem i) =>
    i.status == TimelineStatus.done || i.status == TimelineStatus.skipped;

/// Opens the session: the player, the run screen, or the checklist (rest day yoga).
void openSession(BuildContext context, WidgetRef ref, TodayDay t) {
  final parts = t.session.parts;
  final workout = parts.whereType<WorkoutPart>().firstOrNull;
  final run = parts.whereType<RunPart>().firstOrNull?.run;
  if (workout != null) return context.go('/today/workout/${workout.token}');
  if (run != null) {
    return context.go(
      Uri(
        path: '/today/run',
        queryParameters: {
          'kind': run.kind.name,
          'set': run.description,
          if (run.orSport) 'sport': '1',
        },
      ).toString(),
    );
  }
  checklistSheet(context, ref, t, 'session', [
    for (final p in parts.whereType<ChecklistPart>()) ...p.items,
  ]);
}

/// A checklist sheet (yoga, mobility); "Done" ticks the timeline row.
void checklistSheet(
  BuildContext context,
  WidgetRef ref,
  TodayDay t,
  String itemKey,
  List<String> items,
) => showModalBottomSheet<void>(
  context: context,
  builder: (sheet) => SafeArea(
    child: ListView(
      shrinkWrap: true,
      children: [
        for (final i in items)
          ListTile(
            leading: const Icon(Icons.check_box_outline_blank),
            title: Text(i),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: () {
                markTimelineItem(
                  ref,
                  dateKey(t.day.date),
                  itemKey,
                  TimelineMark.done,
                );
                Navigator.pop(sheet);
              },
              child: const Text('Done'),
            ),
          ),
        ),
      ],
    ),
  ),
);

/// Counts a completed swipe; the hint hides after [kSwipeHintMax].
void countSwipe(WidgetRef ref) {
  final n = int.tryParse(ref.read(appSettingsProvider)[kSwipeHintCount] ?? '');
  ref
      .read(appSettingsProvider.notifier)
      .put(kSwipeHintCount, '${(n ?? 0) + 1}');
}

Future<void> markTimelineItem(
  WidgetRef ref,
  String date,
  String itemKey,
  TimelineMark mark, {
  String? reason,
}) async {
  final db = ref.read(databaseProvider);
  await (mark == TimelineMark.skipped
      ? db.skipTimeline(date, itemKey, reason: reason)
      : db.markTimeline(date, itemKey, mark));
  ref.invalidate(todayLogsProvider(date));
}

typedef Undo = Future<void> Function();

/// Marks [item] done: meal -> eaten, water slot -> +300 ml, plus `timeline_log`
/// (02 Row states). Returns the undo, which restores exactly the previous state.
Future<Undo> markDone(
  WidgetRef ref,
  Plan plan,
  TodayDay t,
  TimelineItem item,
) async {
  final db = ref.read(databaseProvider);
  final key = dateKey(t.day.date);
  final prev = await db.timelineRow(key, item.key);
  final slot = item.mealSlot;
  final wasEaten = item.status == TimelineStatus.done;
  if (item.kind == TimelineKind.meal && slot != null) {
    await saveMeal(ref, plan, t.day, slot, eaten: true);
  }
  if (item.kind == TimelineKind.water) {
    await db.addToDaily(key, db.dailyLog.waterL, 0.3);
  }
  await markTimelineItem(ref, key, item.key, TimelineMark.done);
  return () async {
    await db.restoreTimeline(key, item.key, prev);
    if (item.kind == TimelineKind.meal && slot != null) {
      await saveMeal(ref, plan, t.day, slot, eaten: wasEaten);
    }
    if (item.kind == TimelineKind.water) {
      await db.addToDaily(key, db.dailyLog.waterL, -0.3);
    }
    ref.invalidate(todayLogsProvider(key));
  };
}

/// State-button toggle back to not done (a meal is un-eaten too).
Future<void> markNotDone(
  WidgetRef ref,
  Plan plan,
  TodayDay t,
  TimelineItem item,
) async {
  final db = ref.read(databaseProvider);
  final key = dateKey(t.day.date);
  final slot = item.mealSlot;
  if (item.kind == TimelineKind.meal && slot != null) {
    await saveMeal(ref, plan, t.day, slot, eaten: false);
  }
  if (item.kind == TimelineKind.water) {
    await db.addToDaily(key, db.dailyLog.waterL, -0.3);
  }
  await db.clearTimeline(key, item.key);
  ref.invalidate(todayLogsProvider(key));
}

/// Total snooze already applied to [item], in minutes.
int snoozedMinutes(TimelineItem i) =>
    i.snoozeUntil == null ? 0 : displayMinute(i) - i.minute;

/// Snooze +30 min; null when the 180 min cap is reached. Returns the undo and the new time.
Future<(Undo, int)?> snoozeItem(
  WidgetRef ref,
  TodayDay t,
  TimelineItem item,
) async {
  if (snoozedMinutes(item) >= 180) return null;
  final db = ref.read(databaseProvider);
  final key = dateKey(t.day.date);
  final prev = await db.timelineRow(key, item.key);
  final until = await db.snoozeTimeline(
    key,
    item.key,
    plannedAt(t.day.date, item.minute),
  );
  ref.invalidate(todayLogsProvider(key));
  return (
    () async {
      await db.restoreTimeline(key, item.key, prev);
      ref.invalidate(todayLogsProvider(key));
    },
    minuteOf(until),
  );
}

/// Skip with an optional reason; returns the undo.
Future<Undo> skipItem(
  WidgetRef ref,
  TodayDay t,
  TimelineItem item, {
  String? reason,
}) async {
  final db = ref.read(databaseProvider);
  final key = dateKey(t.day.date);
  final prev = await db.timelineRow(key, item.key);
  await markTimelineItem(
    ref,
    key,
    item.key,
    TimelineMark.skipped,
    reason: reason,
  );
  return () async {
    await db.restoreTimeline(key, item.key, prev);
    ref.invalidate(todayLogsProvider(key));
  };
}

/// "Move session to now" (02 Edge cases).
void moveSessionToNow(WidgetRef ref, String key) => ref
    .read(appSettingsProvider.notifier)
    .put(kSessionMoved, '$key ${istTime(ref.read(clockProvider).now())}');

void undoSnackBar(BuildContext context, String text, Undo undo) =>
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(label: 'Undo', onPressed: undo),
        ),
      );

void infoSnackBar(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          duration: const Duration(milliseconds: 2500),
        ),
      );
