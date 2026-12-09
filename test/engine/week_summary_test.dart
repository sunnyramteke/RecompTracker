import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/engine/week_summary.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

void main() {
  final plan = parsePlan(File('assets/plan/plan.json').readAsStringSync());
  // Wed 9 Dec 2026, week 1.
  final today = planDateOf(
    FixedClock(DateTime.utc(2026, 12, 9, 4)).now(),
  );

  test('week 1 titles Mon..Sun', () {
    final w = buildWeek(plan, today, {});
    expect(
      w.days.map((d) => d.weekday).join(' '),
      'Mon Tue Wed Thu Fri Sat Sun',
    );
    expect(w.days.map((d) => d.title).toList(), [
      'Light full body',
      'Walk 30 min + mobility',
      'Light full body',
      'Walk 30 min + mobility',
      'Light full body',
      'Football, badminton or swim',
      'Rest + 30-min yoga',
    ]);
    expect(w.days[0].tokens, ['P0_LIGHT']);
    expect(
      w.days[0].subtitle,
      matches(RegExp(r'^\d+ exercises · about \d+ min$')),
    );
    expect(w.days[2].isToday, isTrue);
    expect(w.days.where((d) => d.isToday), hasLength(1));
  });

  test('statuses from logs', () {
    final w = buildWeek(plan, today, {
      '2026-12-07': const DayLog({'session'}),
      '2026-12-08': const DayLog({'walk'}), // mobility missing
      '2026-12-09': const DayLog(),
      '2026-12-13': const DayLog({'YOGA'}),
    });
    expect(w.days.map((d) => d.status).toList(), [
      DayStatus.done,
      DayStatus.partial,
      DayStatus.upcoming, // today, not yet done
      DayStatus.upcoming,
      DayStatus.upcoming,
      DayStatus.upcoming,
      DayStatus.rest, // rest regardless of yoga
    ]);
    expect(w.sessionsDone, 1);
    expect(w.sessionsPlanned, 6);
  });

  test('past undone day is missed; N of M excludes rest', () {
    final w = buildWeek(plan, today, {
      '2026-12-08': const DayLog({'walk', 'MOBILITY'}),
    });
    expect(w.days[0].status, DayStatus.missed);
    expect(w.days[1].status, DayStatus.done);
    expect(w.sessionsDone, 1);
    expect(w.sessionsPlanned, 6);
  });

  test('light day badge only today and only on strength', () {
    final w = buildWeek(plan, today, {}, lightDay: true);
    expect(w.days[2].badges, ['Light day']);
    expect(w.days[0].badges, isEmpty);
  });

  test('deload week 8 badge', () {
    final w8 = buildWeek(plan, DateTime.utc(2027, 1, 27), {});
    expect(w8.days.every((d) => d.badges.contains('Deload')), isTrue);
  });

  test('maintenance week 14 badge', () {
    final w = buildWeek(plan, DateTime.utc(2027, 3, 10), {}); // week 14
    expect(w.days.first.badges, contains('Maintenance week'));
  });
}
