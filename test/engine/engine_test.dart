import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/core/range.dart';
import 'package:recomp_tracker/engine/nutrition.dart';
import 'package:recomp_tracker/engine/plan_clock.dart';
import 'package:recomp_tracker/engine/reminders.dart';
import 'package:recomp_tracker/engine/running.dart';
import 'package:recomp_tracker/engine/schedule_resolver.dart';
import 'package:recomp_tracker/engine/smoking.dart';
import 'package:recomp_tracker/engine/supplements.dart';
import 'package:recomp_tracker/plan/plan.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

late final Plan plan;

PlanDay day(String iso) => planDay(plan, DateTime.parse('${iso}T00:00:00Z'));
TodaySession session(String iso) => resolveSession(plan, day(iso));
List<String> tokens(String iso) =>
    session(iso).parts.map((p) => p.token).toList();
RunPlan run(String iso) => session(iso).parts.whereType<RunPart>().single.run;
WorkoutPart workout(String iso) =>
    session(iso).parts.whereType<WorkoutPart>().single;
List<String> due(int week, {Set<String> on = const {}}) =>
    supplementsDue(plan, week, conditionsMet: on).map((s) => s.id).toList();

void main() {
  setUpAll(
    () => plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync()),
  );

  group('SPEC §13 acceptance', () {
    test('2026-12-06 before start', () {
      expect(day('2026-12-06').status, PlanStatus.beforeStart);
      expect(session('2026-12-06').parts, isEmpty);
    });

    test('2026-12-07 week 1, phase 0, P0_LIGHT, not deload', () {
      final d = day('2026-12-07');
      expect(
        (d.status, d.week, d.phase!.id, d.isDeload),
        (PlanStatus.active, 1, 0, false),
      );
      expect(tokens('2026-12-07'), ['P0_LIGHT']);
    });

    test('2026-12-20 week 2, REST+YOGA, check-in due', () {
      final d = day('2026-12-20');
      expect(d.week, 2);
      expect(session('2026-12-20').token, 'REST+YOGA');
      expect(d.isCheckInDay, isTrue);
      expect(day('2026-12-19').isCheckInDay, isFalse);
      expect(day('2027-01-03').isCheckInDay, isTrue);
    });

    test('2026-12-21 week 3, phase 1, phaseWeek 1 → P1_FBA', () {
      final d = day('2026-12-21');
      expect((d.week, d.phase!.id, d.phaseWeek), (3, 1, 1));
      expect(tokens('2026-12-21'), ['P1_FBA']);
    });

    test('2026-12-22 run-walk + core + upper circuit', () {
      expect(tokens('2026-12-22'), ['RUNWALK', 'CORE', 'P1_UPPER_CIRCUIT']);
      expect(run('2026-12-22').description, '8x(1 min jog + 2 min walk)');
    });

    test('2026-12-23 P1_FBB', () => expect(tokens('2026-12-23'), ['P1_FBB']));

    test('2026-12-28 week 4, phaseWeek 2 → P1_FBB', () {
      expect((day('2026-12-28').week, day('2026-12-28').phaseWeek), (4, 2));
      expect(tokens('2026-12-28'), ['P1_FBB']);
      expect(tokens('2026-12-30'), ['P1_FBA']); // B-A-B in even weeks
    });

    test('2027-01-25 week 8, phaseWeek 6 → P1_FBB, deload', () {
      final d = day('2027-01-25');
      expect((d.week, d.phaseWeek, d.isDeload), (8, 6, true));
      final w = workout('2027-01-25');
      expect(w.token, 'P1_FBB');
      for (final p in w.exercises) {
        expect(p.sets, (p.exercise.sets / 2).ceil());
        expect(p.loadFactor, 0.9);
      }
      expect(w.exercises.first.sets, 2); // 3 → 2
    });

    test('2027-01-31 photo analysis due', () {
      expect(day('2027-01-31').isPhotoDay, isTrue);
      expect(day('2027-01-24').isPhotoDay, isFalse);
      expect(day('2027-03-28').isPhotoDay, isTrue); // +8 weeks
    });

    test('2027-02-08 week 10, cigarette target 0', () {
      expect(day('2027-02-08').week, 10);
      expect(cigaretteTarget(plan, 10), 0);
      expect(cigaretteTarget(plan, 1), 9);
      expect(cigaretteTarget(plan, 30), 0);
    });

    test('2027-03-08 week 14 maintenance → 2,250 kcal', () {
      expect(day('2027-03-08').week, 14);
      final k = kcalTarget(plan, 14);
      expect((k.kcal, k.maintenance), (const Range.single(2250), true));
    });

    test('2027-03-15 week 15, phase 2 → P2_UA, 1,900–1,950 kcal', () {
      expect((day('2027-03-15').week, day('2027-03-15').phase!.id), (15, 2));
      expect(tokens('2027-03-15'), ['P2_UA']);
      expect(kcalTarget(plan, 15).kcal, const Range(1900, 1950));
    });

    test('2027-05-05 week 22 → interval 5x800 m', () {
      expect(day('2027-05-05').week, 22);
      expect(run('2027-05-05').kind, RunKind.intervals);
      expect(run('2027-05-05').description, startsWith('5x800 m @ 5:50/km'));
    });

    test('2027-04-21 week 20 → deload, easy 25 min, ashwagandha off', () {
      final d = day('2027-04-21');
      expect((d.week, d.isDeload), (20, true));
      expect(run('2027-04-21').kind, RunKind.easy);
      expect(run('2027-04-21').minutes, const Range.single(25));
      expect(due(20, on: {'ashwagandha'}), isNot(contains('ashwagandha')));
    });

    test('2027-05-19 week 24 → ashwagandha on only with its condition', () {
      expect(day('2027-05-19').week, 24);
      expect(due(24, on: {'ashwagandha'}), contains('ashwagandha'));
      expect(due(24), isNot(contains('ashwagandha')));
    });

    test(
      '2027-07-05 week 31, phase 3 → P2_UA + P3, 2,250–2,300 kcal, additions',
      () {
        expect((day('2027-07-05').week, day('2027-07-05').phase!.id), (31, 3));
        final s = session('2027-07-05');
        expect(s.parts.map((p) => p.token), ['P2_UA']);
        expect(s.phase3, isTrue);
        expect(kcalTarget(plan, 31).kcal, const Range(2250, 2300));
        expect(week31Additions(plan, 31), hasLength(3));
        expect(week31Additions(plan, 30), isEmpty);
      },
    );

    test('2027-12-06 week 53 → plan complete', () {
      expect(day('2027-12-05').status, PlanStatus.active);
      expect(day('2027-12-06').week, 53);
      expect(day('2027-12-06').status, PlanStatus.complete);
    });
  });

  group('schedule resolver', () {
    test('every schedule token resolves on every day of the plan', () {
      for (var i = 0; i < 52 * 7; i++) {
        final d = planDay(plan, plan.startDate.add(Duration(days: i)));
        final s = resolveSession(plan, d);
        expect(s.parts, isNotEmpty, reason: '${d.date}');
        expect(s.parts.whereType<UnknownPart>(), isEmpty, reason: '${d.date}');
      }
    });

    test('unknown token becomes plain text, no crash', () {
      final bad = plan.copyWith(
        schedule: {
          ...plan.schedule,
          '0': {...plan.schedule['0']!, 'Mon': 'P0_LIGHT+SURPRISE'},
        },
      );
      final parts = resolveSession(bad, planDay(bad, plan.startDate)).parts;
      expect(
        parts.last,
        isA<UnknownPart>().having((p) => p.token, 'token', 'SURPRISE'),
      );
    });

    test('light day keeps first exercise and mobility only', () {
      final s = resolveSession(plan, day('2026-12-22'), lightDay: true);
      expect(s.parts, hasLength(2));
      final w = s.parts.first as WorkoutPart;
      expect(
        (w.token, w.exercises.single.exercise.id),
        ('P1_UPPER_CIRCUIT', 'pushup'),
      );
      expect((s.parts.last as ChecklistPart).items, plan.dailyMobility);
    });
  });

  group('running', () {
    test('phase 2 interval gaps (weeks 20, 26, 30) → easy 25 min', () {
      // Wednesdays of weeks 20, 26, 30
      for (final iso in ['2027-04-21', '2027-06-02', '2027-06-30']) {
        expect(run(iso).description, 'Easy run 25 min', reason: iso);
      }
    });

    test('phase 2 long run uses a Range', () {
      final r = run('2027-05-08'); // week 22 Sat
      expect(
        (r.kind, r.minutes, r.orSport),
        (RunKind.long, const Range(35, 40), true),
      );
    });

    test('test weeks make Saturday a 5 km time trial', () {
      expect(run('2027-07-03').kind, RunKind.test); // week 30
      expect(run('2027-07-03').description, contains('5 km < 35 min'));
      expect(
        run('2027-12-04').description,
        contains('5 km < 30 min'),
      ); // week 52
    });

    test('phase 3 Wednesday: tempo odd phaseWeek, 1 km repeats even, easy on deload', () {
      expect(run('2027-07-07').kind, RunKind.tempo); // week 31, phaseWeek 1
      expect(run('2027-07-14').kind, RunKind.repeats); // week 32
      expect(run('2027-07-14').description, startsWith('5x1 km'));
      expect(run('2027-08-11').kind, RunKind.easy); // week 36 deload
    });

    test('phase 1 deload keeps run-walk at easy pace', () {
      expect(run('2027-01-26').kind, RunKind.runWalk); // week 8 Tue
      expect(
        run('2027-01-26').description,
        '4x(4 min jog + 1.5 min walk) (easy pace)',
      );
    });
  });

  group('nutrition', () {
    test('accepted offset applies; below 1,700 → talk to doctor', () {
      expect(
        kcalTarget(plan, 5, kcalOffset: -150).kcal,
        const Range(1750, 1800),
      );
      expect(kcalTarget(plan, 5, kcalOffset: -250).talkToDoctor, isTrue);
    });

    test('menu by weekday, ordered by time, repeats counted, empty slot', () {
      final menu = menuFor(plan, day('2026-12-07')); // Mon
      expect(menu.map((m) => m.slot), [
        'pre',
        'bf',
        'mm',
        'lunch',
        'eve',
        'dinner',
        'late',
      ]);
      expect(menu.first.items, isEmpty);
      final roti = menu.firstWhere((m) => m.slot == 'lunch').items.first;
      expect((roti.foodId, roti.count), ('roti', 2));
    });

    test('day totals match mealPlanTotals; a swap replaces the slot', () {
      final mon = menuFor(plan, day('2026-12-07'));
      expect(dayTotals(mon).kcal, closeTo(plan.mealPlanTotals['Mon']!.kcal, 1));
      final lunch = mon.firstWhere((m) => m.slot == 'lunch');
      expect(lunch.foodIds.where((id) => id == 'roti').length, 2);

      final swapped = menuFor(
        plan,
        day('2026-12-07'),
        swaps: {
          'lunch': ['banana', 'banana', 'gone'],
        },
      );
      final l = swapped.firstWhere((m) => m.slot == 'lunch');
      expect(l.swapped, isTrue);
      expect(l.foodIds, ['banana', 'banana']); // unknown id skipped
      expect(l.macros.kcal, 2 * plan.foods['banana']!.kcal);
      expect(
        dayTotals(swapped).kcal,
        closeTo(dayTotals(mon).kcal - lunch.macros.kcal + l.macros.kcal, 0.01),
      );
      expect(dayTotals(swapped, eaten: {'lunch'}).kcal, l.macros.kcal);
      expect(dayTotals(swapped, eaten: {}).kcal, 0);
    });

    test('protein hit at target min, or by hand', () {
      final t = nutritionTargetFor(plan, 1); // 125–135 g
      expect(proteinHit(124.9, t), isFalse);
      expect(proteinHit(125, t), isTrue);
      expect(proteinHit(0, t, manual: true), isTrue);
    });

    test('steps by week range', () {
      expect(
        [stepsTarget(plan, 1), stepsTarget(plan, 3), stepsTarget(plan, 7)],
        [7000, 8000, 10000],
      );
    });
  });

  group('supplements', () {
    test(
      'ashwagandha cycle: on 8–19, off 20–23, on 24–35, off 36–39, on 40–51',
      () {
        final on = [
          for (var w = 1; w <= 52; w++)
            if (ashwagandhaOn(w, 8)) w,
        ];
        expect(on, [
          for (var w = 8; w <= 19; w++) w,
          for (var w = 24; w <= 35; w++) w,
          for (var w = 40; w <= 51; w++) w,
        ]);
      },
    );

    test('start week and conditions', () {
      expect(due(1), ['whey', 'creatine']);
      expect(
        due(2, on: {'isabgol'}),
        isNot(contains('isabgol')),
      ); // starts week 3
      expect(due(3, on: {'isabgol', 'vitd'}), containsAll(['isabgol', 'vitd']));
      expect(supplementsDue(plan, 3, disabled: {'creatine'}).map((s) => s.id), [
        'whey',
      ]);
    });
  });

  group('smoking', () {
    final start = DateTime.utc(2026, 12, 7);
    DateTime d(String iso) => DateTime.parse('${iso}T00:00:00Z');
    test('smoke-free days count whole days since the last cigarette', () {
      expect(
        smokeFreeDays(d('2027-02-20'), d('2027-02-20'), start),
        0,
      ); // smoked today
      expect(
        smokeFreeDays(d('2027-02-20'), d('2027-02-19'), start),
        0,
      ); // yesterday not clean
      expect(smokeFreeDays(d('2027-02-20'), d('2027-02-17'), start), 2);
      expect(
        smokeFreeDays(d('2026-12-07'), null, start),
        0,
      ); // nothing logged: from plan start
      expect(smokeFreeDays(d('2026-12-10'), null, start), 3);
    });
  });

  group('reminders', () {
    List<String> at(
      String iso, {
      Set<String> on = const {},
      Set<String> nights = const {},
      Map<String, String> times = const {},
    }) => remindersFor(
      plan,
      day(iso),
      conditionsMet: on,
      classNights: nights,
      times: times,
    ).map((r) => '$r').toList();

    test('training day names the session; rest day has no gym reminder', () {
      expect(at('2026-12-21'), contains('06:25 Gym: Full Body A'));
      expect(at('2026-12-20').where((r) => r.contains('Gym')), isEmpty);
    });

    test('isabgol only when due; creatine with breakfast', () {
      expect(at('2026-12-21'), contains('22:45 Post-class snack'));
      expect(
        at('2026-12-21', on: {'isabgol'}),
        contains('22:45 Post-class snack + isabgol (2 h apart from medicine)'),
      );
      expect(at('2026-12-21'), contains('07:55 Breakfast + creatine'));
    });

    test('class night moves wind-down to 23:00; times are editable', () {
      expect(at('2026-12-21'), contains('22:15 Wind down, phone away'));
      expect(
        at('2026-12-21', nights: {'Mon'}),
        contains('23:00 Wind down, phone away'),
      );
      expect(
        at('2026-12-21', times: {'notif_wake': '05:45'}).first,
        '05:45 Water 300 ml + log weight and waking HR',
      );
    });

    test('hourly stand on weekdays only; check-in on check-in Sundays; none outside the plan', () {
      expect(at('2026-12-21').where((r) => r.contains('Stand')).length, 9);
      expect(at('2026-12-20').where((r) => r.contains('Stand')), isEmpty);
      expect(at('2026-12-20'), contains('08:00 Check-in due today'));
      expect(at('2026-12-13').where((r) => r.contains('Check-in')), isEmpty);
      expect(at('2026-12-06'), isEmpty);
      expect(at('2027-12-06'), isEmpty);
    });
  });
}
