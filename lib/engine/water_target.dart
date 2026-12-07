import '../plan/plan.dart';
import 'nutrition.dart';
import 'plan_clock.dart';
import 'schedule_resolver.dart';

/// Menu foods that add water (02 cooking rule); the `rajma` id covers rajma and chole.
const hydratingFoods = {'rajma', 'sprouts'};

/// Daily water target in L (07 Water): `dailyTargets.waterL`, + 0.5 L on
/// training days, + 0.5 L on rajma/chole/sprouts days, + 0.5 L April–June.
double waterTargetL(
  Plan plan,
  PlanDay day, {
  Map<String, List<String>> swaps = const {},
}) {
  // A 45–60 min sport counts as training; walks, mobility and yoga do not.
  final training = resolveSession(
    plan,
    day,
  ).parts.any((p) => p is WorkoutPart || p is RunPart || p is ActivityPart);
  final legumes = menuFor(
    plan,
    day,
    swaps: swaps,
  ).any((s) => s.foodIds.any(hydratingFoods.contains));
  final summer = day.date.month >= 4 && day.date.month <= 6;
  final extras = [training, legumes, summer].where((x) => x).length;
  return plan.dailyTargets.waterL + 0.5 * extras;
}
