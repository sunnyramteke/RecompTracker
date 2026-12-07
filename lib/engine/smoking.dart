import 'dart:math';

import '../plan/plan.dart';

/// SPEC §5.9: baseline minus 1 per week, zero from week 10.
int cigaretteTarget(Plan plan, int week) =>
    max(0, plan.smoking.baselinePerDay - week);

/// Whole days without a cigarette between [lastSmoked] and [today] (today is not
/// over, so it does not count yet). With nothing logged, counts from [planStart]:
/// the baseline smoked every day before it.
int smokeFreeDays(DateTime today, DateTime? lastSmoked, DateTime planStart) {
  final last = lastSmoked ?? planStart.subtract(const Duration(days: 1));
  return max(0, today.difference(last).inDays - 1);
}
