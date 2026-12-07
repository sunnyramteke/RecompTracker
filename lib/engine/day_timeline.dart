import '../core/clock.dart';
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
}) {
  final today = planDateOf(now);
  final nowMin = today.isAfter(day.date)
      ? 24 * 60
      : today.isBefore(day.date)
      ? -1
      : minuteOf(now);
  final items = <TimelineItem>[];

  void add(
    String key,
    TimelineKind kind,
    int minute,
    String title, {
    bool done = false,
    String? subtitle,
    String? mealSlot,
    List<Supplement> supplements = const [],
  }) {
    final mark = logged.marks[key];
    final snooze = mark == 'snoozed' ? logged.snoozes[key] : null;
    final status = done || mark == 'done'
        ? TimelineStatus.done
        : mark == 'skipped'
        ? TimelineStatus.skipped
        : minute <= nowMin && (snooze == null || !snooze.isAfter(now))
        ? TimelineStatus.current
        : TimelineStatus.upcoming;
    items.add(
      TimelineItem(
        key: key,
        kind: kind,
        minute: minute,
        title: title,
        subtitle: subtitle,
        status: status,
        mealSlot: mealSlot,
        supplements: supplements,
        skipReason: mark == 'skipped' ? logged.skipReasons[key] : null,
        snoozeUntil: snooze,
      ),
    );
  }

  for (final m in menu) {
    add(
      'meal:${m.slot}',
      m.items.isEmpty ? TimelineKind.water : TimelineKind.meal,
      _minute(m.time),
      m.items.isEmpty
          ? '300 ml water'
          : m.items.map((i) => i.food.name).join(' · '),
      done: logged.eatenSlots.contains(m.slot),
      mealSlot: m.slot,
      supplements: [
        for (final s in supplements)
          if ((_withMeal[s.id] ?? const ['bf']).contains(m.slot)) s,
      ],
    );
  }

  // Before start / after week 52: meals only (04 Edge cases).
  if (day.status == PlanStatus.active) {
    add(
      'weighin',
      TimelineKind.weighIn,
      wakeMinute ?? 6 * 60,
      'Water + weigh-in',
      done: logged.weightLogged && logged.wakingHrLogged,
    );
    final rest =
        session.parts.isEmpty || session.parts.any((p) => p.token == 'REST');
    add(
      'session',
      TimelineKind.session,
      sessionMinute,
      rest ? restTitle : session.parts.map(_partTitle).join(' + '),
      done: logged.sessionDone,
    );
    for (final h in [14, 20]) {
      final key = h == 14 ? 'walk:14:00' : 'walk:20:30';
      final before = logged.stepsByHour[h], after = logged.stepsByHour[h + 1];
      add(
        key,
        TimelineKind.walk,
        h == 14 ? 14 * 60 : 20 * 60 + 30,
        '10-min walk',
        done: before != null && after != null && after - before >= 800,
      );
    }
    add(
      'mobility',
      TimelineKind.mobility,
      mobilityMinute,
      'Mobility',
      done: logged.mobilityDone,
    );
    add(
      'winddown',
      TimelineKind.windDown,
      classNight ? 23 * 60 : 22 * 60 + 15,
      'Wind-down',
    );
  }
  // Stable sort: equal minutes keep insertion order.
  return [
    for (final e
        in items.indexed.toList()..sort(
          (a, b) => a.$2.minute != b.$2.minute
              ? a.$2.minute - b.$2.minute
              : a.$1 - b.$1,
        ))
      e.$2,
  ];
}

/// Session row title on rest days (04 Edge cases).
const restTitle = 'Rest + 30-min yoga';

/// Minutes after midnight of [instant] in Asia/Kolkata.
int minuteOf(DateTime instant) {
  final ist = instant.toUtc().add(const Duration(hours: 5, minutes: 30));
  return ist.hour * 60 + ist.minute;
}

int _minute(String hhmm) {
  final [h, m] = hhmm.split(':').map(int.parse).toList();
  return h * 60 + m;
}

/// Meal slots each supplement is taken with (SPEC §5.8, `timingOverride`).
/// Whey is part of the menu itself; anything not listed goes with breakfast.
const _withMeal = {
  'whey': <String>[],
  'creatine': ['bf'],
  'shilajit': ['lunch', 'dinner'],
  'isabgol': ['late'],
  'omega3': ['lunch'],
  'ashwagandha': ['bf', 'dinner'], // 300 mg twice a day
};

String _partTitle(SessionPart p) => switch (p) {
  WorkoutPart(:final workout) => workout.name,
  RunPart(:final run) => run.description,
  WalkPart(:final minutes) => '$minutes-min walk',
  ChecklistPart(:final title) => title,
  ActivityPart(:final label) => label,
  UnknownPart(:final token) => token,
};
