import 'dart:math';

import '../core/clock.dart';
import '../plan/plan.dart';
import 'plan_clock.dart';
import 'sleep.dart';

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

/// Indian digit grouping with the rupee sign: 123456 -> "₹1,23,456".
String formatInr(num amount) {
  final s = amount.round().abs().toString();
  final head = s.length > 3 ? s.substring(0, s.length - 3) : '';
  final grouped = head.replaceAllMapped(
    RegExp(r'(\d)(?=(\d\d)+$)'),
    (m) => '${m[1]},',
  );
  return '${amount < 0 ? '-' : ''}₹${head.isEmpty ? '' : '$grouped,'}'
      '${s.substring(head.length)}';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
];

/// "15 Feb".
String shortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

/// Sleep tile (07 Info tiles): hours and "23:05 – 06:15". Null when either time is missing.
({double hours, String range})? sleepLastNight(String? bedtime, String? wake) =>
    bedtime == null || wake == null
    ? null
    : (hours: sleepHours(bedtime, wake), range: '$bedtime – $wake');

/// 07 Data: the smoking card (taper or smoke-free) as pure data.
class SmokingCardModel {
  const SmokingCardModel({
    required this.week,
    required this.limit,
    required this.today,
    required this.mode,
    required this.quitDate,
    required this.daysToQuit,
    required this.moneySavedInr,
    required this.resistedThisWeek,
    required this.smokeFreeDays,
    required this.bestSmokeFreeStreak,
    required this.overLimit,
    this.smokeFreeSince,
  });

  final int week, limit, today, daysToQuit, resistedThisWeek;
  final int smokeFreeDays, bestSmokeFreeStreak;
  final SmokingMode mode;
  final DateTime quitDate;
  final num moneySavedInr;

  /// More cigarettes than the limit today (taper mode); the UI adds no extra dots.
  final bool overLimit;

  /// Set once [quitDate] has arrived: "Smoke-free since 15 Feb".
  final DateTime? smokeFreeSince;
}

enum SmokingMode { taper, smokeFree }

/// [perDay] maps plan dates to cigarettes logged; [resistedDates] are the dates
/// of resisted cravings. Money counts finished days only (today excluded).
SmokingCardModel buildSmokingCard(
  Plan plan,
  DateTime today, {
  required Map<DateTime, int> perDay,
  required List<DateTime> resistedDates,
  num price = 18,
}) {
  final week = planDay(plan, today).week;
  final limit = cigaretteTarget(plan, week);
  final count = perDay[today] ?? 0;
  final quit = parseDate(plan.smoking.quitDate);
  final weekStart = plan.startDate.add(Duration(days: (week - 1) * 7));
  final lastSmoked = perDay.entries
      .where((e) => e.value > 0 && !e.key.isAfter(today))
      .map((e) => e.key)
      .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
  return SmokingCardModel(
    week: week,
    limit: limit,
    today: count,
    mode: limit == 0 ? SmokingMode.smokeFree : SmokingMode.taper,
    quitDate: quit,
    daysToQuit: max(0, quit.difference(today).inDays),
    moneySavedInr: moneySaved(
      perDay,
      plan.startDate,
      today,
      baseline: plan.smoking.baselinePerDay,
      price: price,
    ),
    resistedThisWeek: resistedDates
        .where(
          (r) =>
              !r.isBefore(weekStart) &&
              r.isBefore(weekStart.add(const Duration(days: 7))),
        )
        .length,
    smokeFreeDays: smokeFreeDays(today, lastSmoked, plan.startDate),
    bestSmokeFreeStreak: bestSmokeFreeDays(perDay, plan.startDate, today),
    overLimit: limit > 0 && count > limit,
    smokeFreeSince: today.isBefore(quit) ? null : quit,
  );
}
