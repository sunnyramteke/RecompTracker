import 'package:drift/drift.dart';

import 'database.dart';

/// Stop card dismissals; a row only counts for its own [date], so no cleanup (02 Data).
extension StopCardQueries on AppDatabase {
  Future<void> dismissStopCard(String trigger, String date, {DateTime? at}) =>
      into(stopCardDismissal).insert(
        StopCardDismissalCompanion.insert(
          date: date,
          trigger: trigger,
          at: at ?? DateTime.now(), // UI-layer helper; callers may inject
        ),
      );

  Future<bool> isStopCardDismissed(String trigger, String date) async =>
      (await (select(stopCardDismissal)
                ..where((t) => t.date.equals(date) & t.trigger.equals(trigger))
                ..limit(1))
              .get())
          .isNotEmpty;
}
