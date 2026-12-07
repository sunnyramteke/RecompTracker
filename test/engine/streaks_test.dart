import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/streaks.dart';

void main() {
  test('current and best; null holds', () {
    expect(streakOf([]), const Streak(0, 0));
    expect(streakOf([true, true, false, true]), const Streak(1, 2));
    expect(streakOf([true, null, true, true]), const Streak(3, 3));
    expect(streakOf([true, true, true, false]), const Streak(0, 3));
  });

  group('training weeks', () {
    const week = ['2027-01-04', '2027-01-06', '2027-01-08'];
    test('all scheduled sessions done counts the week', () {
      expect(trainingWeek(week, week.toSet(), const {}), true);
      expect(trainingWeek(const [], const {}, const {}), isNull);
    });
    test('a miss resets', () {
      expect(trainingWeek(week, {'2027-01-04', '2027-01-06'}, const {}), false);
      expect(
        trainingWeek(
          week,
          {'2027-01-04', '2027-01-06'},
          {'2027-01-08': 'tired'},
        ),
        false,
      );
    });
    test('sick-day skip does not reset the streak', () {
      final sick = trainingWeek(
        week,
        {'2027-01-04', '2027-01-06'},
        {'2027-01-08': 'sick'},
      );
      expect(sick, isNull);
      expect(streakOf([true, true, sick, true]), const Streak(3, 3));
      expect(streakOf([true, true, false, true]), const Streak(1, 2));
    });
  });

  group('day streaks', () {
    final from = DateTime.utc(2027, 1, 1);
    final today = DateTime.utc(2027, 1, 5);
    test('today counts once hit, and an unhit today does not reset', () {
      bool all(DateTime _) => true;
      bool notToday(DateTime d) => d != today;
      expect(dayStreak(from, today, all), const Streak(5, 5));
      expect(dayStreak(from, today, notToday), const Streak(4, 4));
    });
    test('smoke-free waits for the day to end', () {
      expect(
        dayStreak(from, today, (_) => true, waitForDayEnd: true),
        const Streak(4, 4),
      );
    });
    test('a missed day resets; best is kept', () {
      final miss = DateTime.utc(2027, 1, 3);
      expect(dayStreak(from, today, (d) => d != miss), const Streak(2, 2));
      expect(
        dayStreak(from, today, (d) => d.isBefore(miss)),
        const Streak(0, 2),
      );
    });
    test('before the start: nothing', () {
      expect(dayStreak(today, from, (_) => true), const Streak(0, 0));
    });
  });
}
