import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/stop_card_queries.dart';
import '../../data/timeline_queries.dart';
import '../../engine/day_timeline.dart' show minuteOf;
import '../shopping/shopping_providers.dart' show storedShoppingListProvider;
import 'today_snapshot.dart';

/// Engine hook (US-42). Widget tests override it so they don't depend on the engine.
final dayEngineProvider = Provider<DayEngine>((ref) => runDayEngine);

/// "Later" on the check-in / shopping Next Up card (02 §Next Up content): a
/// date (check-in: until 18:00) kept in settings.
const kCheckInLater = 'checkin_later';
const kShoppingLater = 'shopping_later';

/// How many swipes the user has completed; the hint hides after [kSwipeHintMax].
const kSwipeHintCount = 'swipeHintCount';
const kSwipeHintMax = 5;

typedef TodayLogs = ({
  List<TimelineLogData> marks,
  bool sessionDone,
  bool checkInDone,
});

/// Timeline marks, finished session and check-in for a date. One-shot reads, not
/// drift streams: re-read every minute, when a session starts or ends, and after
/// every Today write to `timeline_log` (those writers invalidate it).
final todayLogsProvider = FutureProvider.autoDispose.family<TodayLogs, String>((
  ref,
  date,
) async {
  ref.watch(nowProvider);
  ref.watch(unfinishedSessionProvider);
  final db = ref.watch(databaseProvider);
  return (
    marks: await db.timelineFor(date),
    sessionDone: await sessionDoneOn(db, date),
    checkInDone: await checkInDoneOn(db, date),
  );
});

/// Today's rows from the live providers; null while any of them is loading.
final todayRowsProvider = Provider.autoDispose<TodayRows?>((ref) {
  final date = ref.watch(todayProvider);
  final key = dateKey(date);
  final now = ref.watch(nowProvider);
  final settings = ref.watch(appSettingsProvider);
  final recent = ref.watch(recentLogsProvider).value;
  final meals = ref.watch(mealLogsProvider(key)).value;
  final logs = ref.watch(todayLogsProvider(key)).value;
  if (recent == null || meals == null || logs == null) return null;
  final shopType = shoppingDayToday(settings, date);
  final checkInLater =
      settings[kCheckInLater] == key && minuteOf(now) < 18 * 60;
  return TodayRows(
    settings: settings,
    recent: recent,
    meals: meals,
    marks: logs.marks,
    sessionDone: logs.sessionDone,
    checkInDone: logs.checkInDone || checkInLater,
    stepOffset: ref.watch(stepOffsetProvider),
    shoppingDue:
        settings[kShoppingLater] != key &&
        shopType != null &&
        shoppingDueFrom(
          ref.watch(storedShoppingListProvider(shopType)).value,
          date,
        ),
  );
});

/// Today's snapshot through the same [buildTodaySnapshot] as the home widget,
/// rebuilt on every log change and every minute ([nowProvider]).
final todaySnapshotProvider = Provider.autoDispose<AsyncValue<TodaySnapshot>>((
  ref,
) {
  final plan = ref.watch(planProvider).value;
  final rows = ref.watch(todayRowsProvider);
  if (plan == null || rows == null) return const AsyncLoading();
  try {
    return AsyncData(
      buildTodaySnapshot(
        plan,
        ref.watch(todayProvider),
        ref.watch(nowProvider),
        rows,
        engine: ref.watch(dayEngineProvider),
      ),
    );
  } catch (e, st) {
    // The rest of Today (doctor card, logs) must still render.
    return AsyncError(e, st);
  }
});

/// The medical stop card trigger and its reason line (02 §Next Up rule 1).
typedef StopTrigger = ({String trigger, String reason});

const kChestPainTrigger = 'chest_pain';

/// A session stopped today (player stop card, `end_reason = stopped`) and the
/// card not yet dismissed. Supplement `stopIf` has no recorded condition yet.
final activeStopProvider = FutureProvider.autoDispose<StopTrigger?>((
  ref,
) async {
  ref.watch(nowProvider);
  ref.watch(unfinishedSessionProvider);
  final db = ref.watch(databaseProvider);
  final key = dateKey(ref.watch(todayProvider));
  final stopped =
      await (db.select(db.workoutSession)..where(
            (t) =>
                t.date.equals(key) &
                t.endReason.equals(SessionEndReason.stopped.name),
          ))
          .get();
  if (stopped.isEmpty || await db.isStopCardDismissed(kChestPainTrigger, key)) {
    return null;
  }
  return (
    trigger: kChestPainTrigger,
    reason: "You logged chest pain during today's session. Stop training for today.",
  );
});
