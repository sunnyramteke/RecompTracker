import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/equipment.dart';
import 'package:recomp_tracker/engine/progression.dart';
import 'package:recomp_tracker/engine/readiness.dart';
import 'package:recomp_tracker/plan/plan.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

Exercise ex(String id, {int? repMin = 8, int? repMax = 10}) =>
    Exercise(id: id, name: id, sets: 3, repMin: repMin, repMax: repMax);

List<LoggedSet> sets(double w, List<int> reps, [double? rpe]) => [
  for (final r in reps) LoggedSet(w, r, rpe),
];

void main() {
  test('every exercise and substitute id has an equipment entry', () {
    final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());
    final ids = {
      for (final w in plan.workouts.values)
        for (final e in w.exercises) ...[e.id, ...e.substitutes],
    };
    expect(ids.where((i) => !equipmentOf.containsKey(i)), isEmpty);
  });

  group('progression', () {
    test('no history → start', () {
      expect(suggestNext(ex('squat'), const []).action, ProgressAction.start);
    });

    test('a blank RPE counts as 8: same suggestion as RPE 8, not as 9', () {
      List<List<LoggedSet>> h(double? rpe) => [
        sets(100, [10, 10, 10], rpe),
      ];
      expect(
        suggestNext(ex('squat'), h(null)).weightKg,
        suggestNext(ex('squat'), h(8)).weightKg,
      );
      expect(suggestNext(ex('squat'), h(9)).action, ProgressAction.hold);
    });

    test('all sets at repMax, RPE 8 → increase by equipment', () {
      final h = [
        sets(100, [10, 10, 10], 8),
      ];
      expect(suggestNext(ex('squat'), h).weightKg, 105); // barbell lower +5
      expect(
        suggestNext(ex('bb_bench'), h).weightKg,
        102.5,
      ); // barbell upper +2.5
      expect(
        suggestNext(ex('lat_pulldown'), h).weightKg,
        102.5,
      ); // cable default step
      expect(
        suggestNext(
          ex('lat_pulldown'),
          h,
          equipment: const EquipmentSettings(cableStep: 5),
        ).weightKg,
        105,
      );
    });

    test('dumbbell moves to the next owned size; no bigger size → hold', () {
      final h = [
        sets(12.5, [10, 10, 10]),
      ];
      const own = EquipmentSettings(dumbbells: [10, 12.5, 17.5]);
      expect(suggestNext(ex('db_bench'), h, equipment: own).weightKg, 17.5);
      final top = [
        sets(17.5, [10, 10, 10]),
      ];
      expect(
        suggestNext(ex('db_bench'), top, equipment: own).action,
        ProgressAction.hold,
      );
    });

    test('bodyweight → +1 rep target', () {
      final s = suggestNext(ex('pushup'), [
        sets(0, [10, 10, 10]),
      ]);
      expect((s.action, s.target), (ProgressAction.increase, 11));
    });

    test('RPE 8 passes, 8.5 holds', () {
      expect(
        suggestNext(ex('squat'), [
          sets(100, [10, 10], 8),
        ]).action,
        ProgressAction.increase,
      );
      expect(
        suggestNext(ex('squat'), [
          sets(100, [10, 10], 8.5),
        ]).action,
        ProgressAction.hold,
      );
    });

    test('one set at repMax−1 holds', () {
      final s = suggestNext(ex('squat'), [
        sets(100, [10, 10, 9], 7),
      ]);
      expect((s.action, s.weightKg), (ProgressAction.hold, 100));
    });

    test('AMRAP target = last reps + 1', () {
      final s = suggestNext(ex('pushup', repMin: null, repMax: null), [
        sets(0, [12, 10]),
      ]);
      expect(s.target, 13);
    });

    test('stall after 3 flat sessions → −10%', () {
      final flat = [
        sets(100, [8, 8, 8], 9),
        sets(100, [8, 8, 8], 9),
        sets(100, [8, 8, 8], 9),
      ];
      final s = suggestNext(ex('squat'), flat);
      expect((s.action, s.weightKg), (ProgressAction.stall, 90));
    });

    test('a gain in either load or reps within 3 sessions is not a stall', () {
      final moreReps = [
        sets(100, [8, 8, 8], 9),
        sets(100, [8, 8, 7], 9),
        sets(100, [8, 7, 7], 9),
      ];
      expect(suggestNext(ex('squat'), moreReps).action, ProgressAction.hold);
      expect(
        suggestNext(ex('squat'), moreReps.take(2).toList()).action,
        ProgressAction.hold,
      );
    });

    test('deload suggests 90% of last weight', () {
      final s = suggestNext(ex('squat'), [
        sets(100, [10, 10, 10], 7),
      ], loadFactor: 0.9);
      expect((s.action, s.weightKg), (ProgressAction.deload, 90));
    });
  });

  test('Epley e1RM, 10 reps or fewer only', () {
    expect(e1rm(100, 5), closeTo(116.67, 0.01));
    expect(e1rm(100, 10), closeTo(133.33, 0.01));
    expect(e1rm(100, 11), isNull);
  });

  group('readiness', () {
    const hr = <double>[60, 60, 60, 60];
    test('sleep < 6 is a light day, 6 is not', () {
      expect(isLightDay(sleepH: 5.5), isTrue);
      expect(isLightDay(sleepH: 6), isFalse);
    });
    test('HR ≥ average + 10 with ≥ 4 readings', () {
      expect(isLightDay(wakingHr: 70, previousHr: hr), isTrue);
      expect(isLightDay(wakingHr: 69, previousHr: hr), isFalse);
    });
    test('fewer than 4 readings skips the HR test', () {
      expect(
        isLightDay(wakingHr: 90, previousHr: const <double>[60, 60, 60]),
        isFalse,
      );
    });
    test('beta-blocker switch turns the HR test off, not the sleep test', () {
      expect(
        isLightDay(wakingHr: 90, previousHr: hr, betaBlocker: true),
        isFalse,
      );
      expect(isLightDay(sleepH: 5, betaBlocker: true), isTrue);
    });
  });
}
