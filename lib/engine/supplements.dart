import '../plan/plan.dart';

/// SPEC §5.8 timings that override plan.json's `timing` text.
const timingOverride = {
  'creatine': 'With breakfast',
  'shilajit': 'With lunch and dinner',
  'isabgol': '22:45 — 2 h apart from medicine',
};

/// From its start week: 12 weeks on, 4 off (on 8–19, off 20–23, on 24–35, …).
bool ashwagandhaOn(int week, int startWeek) =>
    week >= startWeek && (week - startWeek) % 16 < 12;

/// [conditionsMet] holds ids of supplements whose condition switch is on.
/// [disabled] holds ids stopped via "Stop and call doctor".
List<Supplement> supplementsDue(
  Plan plan,
  int week, {
  Set<String> conditionsMet = const {},
  Set<String> disabled = const {},
}) =>
    plan.supplements.where((s) {
      if (disabled.contains(s.id)) return false;
      if (s.startWeek != null && week < s.startWeek!) return false;
      if (s.condition != null && !conditionsMet.contains(s.id)) return false;
      if (s.id == 'ashwagandha') return ashwagandhaOn(week, s.startWeek ?? 1);
      return true;
    }).toList();
