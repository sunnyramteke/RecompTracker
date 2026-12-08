import '../core/clock.dart';

/// Hours from [bedtime] to [wake] ('HH:mm'); a wake time at or before the
/// bedtime means the next morning.
double sleepHours(String bedtime, String wake) {
  int minutes(String t) {
    final [h, m] = t.split(':').map(int.parse).toList();
    return h * 60 + m;
  }

  return ((minutes(wake) - minutes(bedtime)) % (24 * 60)) / 60;
}

/// Average hours slept; null when there are no nights in that group.
typedef SleepInsight = ({
  double? average,
  double? classNights,
  double? otherNights,
});

/// Weekly sleep insight (07 Sleep). [hoursByDate] maps the 'yyyy-MM-dd' date
/// the sleep was logged (the morning after) to hours; the night belongs to the
/// evening before, so a Mon class night is logged on Tue. [classNights] holds
/// weekday short names ('Mon'..'Sun').
SleepInsight sleepInsight(
  Map<String, double> hoursByDate,
  Set<String> classNights,
) {
  double? avg(Iterable<double> xs) =>
      xs.isEmpty ? null : xs.reduce((a, b) => a + b) / xs.length;
  bool isClass(String date) => classNights.contains(
    weekdayShort[parseDate(date).subtract(const Duration(days: 1)).weekday - 1],
  );
  final e = hoursByDate.entries;
  return (
    average: avg(e.map((x) => x.value)),
    classNights: avg(e.where((x) => isClass(x.key)).map((x) => x.value)),
    otherNights: avg(e.where((x) => !isClass(x.key)).map((x) => x.value)),
  );
}
