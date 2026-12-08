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
}
