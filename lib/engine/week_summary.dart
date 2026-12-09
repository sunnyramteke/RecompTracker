import '../plan/plan.dart';
import 'plan_clock.dart';
import 'schedule_resolver.dart';
import 'session_estimate.dart';

// Train tab week model (04 Data, Rules). Pure Dart; the caller passes "today".

enum DayStatus { done, partial, upcoming, missed, rest }

enum DayKind { strength, walk, run, sport, rest }

/// What was logged on one date, as plain flags (no Drift types). Keys are the
/// resolved part tokens: 'session' (strength finished), 'walk', 'run',
/// 'activity' (sport), 'MOBILITY', 'CORE', 'YOGA'.
class DayLog {
  const DayLog([this.done = const {}]);
  final Set<String> done;
}

class DaySummary {
  const DaySummary({
    required this.date,
    required this.weekday,
    required this.tokens,
    required this.title,
    required this.subtitle,
    required this.kind,
    required this.isRest,
    required this.isToday,
    required this.status,
    required this.badges,
  });
  final DateTime date;
  final String weekday, title, subtitle;
  final List<String> tokens;
  final DayKind kind;
  final bool isRest, isToday;
  final DayStatus status;
  final List<String> badges; // 'Deload' | 'Light day' | 'Maintenance week'
}

class TrainWeek {
  const TrainWeek(this.days);
  final List<DaySummary> days;
  int get sessionsPlanned => days.where((d) => !d.isRest).length;
  int get sessionsDone => days.where((d) => d.status == DayStatus.done).length;
}

/// Mon–Sun of the plan week containing [today]. [lightDay] is today's
/// readiness result (SPEC §5.5); it only affects today.
TrainWeek buildWeek(
  Plan plan,
  DateTime today,
  Map<String, DayLog> logs, {
  bool lightDay = false,
}) {
  final monday = today.subtract(Duration(days: today.weekday - 1));
  return TrainWeek([
    for (var i = 0; i < 7; i++)
      _day(plan, monday.add(Duration(days: i)), today, logs, lightDay),
  ]);
}

String _key(DateTime d) => d.toIso8601String().substring(0, 10);

DaySummary _day(
  Plan plan,
  DateTime date,
  DateTime today,
  Map<String, DayLog> logs,
  bool lightDayToday,
) {
  final pd = planDay(plan, date);
  final isToday = date == today;
  final light = isToday && lightDayToday;
  final s = resolveSession(plan, pd, lightDay: light);
  final parts = s.parts;
  final raw = s.token;
  final workout = parts.whereType<WorkoutPart>().firstOrNull;
  final isRest = parts.isEmpty || raw.contains('REST');

  final kind = isRest
      ? DayKind.rest
      : raw.startsWith('RUNWALK') || parts.any((p) => p is RunPart)
      ? DayKind.run
      : workout != null
      ? DayKind.strength
      : parts.any((p) => p is ActivityPart)
      ? DayKind.sport
      : DayKind.walk;

  final title = isRest
      ? 'Rest + 30-min yoga'
      : raw.startsWith('RUNWALK')
      ? 'Run-walk + core'
      : workout != null
      ? workout.workout.name
      : switch (parts.first) {
          WalkPart() => 'Walk 30 min + mobility',
          ActivityPart() => 'Football, badminton or swim',
          _ => switch (raw.split('+').first) {
            'INTERVALS' => 'Intervals',
            'TEMPO_OR_INTERVALS' => 'Tempo or intervals',
            'LONG_RUN_OR_SPORT' => 'Long run or sport',
            final t => t,
          },
        };

  final subtitle = isRest
      ? 'Rest day'
      : kind == DayKind.run
      ? parts.whereType<RunPart>().first.run.description
      : workout != null
      ? '${workout.exercises.length} exercises · about ${estimateSessionMinutes([for (final e in workout.exercises)
          for (var i = 0; i < e.sets; i++) e.exercise.restSec ?? 90])} min'
      : kind == DayKind.sport
      ? '45–60 min easy'
      : '30 min walk · daily mobility';

  final done = logs[_key(date)]?.done ?? const <String>{};
  final tracked = parts.where((p) => p is! UnknownPart).toList();
  final doneCount = tracked.where((p) => done.contains(_doneKey(p))).length;
  final status = isRest
      ? DayStatus.rest
      : doneCount == tracked.length
      ? DayStatus.done
      : doneCount > 0
      ? DayStatus.partial
      : date.isBefore(today)
      ? DayStatus.missed
      : DayStatus.upcoming;

  return DaySummary(
    date: date,
    weekday: pd.weekday,
    tokens: raw.isEmpty ? const [] : raw.split('+'),
    title: title,
    subtitle: subtitle,
    kind: kind,
    isRest: isRest,
    isToday: isToday,
    status: status,
    badges: [
      if (pd.isDeload) 'Deload',
      if (light && workout != null) 'Light day',
      if (plan.maintenanceWeeks.weeks.contains(pd.week)) 'Maintenance week',
    ],
  );
}

String _doneKey(SessionPart p) => switch (p) {
  WorkoutPart() => 'session',
  WalkPart() => 'walk',
  RunPart() => 'run',
  ActivityPart() => 'activity',
  _ => p.token,
};
