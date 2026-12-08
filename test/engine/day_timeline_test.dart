import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/engine/day_timeline.dart';
import 'package:recomp_tracker/engine/nutrition.dart';
import 'package:recomp_tracker/engine/plan_clock.dart';
import 'package:recomp_tracker/engine/schedule_resolver.dart';
import 'package:recomp_tracker/engine/supplements.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

final plan = parsePlan(File('assets/plan/plan.json').readAsStringSync());

/// [hhmm] on [iso] in Asia/Kolkata.
DateTime at(String iso, String hhmm) => DateTime.parse('${iso}T$hhmm:00+05:30');

List<TimelineItem> timeline(
  String iso,
  String hhmm, {
  DayLogged logged = const DayLogged(),
  bool classNight = false,
}) {
  final d = planDay(plan, parseDate(iso));
  return buildDayTimeline(
    plan: plan,
    day: d,
    session: resolveSession(plan, d),
    menu: menuFor(plan, d),
    supplements: supplementsDue(plan, d.week),
    logged: logged,
    now: at(iso, hhmm),
    classNight: classNight,
  );
}

TimelineItem item(List<TimelineItem> t, String key) =>
    t.singleWhere((i) => i.key == key);

void main() {
  test('Monday week 1: rows in time order with their kinds', () {
    final t = timeline('2026-12-07', '05:00');
    expect(t.map((i) => i.key), [
      'weighin',
      'meal:pre',
      'session',
      'meal:bf',
      'meal:mm',
      'meal:lunch',
      'walk:14:00',
      'meal:eve',
      'meal:dinner',
      'walk:20:30',
      'mobility',
      'winddown',
      'meal:late',
    ]);
    expect(t.every((i) => i.status == TimelineStatus.upcoming), isTrue);
    expect(item(t, 'meal:pre').kind, TimelineKind.water);
    expect(item(t, 'meal:pre').title, '300 ml water');
    expect(item(t, 'winddown').minute, 22 * 60 + 15);
  });

  test('creatine chip sits on breakfast only', () {
    final t = timeline('2026-12-07', '05:00');
    expect(item(t, 'meal:bf').supplements.map((s) => s.id), ['creatine']);
    expect(
      t.where((i) => i.key != 'meal:bf').expand((i) => i.supplements),
      isEmpty,
    );
  });

  test('class night moves wind-down to 23:00', () {
    final t = timeline('2026-12-07', '05:00', classNight: true);
    expect(item(t, 'winddown').minute, 23 * 60);
    expect(t.last.key, 'winddown');
  });

  test('Sunday session row is rest + yoga', () {
    final t = timeline('2026-12-13', '05:00');
    expect(item(t, 'session').title, restTitle);
  });

  test('done rules and current vs upcoming at now', () {
    final t = timeline(
      '2026-12-07',
      '13:40',
      logged: const DayLogged(
        weightLogged: true,
        wakingHrLogged: true,
        sessionDone: true,
        eatenSlots: {'bf', 'mm'},
      ),
    );
    expect(item(t, 'weighin').status, TimelineStatus.done);
    expect(item(t, 'session').status, TimelineStatus.done);
    expect(item(t, 'meal:bf').status, TimelineStatus.done);
    expect(item(t, 'meal:lunch').status, TimelineStatus.current);
    expect(item(t, 'walk:14:00').status, TimelineStatus.upcoming);
  });

  test('weigh-in needs both weight and waking HR', () {
    final t = timeline(
      '2026-12-07',
      '07:00',
      logged: const DayLogged(weightLogged: true),
    );
    expect(item(t, 'weighin').status, TimelineStatus.current);
  });

  test('walk auto-done when steps rose ≥ 800 in its hour', () {
    final t = timeline(
      '2026-12-07',
      '23:30',
      logged: const DayLogged(
        stepsByHour: {14: 3000, 15: 3800, 20: 6000, 21: 6799},
      ),
    );
    expect(item(t, 'walk:14:00').status, TimelineStatus.done);
    expect(item(t, 'walk:20:30').status, TimelineStatus.current);
  });

  test('skip and snooze marks from timeline_log', () {
    final until = at('2026-12-07', '14:30');
    final logged = DayLogged(
      marks: const {
        'meal:bf': 'skipped',
        'walk:14:00': 'snoozed',
        'mobility': 'done',
      },
      skipReasons: const {'meal:bf': 'sick'},
      snoozes: {'walk:14:00': until},
    );
    var t = timeline('2026-12-07', '14:10', logged: logged);
    expect(item(t, 'meal:bf').status, TimelineStatus.skipped);
    expect(item(t, 'meal:bf').skipReason, 'sick');
    expect(item(t, 'walk:14:00').status, TimelineStatus.upcoming);
    expect(item(t, 'walk:14:00').snoozeUntil, until);
    expect(item(t, 'mobility').status, TimelineStatus.done);
    t = timeline('2026-12-07', '14:30', logged: logged);
    expect(item(t, 'walk:14:00').status, TimelineStatus.current);
  });

  test('before start: meals only', () {
    final t = timeline('2026-12-06', '12:00');
    expect(t.map((i) => i.kind).toSet(), {
      TimelineKind.meal,
      TimelineKind.water,
    });
    expect(t, hasLength(plan.mealSlots.length));
  });
}
