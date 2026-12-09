import 'package:drift/drift.dart';

import 'database.dart';

/// `timeline_log` states (04 Timeline swipes).
enum TimelineMark { done, skipped, snoozed }

/// Today timeline storage (Decision 1). One row per (date, item key).
extension TimelineQueries on AppDatabase {
  Future<void> markTimeline(
    String date,
    String itemKey,
    TimelineMark mark, {
    String? reason,
    DateTime? snoozeUntil,
  }) => into(timelineLog).insertOnConflictUpdate(
    TimelineLogCompanion.insert(
      date: date,
      itemKey: itemKey,
      state: mark.name,
      reason: Value(reason),
      snoozeUntil: Value(snoozeUntil),
    ),
  );

  Future<void> clearTimeline(String date, String itemKey) => (delete(
    timelineLog,
  )..where((t) => t.date.equals(date) & t.itemKey.equals(itemKey))).go();

  Stream<List<TimelineLogData>> watchTimeline(String date) =>
      (select(timelineLog)..where((t) => t.date.equals(date))).watch();

  Future<List<TimelineLogData>> timelineFor(String date) =>
      (select(timelineLog)..where((t) => t.date.equals(date))).get();

  /// Skip reasons from [from] to [to] inclusive, for the sick-day streak rule (US-45).
  Future<List<TimelineLogData>> skipsBetween(String from, String to) =>
      (select(timelineLog)..where(
            (t) =>
                t.state.equals(TimelineMark.skipped.name) &
                t.date.isBetweenValues(from, to),
          ))
          .get();

  /// The stored row for one item, or null (capture before a change, for undo).
  Future<TimelineLogData?> timelineRow(String date, String itemKey) =>
      (select(timelineLog)
            ..where((t) => t.date.equals(date) & t.itemKey.equals(itemKey)))
          .getSingleOrNull();

  /// Undo: put back exactly [previous] (null = no row).
  Future<void> restoreTimeline(
    String date,
    String itemKey,
    TimelineLogData? previous,
  ) async {
    if (previous == null) return clearTimeline(date, itemKey);
    await into(timelineLog).insertOnConflictUpdate(previous);
  }

  /// Moves [itemKey] later by [minutes] (a multiple of 30) from its current
  /// snooze, or from [planned] if not snoozed. Total snooze is capped at 180 min.
  Future<DateTime> snoozeTimeline(
    String date,
    String itemKey,
    DateTime planned, {
    int minutes = 30,
  }) async {
    if (minutes <= 0 || minutes % 30 != 0) {
      throw ArgumentError.value(minutes, 'minutes', 'must be a multiple of 30');
    }
    final row = await timelineRow(date, itemKey);
    final base = row?.state == TimelineMark.snoozed.name
        ? row!.snoozeUntil ?? planned
        : planned;
    final until = base.add(Duration(minutes: minutes));
    if (until.difference(planned).inMinutes > 180) {
      throw StateError('Snooze is capped at 180 minutes');
    }
    await markTimeline(date, itemKey, TimelineMark.snoozed, snoozeUntil: until);
    return until;
  }

  /// Skip with an optional reason of at most 80 characters (blank = none).
  Future<void> skipTimeline(String date, String itemKey, {String? reason}) {
    final r = reason?.trim();
    if (r != null && r.length > 80) {
      throw ArgumentError.value(reason, 'reason', 'max 80 characters');
    }
    return markTimeline(
      date,
      itemKey,
      TimelineMark.skipped,
      reason: r == null || r.isEmpty ? null : r,
    );
  }
}
