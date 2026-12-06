/// Injectable time source. Only [SystemClock] reads the real time.
abstract class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const SystemClock();
  @override
  DateTime now() => DateTime.now();
}

class FixedClock implements Clock {
  const FixedClock(this.instant);
  final DateTime instant;
  @override
  DateTime now() => instant;
}

/// The Asia/Kolkata calendar date of [instant], as a UTC midnight [DateTime].
/// IST is a fixed UTC+05:30 with no DST, so no timezone database is needed.
DateTime planDateOf(DateTime instant) {
  final ist = instant.toUtc().add(const Duration(hours: 5, minutes: 30));
  return DateTime.utc(ist.year, ist.month, ist.day);
}

/// Parses `yyyy-mm-dd` as a calendar date (UTC midnight).
DateTime parseDate(String s) {
  final d = DateTime.parse(s);
  return DateTime.utc(d.year, d.month, d.day);
}

const weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// 'HH:mm' of [instant] in Asia/Kolkata.
String istTime(DateTime instant) {
  final ist = instant.toUtc().add(const Duration(hours: 5, minutes: 30));
  return '${ist.hour.toString().padLeft(2, '0')}:${ist.minute.toString().padLeft(2, '0')}';
}
