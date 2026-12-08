import 'dart:math';

import '../core/clock.dart';
import '../plan/plan.dart';

/// SPEC §5.9: baseline minus 1 per week, zero from week 10.
int cigaretteTarget(Plan plan, int week) =>
    max(0, plan.smoking.baselinePerDay - week);

/// 07 Smoking: from week 10 (target 0) the screen leads with smoke-free days.
bool smokeFreeMode(Plan plan, int week) => cigaretteTarget(plan, week) == 0;

/// A cigarette logged on or after the quit date: shown as "Slips happen", never an alarm.
bool isSlip(Plan plan, DateTime today, int countToday) =>
    countToday > 0 && !today.isBefore(parseDate(plan.smoking.quitDate));

/// Whole days without a cigarette between [lastSmoked] and [today] (today is not
/// over, so it does not count yet). With nothing logged, counts from [planStart]:
/// the baseline smoked every day before it.
int smokeFreeDays(DateTime today, DateTime? lastSmoked, DateTime planStart) {
  final last = lastSmoked ?? planStart.subtract(const Duration(days: 1));
  return max(0, today.difference(last).inDays - 1);
}

/// Longest run of days in [from, to) with no cigarette in [perDay] (date → count).
int bestSmokeFreeDays(Map<DateTime, int> perDay, DateTime from, DateTime to) {
  var best = 0, run = 0;
  for (var d = from; d.isBefore(to); d = d.add(const Duration(days: 1))) {
    run = (perDay[d] ?? 0) == 0 ? run + 1 : 0;
    best = max(best, run);
  }
  return best;
}

/// Money saved over the days in [from, to): Σ max(0, baseline − logged) × price.
/// Pass today as [to] so a day counts once it is over and the total never drops.
num moneySaved(
  Map<DateTime, int> perDay,
  DateTime from,
  DateTime to, {
  required int baseline,
  required num price,
}) {
  num total = 0;
  for (var d = from; d.isBefore(to); d = d.add(const Duration(days: 1))) {
    total += max(0, baseline - (perDay[d] ?? 0)) * price;
  }
  return total;
}

/// Trigger ids in prompt order, with the words used in the insight.
const cigaretteTriggers = {
  'tea': 'after tea',
  'meal': 'after a meal',
  'stress': 'with stress',
  'boredom': 'from boredom',
  'friends': 'with friends',
  'other': 'other',
};

/// "Most cigarettes this week came after tea (5 of 9)." from one week's trigger
/// tags (null = skipped). Null when nothing useful is tagged.
String? triggerInsight(List<String?> triggers) {
  final counts = <String, int>{};
  for (final t in triggers) {
    if (t != null && t != 'other') counts[t] = (counts[t] ?? 0) + 1;
  }
  if (counts.isEmpty) return null;
  final top = cigaretteTriggers.keys
      .where(counts.containsKey)
      .reduce((a, b) => counts[b]! > counts[a]! ? b : a);
  return 'Most cigarettes this week came ${cigaretteTriggers[top]} '
      '(${counts[top]} of ${triggers.length}).';
}
