// Streaks (06 Streaks). Pure Dart.

class Streak {
  const Streak(this.current, this.best);
  final int current, best;

  @override
  bool operator ==(Object other) =>
      other is Streak && other.current == current && other.best == best;
  @override
  int get hashCode => Object.hash(current, best);
  @override
  String toString() => 'Streak($current, $best)';
}

/// Runs of [periods] (oldest first): true extends, false resets, null holds
/// (neither counts nor resets: today not over yet, or a sick-day week).
Streak streakOf(Iterable<bool?> periods) {
  var current = 0, best = 0;
  for (final p in periods) {
    if (p == null) continue;
    current = p ? current + 1 : 0;
    if (current > best) best = current;
  }
  return Streak(current, best);
}

/// One plan week of training: true when every [scheduled] date is in [done];
/// null when nothing was scheduled or every miss was a logged skip with the
/// reason "sick" (the "life happens" rule); false otherwise.
bool? trainingWeek(
  Iterable<String> scheduled,
  Set<String> done,
  Map<String, String> skipReasons,
) {
  final missed = scheduled.where((d) => !done.contains(d)).toList();
  if (scheduled.isEmpty) return null;
  if (missed.isEmpty) return true;
  return missed.every((d) => skipReasons[d] == 'sick') ? null : false;
}

/// Day-based streaks over [from]..[today] (plan calendar dates). [hit] says
/// whether a day counts; today only counts once hit and never resets (the day
/// isn't over), and with [waitForDayEnd] (smoke-free) today always holds.
Streak dayStreak(
  DateTime from,
  DateTime today,
  bool Function(DateTime day) hit, {
  bool waitForDayEnd = false,
}) => streakOf([
  for (var d = from; !d.isAfter(today); d = d.add(const Duration(days: 1)))
    if (d == today) waitForDayEnd || !hit(d) ? null : true else hit(d),
]);
