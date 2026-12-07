import '../../data/database.dart';
import '../../engine/day_timeline.dart';
import '../../engine/next_up.dart';
import '../../plan/plan.dart';

// CONTRACT (base commit): implemented by US-43, called by the home widget (US-48)
// so the widget's Next Up always equals Today's.

class RingValue {
  const RingValue(this.value, this.target);
  final double value;
  final double target;
  bool get met => value >= target;
}

class TodaySnapshot {
  const TodaySnapshot({
    required this.timeline,
    required this.nextUp,
    required this.protein,
    required this.steps,
    required this.water,
    required this.cigarettes,
    required this.cigaretteTarget,
  });
  final List<TimelineItem> timeline;
  final NextUp nextUp;
  final RingValue protein; // g
  final RingValue steps;
  final RingValue water; // L
  final int cigarettes;
  final int cigaretteTarget;
}

/// Reads everything Today needs for [now] from [db] without Riverpod,
/// so a background isolate (WorkManager) can call it too.
Future<TodaySnapshot> loadTodaySnapshot(
  AppDatabase db,
  Plan plan,
  DateTime now,
) => throw UnimplementedError('US-43');
