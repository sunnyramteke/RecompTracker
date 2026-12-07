import '../plan/plan.dart';
import 'day_timeline.dart';
import 'plan_clock.dart';

// CONTRACT (base commit): public names shared by US-42/43/48. Bodies owned by US-42.

enum NextUpKind { stop, weighIn, session, meal, checkIn, shopping, item, none }

class NextUp {
  const NextUp(this.kind, {this.item, this.stop, this.title = '', this.minute});
  final NextUpKind kind;
  final TimelineItem? item;

  /// The supplement whose `stopIf` card is active (rule 1).
  final Supplement? stop;
  final String title;
  final int? minute;
}

/// The 7 Next Up rules, first match wins (04 Next Up).
NextUp nextUp({
  required DateTime now,
  required PlanDay day,
  required List<TimelineItem> timeline,
  List<Supplement> activeStops = const [],
  bool checkInDone = false,
  bool shoppingTopUpDue = false,
}) => throw UnimplementedError('US-42');
