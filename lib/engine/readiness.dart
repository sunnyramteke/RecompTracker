/// Bad-day rule (SPEC §5.5). [previousHr] are the waking-HR readings of the last
/// 7 days, today excluded. The HR test needs at least 4 of them.
bool isLightDay({
  double? sleepH,
  double? wakingHr,
  List<double> previousHr = const [],
  bool betaBlocker = false,
}) {
  if (sleepH != null && sleepH < 6) return true;
  if (betaBlocker || wakingHr == null || previousHr.length < 4) return false;
  final avg = previousHr.reduce((a, b) => a + b) / previousHr.length;
  return wakingHr >= avg + 10;
}
