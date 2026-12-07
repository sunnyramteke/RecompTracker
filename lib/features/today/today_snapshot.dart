import 'dart:convert';

import 'package:drift/drift.dart';

import '../../app/providers.dart'
    show kBetaBlocker, kClassNights, kConditions, kDisabled;
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../data/shopping_queries.dart';
import '../../data/timeline_queries.dart';
import '../../engine/day_timeline.dart';
import '../../engine/next_up.dart';
import '../../engine/nutrition.dart';
import '../../engine/plan_clock.dart';
import '../../engine/readiness.dart';
import '../../engine/schedule_resolver.dart';
import '../../engine/shopping.dart' show PeriodType;
import '../../engine/smoking.dart';
import '../../engine/supplements.dart';
import '../../engine/water_target.dart';
import '../../plan/plan.dart';
import '../meals/meals_screen.dart' show eatenOf, swapsOf;
import '../shopping/shopping_providers.dart' show kShopDay, kShopPeriod;
import '../shopping/shopping_topup_card.dart' show topUpsDue;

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

/// "Move session to now" (04 Edge cases): `yyyy-MM-dd HH:mm`, used on that date only.
const kSessionMoved = 'session_moved';

/// The rows Today reads for one date. [loadTodaySnapshot] fills it with one-shot
/// queries, the Today providers from their streams; both then call [buildTodaySnapshot].
class TodayRows {
  const TodayRows({
    this.settings = const {},
    this.recent = const [],
    this.meals = const [],
    this.marks = const [],
    this.sessionDone = false,
    this.checkInDone = false,
    this.stepOffset = 0,
    this.shoppingDue = false,
  });
  final Map<String, String> settings;

  /// `daily_log` from 7 days before the date up to the date (bad-day rule).
  final List<DailyLogData> recent;
  final List<MealLogData> meals;
  final List<TimelineLogData> marks;
  final bool sessionDone;
  final bool checkInDone;
  final int stepOffset;
  final bool shoppingDue;
}

/// The plan side of a date: what Today shows besides the logs.
class TodayDay {
  const TodayDay(
    this.day,
    this.session,
    this.menu,
    this.supplements, {
    required this.light,
    required this.targetWeek,
  });
  final PlanDay day;
  final TodaySession session;
  final List<MenuSlot> menu;
  final List<Supplement> supplements;
  final bool light;

  /// [PlanDay.week] clamped into the plan, so targets exist before start / after week 52.
  final int targetWeek;
}

Set<String> _ids(String? json) =>
    json == null ? {} : {...(jsonDecode(json) as List).cast<String>()};

/// Bad-day rule (SPEC §5.5) for [key] from the recent rows.
bool lightDayFrom(List<DailyLogData> logs, String key, bool betaBlocker) {
  final row = logs.where((l) => l.date == key).firstOrNull;
  return isLightDay(
    sleepH: row?.sleepH,
    wakingHr: row?.wakingHr?.toDouble(),
    previousHr: [
      for (final l in logs)
        if (l.date != key && l.wakingHr != null) l.wakingHr!.toDouble(),
    ],
    betaBlocker: betaBlocker,
  );
}

/// The month period type when [date] is the shopping day in month mode, else null
/// (same rule as `ShoppingTopUpCard`).
PeriodType? shoppingDayToday(Map<String, String> settings, DateTime date) {
  final type = PeriodType.values
      .where((p) => p.name == settings[kShopPeriod])
      .firstOrNull;
  final weekday = int.tryParse(settings[kShopDay] ?? '') ?? DateTime.sunday;
  return (type == PeriodType.month || type == PeriodType.calendarMonth) &&
          date.weekday == weekday
      ? type
      : null;
}

/// Shopping day with fresh top-ups left on the stored list.
bool shoppingDueFrom(StoredShopList? stored, DateTime date) =>
    stored != null && topUpsDue(stored.list.startDate, stored.items, date) > 0;

TodayDay resolveToday(Plan plan, DateTime date, TodayRows rows) {
  final day = planDay(plan, date);
  final key = dateKey(date);
  final week = day.week.clamp(1, plan.phases.last.weeks.max.toInt());
  final light = lightDayFrom(
    rows.recent,
    key,
    rows.settings[kBetaBlocker] == '1',
  );
  return TodayDay(
    day,
    resolveSession(plan, day, lightDay: light),
    menuFor(plan, day, swaps: swapsOf(rows.meals)),
    supplementsDue(
      plan,
      week,
      conditionsMet: _ids(rows.settings[kConditions]),
      disabled: _ids(rows.settings[kDisabled]),
    ),
    light: light,
    targetWeek: week,
  );
}

/// Minutes after midnight of 'HH:mm', or null.
int? hhmmMinute(String? hhmm) {
  final p = hhmm?.split(':');
  if (p == null || p.length != 2) return null;
  final h = int.tryParse(p[0]), m = int.tryParse(p[1]);
  return h == null || m == null ? null : h * 60 + m;
}

/// Session start for [key]: the "Move session to now" time on that date, else null.
int? movedSessionMinute(Map<String, String> settings, String key) {
  final moved = settings[kSessionMoved]?.split(' ');
  return moved?.first == key ? hhmmMinute(moved?.last) : null;
}

typedef DayRun = ({List<TimelineItem> timeline, NextUp next});

/// Timeline and Next Up from the engine (US-42). A parameter of
/// [buildTodaySnapshot] so widget tests can run without the engine.
typedef DayEngine = DayRun Function(
  Plan plan,
  TodayDay today,
  DayLogged logged,
  TodayRows rows,
  DateTime now,
);

DayRun runDayEngine(
  Plan plan,
  TodayDay t,
  DayLogged logged,
  TodayRows rows,
  DateTime now,
) {
  final key = dateKey(t.day.date);
  final row = rows.recent.where((l) => l.date == key).firstOrNull;
  final timeline = buildDayTimeline(
    plan: plan,
    day: t.day,
    session: t.session,
    menu: t.menu,
    supplements: t.supplements,
    logged: logged,
    now: now,
    sessionMinute: movedSessionMinute(rows.settings, key) ?? 6 * 60 + 30,
    wakeMinute: hhmmMinute(row?.wakeTime),
    classNight: (rows.settings[kClassNights] ?? '')
        .split(',')
        .contains(t.day.weekday),
  );
  return (
    timeline: timeline,
    // Decision 2: rule 1 is for supplement stopIf, but nothing records that a
    // stop condition happened yet, so no stop card is passed as active.
    next: nextUp(
      now: now,
      day: t.day,
      timeline: timeline,
      checkInDone: rows.checkInDone,
      shoppingTopUpDue: rows.shoppingDue,
    ),
  );
}

/// Everything Today shows for [date] at [now], from [rows].
TodaySnapshot buildTodaySnapshot(
  Plan plan,
  DateTime date,
  DateTime now,
  TodayRows rows, {
  DayEngine engine = runDayEngine,
}) {
  final t = resolveToday(plan, date, rows);
  final key = dateKey(date);
  final row = rows.recent.where((l) => l.date == key).firstOrNull;
  final eaten = eatenOf(rows.meals);
  // shortcut: steps are a daily total, so the walk "+800 steps in the hour"
  // rule gets no stepsByHour; walks are done by swipe until hourly steps exist.
  final logged = DayLogged(
    weightLogged: row?.weightKg != null,
    wakingHrLogged: row?.wakingHr != null,
    sessionDone: rows.sessionDone,
    eatenSlots: eaten,
    marks: {for (final m in rows.marks) m.itemKey: m.state},
    skipReasons: {
      for (final m in rows.marks)
        if (m.reason != null) m.itemKey: m.reason!,
    },
    snoozes: {
      for (final m in rows.marks)
        if (m.snoozeUntil != null) m.itemKey: m.snoozeUntil!,
    },
  );
  final run = engine(plan, t, logged, rows, now);
  return TodaySnapshot(
    timeline: run.timeline,
    nextUp: run.next,
    protein: RingValue(
      dayTotals(t.menu, eaten: eaten).proteinG.toDouble(),
      nutritionTargetFor(plan, t.targetWeek).proteinG.min.toDouble(),
    ),
    steps: RingValue(
      (row?.steps ?? 0).toDouble(),
      stepsTarget(plan, t.targetWeek, stepOffset: rows.stepOffset).toDouble(),
    ),
    water: RingValue(
      row?.waterL ?? 0,
      waterTargetL(plan, t.day, swaps: swapsOf(rows.meals)),
    ),
    cigarettes: row?.cigarettes ?? 0,
    cigaretteTarget: cigaretteTarget(plan, t.targetWeek),
  );
}

/// Reads everything Today needs for [now] from [db] without Riverpod,
/// so a background isolate (WorkManager) can call it too.
Future<TodaySnapshot> loadTodaySnapshot(
  AppDatabase db,
  Plan plan,
  DateTime now,
) async {
  final date = planDateOf(now);
  final key = dateKey(date);
  final settings = await db.allSettings();
  final shopType = shoppingDayToday(settings, date);
  final rows = TodayRows(
    settings: settings,
    recent:
        await (db.select(db.dailyLog)..where(
              (t) => t.date.isBetweenValues(
                dateKey(date.subtract(const Duration(days: 7))),
                key,
              ),
            ))
            .get(),
    meals: await (db.select(
      db.mealLog,
    )..where((t) => t.date.equals(key))).get(),
    marks: await db.timelineFor(key),
    sessionDone: await sessionDoneOn(db, key),
    checkInDone: await checkInDoneOn(db, key),
    stepOffset: [
      for (final o in await (db.select(
        db.planOverride,
      )..where((t) => t.active.equals(true) & t.kind.equals('steps'))).get())
        o.delta,
    ].fold(0, (a, b) => a + b),
    shoppingDue:
        shopType != null &&
        shoppingDueFrom(await db.watchShoppingList(shopType, date).first, date),
  );
  return buildTodaySnapshot(plan, date, now, rows);
}

/// A workout session was finished on [date] (timeline "session" done rule).
Future<bool> sessionDoneOn(AppDatabase db, String date) async =>
    (await (db.select(
          db.workoutSession,
        )..where((t) => t.date.equals(date) & t.finishedAt.isNotNull())).get())
        .isNotEmpty;

Future<bool> checkInDoneOn(AppDatabase db, String date) async =>
    (await (db.select(
      db.checkin,
    )..where((t) => t.date.equals(date))).get()).isNotEmpty;
