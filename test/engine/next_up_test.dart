import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/engine/day_timeline.dart';
import 'package:recomp_tracker/engine/next_up.dart';
import 'package:recomp_tracker/engine/nutrition.dart';
import 'package:recomp_tracker/engine/plan_clock.dart';
import 'package:recomp_tracker/engine/schedule_resolver.dart';
import 'package:recomp_tracker/engine/supplements.dart';
import 'package:recomp_tracker/plan/plan.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

final plan = parsePlan(File('assets/plan/plan.json').readAsStringSync());

DateTime at(String iso, String hhmm) => DateTime.parse('${iso}T$hhmm:00+05:30');

const weighed = DayLogged(weightLogged: true, wakingHrLogged: true);

NextUp next(
  String iso,
  String hhmm, {
  DayLogged logged = const DayLogged(),
  List<Supplement> stops = const [],
  bool checkInDone = false,
  bool shopping = false,
}) {
  final d = planDay(plan, parseDate(iso));
  final now = at(iso, hhmm);
  return nextUp(
    now: now,
    day: d,
    timeline: buildDayTimeline(
      plan: plan,
      day: d,
      session: resolveSession(plan, d),
      menu: menuFor(plan, d),
      supplements: supplementsDue(plan, d.week),
      logged: logged,
      now: now,
    ),
    activeStops: stops,
    checkInDone: checkInDone,
    shoppingTopUpDue: shopping,
  );
}

void main() {
  const mon = '2026-12-07';

  test('06:05 → weigh-in', () {
    expect(next(mon, '06:05').kind, NextUpKind.weighIn);
  });

  test('06:40 with weigh-in done → session', () {
    final n = next(mon, '06:40', logged: weighed);
    expect(n.kind, NextUpKind.session);
    expect(n.item!.key, 'session');
  });

  test('13:00 → lunch', () {
    final n = next(
      mon,
      '13:00',
      logged: const DayLogged(
        weightLogged: true,
        wakingHrLogged: true,
        sessionDone: true,
      ),
    );
    expect(n.kind, NextUpKind.meal);
    expect(n.item!.mealSlot, 'lunch');
  });

  test('Sunday 08:00 on a check-in day → check-in', () {
    const sun = '2026-12-20';
    expect(planDay(plan, parseDate(sun)).isCheckInDay, isTrue);
    // Breakfast (07:55) eaten, else rule 4 shows it first; Sunday has no session.
    const logged = DayLogged(
      weightLogged: true,
      wakingHrLogged: true,
      eatenSlots: {'bf'},
    );
    expect(next(sun, '08:00', logged: logged).kind, NextUpKind.checkIn);
    expect(
      next(sun, '08:00', logged: logged, checkInDone: true).kind,
      isNot(NextUpKind.checkIn),
    );
  });

  test('an active stop card always wins', () {
    final ashwagandha = plan.supplements.firstWhere(
      (s) => s.id == 'ashwagandha',
    );
    for (final t in ['06:05', '06:40', '13:00', '23:59']) {
      final n = next(mon, t, stops: [ashwagandha]);
      expect(n.kind, NextUpKind.stop);
      expect(n.stop, ashwagandha);
    }
  });

  test('shopping after check-in, then the next timeline item', () {
    const logged = DayLogged(
      weightLogged: true,
      wakingHrLogged: true,
      sessionDone: true,
      eatenSlots: {'pre', 'bf', 'mm'},
    );
    expect(
      next(mon, '11:10', logged: logged, shopping: true).kind,
      NextUpKind.shopping,
    );
    final n = next(mon, '11:10', logged: logged);
    expect(n.kind, NextUpKind.item);
    expect(n.item!.key, 'meal:lunch');
  });

  test('a snoozed item is skipped until its snooze ends', () {
    final logged = DayLogged(
      weightLogged: true,
      wakingHrLogged: true,
      sessionDone: true,
      eatenSlots: const {'pre', 'bf', 'mm', 'lunch'},
      marks: const {'walk:14:00': 'snoozed'},
      snoozes: {'walk:14:00': at(mon, '14:30')},
    );
    expect(next(mon, '14:10', logged: logged).item!.key, isNot('walk:14:00'));
    expect(next(mon, '14:30', logged: logged).item!.key, 'walk:14:00');
  });
}
