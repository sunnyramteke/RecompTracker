import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/engine/plan_clock.dart';
import 'package:recomp_tracker/engine/smoking.dart';
import 'package:recomp_tracker/plan/plan.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

late final Plan plan;

void main() {
  setUpAll(
    () => plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync()),
  );
  final start = DateTime.utc(2026, 12, 7);
  DateTime d(String iso) => parseDate(iso);

  // 14-day fixture: weeks 1–2, one day over baseline (12) and one unlogged day.
  final fixture = {
    for (final (i, n) in [9, 8, 9, 7, 12, 9, 9, 8, 8, 7, 0, 8, 6, 8].indexed)
      if (i != 10) start.add(Duration(days: i)): n,
  };

  group('money saved', () {
    // A fixed clock: "now" is the morning of day 15 (2026-12-21, IST).
    final clock = FixedClock(DateTime.utc(2026, 12, 21, 3));
    final today = planDateOf(clock.now());

    test('14-day fixture sums only finished days, never negative per day', () {
      expect(today, d('2026-12-21'));
      // Per day: 1,2,1,3,0 (12 > 10 → 0, not −2),1,1,2,2,3,10 (unlogged),2,4,2 = 34.
      expect(
        moneySaved(fixture, start, today, baseline: 10, price: 18),
        34 * 18,
      );
    });

    test('this week, and a non-default price', () {
      expect(
        moneySaved(fixture, d('2026-12-14'), today, baseline: 10, price: 20),
        (2 + 2 + 3 + 10 + 2 + 4 + 2) * 20,
      );
    });

    test('today does not count until it is over; empty range is 0', () {
      expect(moneySaved({today: 0}, today, today, baseline: 10, price: 18), 0);
    });

    test('a day over baseline adds 0, so the total never drops', () {
      final before = moneySaved(
        fixture,
        start,
        d('2026-12-11'),
        baseline: 10,
        price: 18,
      );
      final after = moneySaved(
        fixture,
        start,
        d('2026-12-12'),
        baseline: 10,
        price: 18,
      );
      expect(after, before); // 2026-12-11 had 12
    });
  });

  group('trigger insight', () {
    test('most common tag, out of all cigarettes', () {
      expect(
        triggerInsight([
          ...List.filled(5, 'tea'),
          'stress',
          'stress',
          null,
          'other',
        ]),
        'Most cigarettes this week came after tea (5 of 9).',
      );
    });

    test('ties go to the first trigger in prompt order', () {
      expect(
        triggerInsight(['boredom', 'meal']),
        'Most cigarettes this week came after a meal (1 of 2).',
      );
    });

    test('nothing tagged, or only "other": no insight', () {
      expect(triggerInsight([]), isNull);
      expect(triggerInsight([null, null]), isNull);
      expect(triggerInsight(['other']), isNull);
    });
  });

  group('smoke-free mode and slips', () {
    test('2027-02-08 is week 10: target 0, smoke-free mode', () {
      final week = planDay(plan, d('2027-02-08')).week;
      expect(week, 10);
      expect(smokeFreeMode(plan, week), isTrue);
      expect(smokeFreeMode(plan, planDay(plan, d('2027-02-07')).week), isFalse);
    });

    test('a slip is a cigarette on or after the quit date', () {
      expect(isSlip(plan, d('2027-02-15'), 1), isTrue);
      expect(isSlip(plan, d('2027-02-14'), 1), isFalse);
      expect(isSlip(plan, d('2027-03-01'), 0), isFalse);
    });

    test('best smoke-free run', () {
      expect(bestSmokeFreeDays(fixture, start, d('2026-12-21')), 1);
      expect(
        bestSmokeFreeDays(
          {d('2027-02-16'): 1},
          d('2027-02-10'),
          d('2027-02-20'),
        ),
        6,
      );
    });
  });

  group('smoking card model', () {
    test('week 1: limit 9, taper, 68 days to quit on 9 Dec 2026', () {
      final m = buildSmokingCard(
        plan,
        d('2026-12-09'),
        perDay: {
          start: 9,
          start.add(const Duration(days: 1)): 8,
          d('2026-12-09'): 10,
        },
        resistedDates: [d('2026-12-08'), d('2026-12-09'), d('2026-12-14')],
      );
      expect(m.week, 1);
      expect(m.limit, 9);
      expect(m.mode, SmokingMode.taper);
      expect(m.daysToQuit, 68);
      expect(m.moneySavedInr, 54); // Mon 9, Tue 8 at 18; today excluded
      expect(m.resistedThisWeek, 2);
      expect(m.today, 10);
      expect(m.overLimit, isTrue);
      expect(m.smokeFreeSince, isNull);
    });

    test(
      'week 10 (8 Feb 2027) is smoke-free; after quit date, since 15 Feb',
      () {
        final m = buildSmokingCard(
          plan,
          d('2027-02-08'),
          perDay: {d('2027-02-06'): 1},
          resistedDates: [],
        );
        expect(m.week, 10);
        expect(m.limit, 0);
        expect(m.mode, SmokingMode.smokeFree);
        expect(m.overLimit, isFalse);
        expect(m.smokeFreeDays, 1);
        final after = buildSmokingCard(
          plan,
          d('2027-02-20'),
          perDay: {},
          resistedDates: [],
        );
        expect(after.daysToQuit, 0);
        expect(shortDate(after.smokeFreeSince!), '15 Feb');
      },
    );
  });

  test('Indian digit grouping', () {
    expect(formatInr(0), '₹0');
    expect(formatInr(54), '₹54');
    expect(formatInr(1234), '₹1,234');
    expect(formatInr(123456), '₹1,23,456');
    expect(formatInr(12345678), '₹1,23,45,678');
  });

  test('sleep last night', () {
    final s = sleepLastNight('23:05', '06:15')!;
    expect(s.range, '23:05 – 06:15');
    expect(s.hours, closeTo(7 + 10 / 60, 1e-9));
    expect(sleepLastNight(null, '06:15'), isNull);
  });
}
