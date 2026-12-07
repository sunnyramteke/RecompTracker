import '../plan/plan.dart';
import 'plan_clock.dart';
import 'schedule_resolver.dart';
import 'supplements.dart';

/// One notification on one day (SPEC §9). [time] is 'HH:mm' IST.
class Reminder {
  const Reminder(this.id, this.time, this.title, [this.body]);
  final String id;
  final String time;
  final String title;
  final String? body;

  @override
  String toString() => '$time $title';
}

/// Editable reminder ids → default time (SPEC §9). Stored in Settings as `notif_<id>`.
const defaultReminderTimes = {
  'wake': '06:00',
  'gym': '06:25',
  'breakfast': '07:55',
  'tea': '10:30',
  'lunch': '13:30',
  'walk_pm': '14:00',
  'snack': '16:30',
  'dinner': '20:00',
  'walk_eve': '20:30',
  'late': '22:45',
  'wind_down': '22:15',
  'wind_down_class': '23:00',
  'checkin': '08:00',
};

const reminderLabels = {
  'wake': 'Water + weight and HR',
  'gym': 'Gym session',
  'breakfast': 'Breakfast',
  'tea': 'Tea + snack',
  'lunch': 'Lunch',
  'walk_pm': 'Afternoon walk',
  'snack': 'Evening snack',
  'dinner': 'Dinner',
  'walk_eve': 'Evening walk',
  'late': 'Post-class snack',
  'wind_down': 'Wind down',
  'wind_down_class': 'Wind down (class night)',
  'checkin': 'Check-in due (Sunday)',
};

const reminderSettingPrefix = 'notif_';

/// Settings under the reminder prefix, so the scheduler reschedules on change.
const kStandSteps =
    'notif_stand_steps'; // '0' hides the "Done" +300 steps action
const kWaterHourly =
    'notif_water_hourly'; // '1' turns hourly water reminders on

/// Stand reminder "Done" logs this many steps as an estimate (07 Steps).
const standDoneSteps = 300;

/// Phone-in-bed nudges for the wind-down notification, one per day in turn (07 Sleep).
const windDownTips = [
  'Start an audiobook on a sleep timer instead of scrolling.',
  'Switch the phone to grayscale for the evening.',
  'Charge the phone across the room, not by the bed.',
];

/// The day's reminders, ordered by time. [times] holds Settings values keyed by
/// `notif_<id>`; [classNights] holds weekday short names. Empty outside the plan.
List<Reminder> remindersFor(
  Plan plan,
  PlanDay day, {
  Map<String, String> times = const {},
  Set<String> conditionsMet = const {},
  Set<String> disabled = const {},
  Set<String> classNights = const {},
  bool waterHourly = false,
}) {
  if (day.status != PlanStatus.active) return const [];
  String at(String id) =>
      times['$reminderSettingPrefix$id'] ?? defaultReminderTimes[id]!;
  final due = {
    for (final s in supplementsDue(
      plan,
      day.week,
      conditionsMet: conditionsMet,
      disabled: disabled,
    ))
      s.id,
  };
  String plus(String text, String id, String name) =>
      due.contains(id) ? '$text + $name' : text;
  final workouts = resolveSession(
    plan,
    day,
  ).parts.whereType<WorkoutPart>().map((w) => w.workout.name);
  final weekday = day.date.weekday <= DateTime.friday;
  final classNight = classNights.contains(day.weekday);
  final tip = windDownTips[day.date.weekday % windDownTips.length];

  return [
    Reminder('wake', at('wake'), 'Water 300 ml + log weight and waking HR'),
    if (workouts.isNotEmpty)
      Reminder('gym', at('gym'), 'Gym: ${workouts.join(' + ')}'),
    Reminder(
      'breakfast',
      at('breakfast'),
      plus('Breakfast', 'creatine', 'creatine'),
    ),
    Reminder('tea', at('tea'), 'Tea + snack'),
    if (weekday)
      for (var h = 10; h <= 18; h++)
        Reminder(
          'stand_$h',
          '${h.toString().padLeft(2, '0')}:00',
          'Stand and walk 3–5 min',
        ),
    if (waterHourly)
      for (var h = 9; h <= 19; h++)
        Reminder(
          'water_$h',
          '${h.toString().padLeft(2, '0')}:30',
          'Water: a glass',
        ),
    Reminder('lunch', at('lunch'), plus('Lunch', 'shilajit', 'shilajit')),
    Reminder('walk_pm', at('walk_pm'), '10-minute walk'),
    Reminder('snack', at('snack'), 'Snack + tea'),
    Reminder('dinner', at('dinner'), plus('Dinner', 'shilajit', 'shilajit')),
    Reminder('walk_eve', at('walk_eve'), '10-minute walk'),
    Reminder(
      'late',
      at('late'),
      plus('Post-class snack', 'isabgol', 'isabgol (2 h apart from medicine)'),
    ),
    classNight
        ? Reminder(
            'wind_down_class',
            at('wind_down_class'),
            'Wind down, phone away',
            tip,
          )
        : Reminder('wind_down', at('wind_down'), 'Wind down, phone away', tip),
    if (day.isCheckInDay)
      Reminder('checkin', at('checkin'), 'Check-in due today'),
  ]..sort((a, b) => a.time.compareTo(b.time));
}
