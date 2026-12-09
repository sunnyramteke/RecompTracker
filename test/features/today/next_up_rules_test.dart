import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/engine/next_up.dart';
import 'package:recomp_tracker/features/today/today_next_up.dart';
import 'package:recomp_tracker/features/today/today_snapshot.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

/// Next Up through the real engine and [buildTodaySnapshot] at fixed clocks (02 Acceptance).
void main() {
  final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());

  NextUp at(String date, String time, {TodayRows rows = const TodayRows()}) =>
      buildTodaySnapshot(
        plan,
        parseDate(date),
        DateTime.parse('${date}T$time:00+05:30'),
        rows,
      ).nextUp;

  TimelineLogData done(String date, String key) =>
      TimelineLogData(date: date, itemKey: key, state: 'done');

  test('06:05 -> weigh-in', () {
    expect(at('2026-12-21', '06:05').kind, NextUpKind.weighIn);
  });

  test('06:40 with the weigh-in done -> session', () {
    final rows = TodayRows(marks: [done('2026-12-21', 'weighin')]);
    expect(at('2026-12-21', '06:40', rows: rows).kind, NextUpKind.session);
  });

  test('13:00 -> lunch', () {
    final n = at('2026-12-21', '13:00');
    expect((n.kind, n.item?.mealSlot), (NextUpKind.meal, 'lunch'));
  });

  test('Sunday 08:00 on a check-in day -> check-in', () {
    final rows = TodayRows(
      marks: [done('2026-12-20', 'weighin'), done('2026-12-20', 'meal:bf')],
    );
    expect(at('2026-12-20', '08:00', rows: rows).kind, NextUpKind.checkIn);
  });

  test('"in N min" labels', () {
    final now = DateTime.parse('2026-12-21T13:10:00+05:30');
    expect(whenLabel(13 * 60 + 30, now), 'in 20 min');
    expect(
      whenLabel(13 * 60 + 30, DateTime.parse('2026-12-21T13:35:00+05:30')),
      'now',
    );
    expect(
      whenLabel(13 * 60 + 30, DateTime.parse('2026-12-21T11:00:00+05:30')),
      'next',
    );
  });
}
