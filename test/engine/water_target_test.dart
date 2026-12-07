import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/plan_clock.dart';
import 'package:recomp_tracker/engine/reminders.dart';
import 'package:recomp_tracker/engine/water_target.dart';
import 'package:recomp_tracker/plan/plan.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

late final Plan plan;

double target(String iso, {Map<String, List<String>> swaps = const {}}) =>
    waterTargetL(
      plan,
      planDay(plan, DateTime.parse('${iso}T00:00:00Z')),
      swaps: swaps,
    );

void main() {
  setUpAll(
    () => plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync()),
  );

  test('base is dailyTargets.waterL on a rest day without legumes', () {
    expect(plan.dailyTargets.waterL, 3.0);
    expect(target('2026-12-27'), 3.0); // Sun: rest + yoga
  });

  test('+0.5 L on a training day (gym, run or sport)', () {
    expect(target('2026-12-23'), 3.5); // Wed: workout
    expect(target('2026-12-26'), 3.5); // Sat: sport
  });

  test('+0.5 L on a rajma, chole or sprouts day, swaps included', () {
    expect(target('2026-12-21'), 4.0); // Mon: workout + sprouts
    expect(target('2026-12-22'), 4.0); // Tue: run + rajma
    expect(
      target(
        '2026-12-27',
        swaps: {
          'lunch': ['rajma'],
        },
      ),
      3.5,
    );
    expect(
      target(
        '2026-12-21',
        swaps: {
          'eve': ['tea'],
        },
      ),
      3.5, // sprouts swapped out
    );
  });

  test('+0.5 L from April to June', () {
    expect(target('2027-03-28'), 3.0); // Sun, March
    expect(target('2027-04-04'), 3.5); // Sun, April
    expect(target('2027-06-27'), 3.5); // Sun, June
    expect(target('2027-07-04'), 3.0); // Sun, July
  });

  test('all three extras stack', () {
    expect(target('2027-04-05'), 4.5); // Mon in April: workout + sprouts
  });

  test('hourly water reminders only when turned on; wind-down tip rotates', () {
    List<Reminder> at(String iso, {bool water = false}) => remindersFor(
      plan,
      planDay(plan, DateTime.parse('${iso}T00:00:00Z')),
      waterHourly: water,
    );
    expect(at('2026-12-21').where((r) => r.id.startsWith('water_')), isEmpty);
    final water = at(
      '2026-12-21',
      water: true,
    ).where((r) => r.id.startsWith('water_')).map((r) => r.time);
    expect(water.first, '09:30');
    expect(water.last, '19:30');
    expect(water.length, 11);

    String tip(String iso) =>
        at(iso).singleWhere((r) => r.id.startsWith('wind_down')).body!;
    expect(windDownTips, contains(tip('2026-12-21')));
    expect({tip('2026-12-21'), tip('2026-12-22'), tip('2026-12-23')}.length, 3);
  });
}
