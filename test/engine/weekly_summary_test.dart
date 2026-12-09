import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/weekly_summary.dart';

// Fixture: plan week 2 (Mon 2026-12-14 .. Sun 2026-12-20), hand-calculated.
final dates = [for (var i = 0; i < 7; i++) DateTime.utc(2026, 12, 14 + i)];
const steps = [6000, 7000, 8000, 5000, 6000, 7000, null];
const cigs = [5, 4, 0, 3, null, 0, 2];
const sleep = [7.0, null, 6.0, null, 8.0, null, null];
const weights = {'2026-12-14': 65.4, '2026-12-16': 65.2, '2026-12-18': 65.0};
const prevWeights = {
  '2026-12-07': 66.0,
  '2026-12-10': 65.6,
  '2026-12-13': 65.8,
};

Map<String, DayFacts> fixtureDays() => {
  for (final e in prevWeights.entries) e.key: DayFacts(weightKg: e.value),
  for (var i = 0; i < 7; i++)
    '2026-12-${14 + i}': DayFacts(
      weightKg: weights['2026-12-${14 + i}'],
      steps: steps[i],
      proteinHit: i != 3, // 6 of 7
      cigarettes: cigs[i],
      sleepH: sleep[i],
    ),
};

WeekSummary fixture({
  Map<String, DayFacts>? days,
  Set<String> trained = const {'2026-12-14', '2026-12-18'},
  List<String> pbs = const [],
  String? milestone,
  Map<String, int> streaks = const {'Protein': 6, 'Logging': 1},
  Map<String, double> waists = const {'2026-12-06': 90, '2026-12-19': 89},
}) => summarizeWeek(
  week: 2,
  dates: dates,
  days: days ?? fixtureDays(),
  waists: waists,
  scheduled: const {'2026-12-14', '2026-12-16', '2026-12-18'},
  trained: trained,
  stepsTarget: 7000,
  cravingsResisted: 2,
  pbs: pbs,
  milestoneMet: milestone,
  streaks: streaks,
);

void main() {
  test('fixture week matches hand-calculated values', () {
    final s = fixture();
    expect(s.weightAvg, closeTo(65.2, 1e-9)); // (65.4 + 65.2 + 65.0) / 3
    expect(s.weightPrevAvg, closeTo(65.8, 1e-9)); // (66.0 + 65.6 + 65.8) / 3
    expect((s.waist, s.waistPrev), (89.0, 90.0));
    expect((s.sessionsDone, s.sessionsScheduled), (2, 3));
    expect(s.proteinDays, 6);
    expect(s.stepsAvg, 6500); // 39,000 / 6 logged days
    expect(s.cigarettesPerDay, 2.0); // 14 / 7, unlogged = 0
    expect(s.smokeFreeDays, 3);
    expect(s.sleepAvg, 7.0);
    expect(s.highlight, 'Protein streak: 6 days');
    expect(s.focus, 'Get all sessions in'); // 2/3 < 80%
    expect(s.lines, [
      ('Weight', '65.2 kg avg (−0.6)'),
      ('Waist', '89.0 cm (−1.0)'),
      ('Training', '2/3 sessions'),
      ('Protein', '6/7 days'),
      ('Steps', 'avg 6500 vs 7000'),
      (
        'Habits',
        '2.0 cigarettes/day · 3 smoke-free days · sleep 7.0 h · 2 cravings resisted',
      ),
    ]);
  });

  test('round-trips through json', () {
    final s = fixture();
    final back = WeekSummary.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    expect(back.toJson(), s.toJson());
  });

  test('waist only if measured in the last 14 days', () {
    final s = fixture(waists: const {'2026-12-05': 91, '2026-12-06': 90});
    expect(s.waist, isNull);
    expect(s.lines[1].$2, 'not measured in the last 14 days');
  });

  test('highlight order: PB, milestone, longest streak, waist drop', () {
    expect(
      fixture(
        pbs: ['Squat e1RM 80 kg'],
        milestone: 'Week 12 milestone',
      ).highlight,
      'New PB: Squat e1RM 80 kg',
    );
    expect(
      fixture(milestone: 'Week 12 milestone').highlight,
      'Week 12 milestone met',
    );
    expect(fixture(streaks: const {}).highlight, 'Waist down 1.0 cm');
    expect(
      fixture(streaks: const {}, waists: const {'2026-12-19': 89}).highlight,
      isNull,
    );
  });

  test('one focus: first matching rule', () {
    final all = {'2026-12-14', '2026-12-16', '2026-12-18'};
    Map<String, DayFacts> days(DayFacts Function(int i) f) => {
      for (var i = 0; i < 7; i++) '2026-12-${14 + i}': f(i),
    };
    expect(
      fixture(days: days((i) => DayFacts(proteinHit: i < 4))).focus,
      'Hit protein on 6 days',
    );
    expect(
      fixture(
        days: days((_) => const DayFacts(proteinHit: true, steps: 6299)),
        trained: all,
      ).focus,
      'Add the post-lunch walk',
    );
    expect(
      fixture(
        days: days(
          (_) => const DayFacts(proteinHit: true, steps: 6300, sleepH: 6.4),
        ),
        trained: all,
      ).focus,
      'In bed by 23:15 on class nights',
    );
    expect(
      fixture(
        days: days(
          (_) => const DayFacts(proteinHit: true, steps: 7000, sleepH: 6.5),
        ),
        trained: all,
      ).focus,
      'Keep going',
    );
  });

  test('sleep splits class nights from other nights (night = evening before the logged date)', () {
    // Sleep logged Mon 14 (Sun night) 7 h, Wed 16 (Tue night) 6 h, Fri 18 (Thu night) 8 h.
    final s = summarizeWeek(
      week: 2,
      dates: dates,
      days: fixtureDays(),
      scheduled: const {},
      trained: const {},
      stepsTarget: 7000,
      classNights: const {'Tue'},
    );
    expect(s.sleepClassNights, 6.0);
    expect(s.sleepOtherNights, 7.5);
    expect(
      s.lines.last.$2,
      contains('sleep 7.0 h (class nights 6.0, others 7.5)'),
    );
    final back = WeekSummary.fromJson(jsonDecode(jsonEncode(s.toJson())));
    expect((back.sleepClassNights, back.sleepOtherNights), (6.0, 7.5));
    expect(fixture().sleepClassNights, isNull); // no class nights set
  });
}
