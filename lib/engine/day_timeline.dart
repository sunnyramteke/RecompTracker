import '../plan/plan.dart';
import 'nutrition.dart';
import 'plan_clock.dart';
import 'schedule_resolver.dart';

// CONTRACT (base commit): public names below are shared by US-42/43/48.
// Bodies are owned by US-42.

enum TimelineKind { weighIn, session, meal, water, walk, mobility, windDown }

enum TimelineStatus { done, skipped, current, upcoming }

/// One row of Today's timeline (04 Timeline).
class TimelineItem {
  const TimelineItem({
    required this.key,
    required this.kind,
    required this.minute,
    required this.title,
    this.subtitle,
    this.status = TimelineStatus.upcoming,
    this.mealSlot,
    this.supplements = const [],
    this.skipReason,
    this.snoozeUntil,
  });

  /// Stable per day: `weighin`, `session`, `meal:<slot>`, `walk:14:00`,
  /// `walk:20:30`, `mobility`, `winddown`. Also the `timeline_log.item_key`.
  final String key;
  final TimelineKind kind;

  /// Minutes after local midnight.
  final int minute;
  final String title;
  final String? subtitle;
  final TimelineStatus status;
  final String? mealSlot;

  /// Supplements taken with this meal (chips inside the meal row).
  final List<Supplement> supplements;
  final String? skipReason;
  final DateTime? snoozeUntil;
}

/// What has been logged for the day; the engine never reads the database.
class DayLogged {
  const DayLogged({
    this.weightLogged = false,
    this.wakingHrLogged = false,
    this.sessionDone = false,
    this.eatenSlots = const {},
    this.marks = const {},
    this.skipReasons = const {},
    this.snoozes = const {},
    this.stepsByHour = const {},
    this.mobilityDone = false,
  });

  final bool weightLogged;
  final bool wakingHrLogged;
  final bool sessionDone;
  final Set<String> eatenSlots;

  /// item key → `done` | `skipped` | `snoozed` from `timeline_log`.
  final Map<String, String> marks;
  final Map<String, String> skipReasons;
  final Map<String, DateTime> snoozes;

  /// Hour of day → steps logged by that hour (walk auto-done rule: +800 in the hour).
  final Map<int, int> stepsByHour;
  final bool mobilityDone;
}

/// Today's timeline in time order, with each item's status at [now].
List<TimelineItem> buildDayTimeline({
  required Plan plan,
  required PlanDay day,
  required TodaySession session,
  required List<MenuSlot> menu,
  required List<Supplement> supplements,
  required DayLogged logged,
  required DateTime now,
  int sessionMinute = 6 * 60 + 30,
  int mobilityMinute = 21 * 60,
  int? wakeMinute,
  bool classNight = false,
}) => throw UnimplementedError('US-42');
