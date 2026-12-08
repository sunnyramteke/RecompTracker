import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/checkin.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

Adjustment wk(double dW, {double? dWaist, int week = 5}) =>
    adjust(week: week, wNow: 65 + dW, wPrev: 65, dWaist: dWaist);

void main() {
  group('SPEC §5.7 adjustment table', () {
    test('rule 1 below −1.5, boundary is rule 5', () {
      expect(wk(-1.51).rule, '1');
      expect(wk(-1.51).kcal, 150);
      expect(wk(-1.5, dWaist: -2).rule, '5');
    });

    test('rule 4 on track −1.0..−0.6 inclusive', () {
      expect(wk(-1.0).rule, '4');
      expect(wk(-0.6).rule, '4');
      expect(wk(-0.5).rule, '5');
    });

    test('rules 2 and 3 above −0.4, by waist', () {
      expect(wk(-0.39, dWaist: -1.0).rule, '2');
      expect(wk(-0.4, dWaist: -1.0).rule, '5'); // −0.4 is not > −0.4
      final r3 = wk(0.2, dWaist: 0);
      expect((r3.rule, r3.kcal, r3.steps, r3.choice), ('3', -150, 2000, true));
      expect(wk(0, dWaist: -0.5).rule, '5');
      expect(wk(0).rule, '5'); // no earlier waist
    });

    test('not enough data', () {
      expect(adjust(week: 5, wNow: 65), same(notEnoughData));
    });

    test('weeks 31–52: more than +1.0 kg over 4 weeks → −150 kcal', () {
      expect(adjust(week: 31, wNow: 66.1, wMonthAgo: 65).kcal, -150);
      expect(adjust(week: 31, wNow: 66, wMonthAgo: 65).actionable, false);
    });
  });

  test('windowMean needs 10 readings in 14 days', () {
    final end = DateTime.utc(2026, 12, 20);
    final w = {
      for (var i = 0; i < 10; i++)
        isoDate(end.subtract(Duration(days: i))): 65.0 + i,
    };
    expect(windowMean(w, end), 69.5);
    w.remove(isoDate(end));
    expect(windowMean(w, end), isNull);
  });

  test('advice flags: HR +5 and two lifts dropping', () {
    SetPoint s(String d, String ex, double w) => SetPoint(d, ex, w, 5, null);
    final sets = [
      for (final ex in ['squat', 'deadlift']) ...[
        s('1', ex, 100),
        s('2', ex, 95),
        s('3', ex, 90),
      ],
    ];
    expect(adviceFlags(sets, hrNow: 70, hrPrev: 65), hasLength(2));
    expect(adviceFlags(sets.take(3), hrNow: 70, hrPrev: 66), isEmpty);
  });

  test('top set and e1RM', () {
    final sets = [
      const SetPoint('1', 'squat', 60, 8, 7),
      const SetPoint('1', 'squat', 70, 5, 8),
    ];
    expect(topSet(sets, 'squat'), '70×5@8');
    expect(topSet(sets, 'bb_bench'), isNull);
    expect(
      e1rmSeries(sets, 'squat').single.value,
      closeTo(70 * (1 + 5 / 30), 1e-9),
    );
  });

  test('PHOTO_SUMMARY parse', () {
    expect(
      parsePhotoSummary('PHOTO_SUMMARY | 20 | 24 | mild | slight | core')!
          .bfHigh,
      24,
    );
    expect(parsePhotoSummary('PHOTO_SUMMARY | 20'), isNull);
  });

  test('milestones: met / close / behind against real plan.json', () {
    final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());
    final m = nextMilestone(plan.milestones, 5)!;
    expect(m['week'], 12);
    MilestoneStatus st(List<MilestoneRow> r, String label) =>
        r.firstWhere((x) => x.label == label).status;
    var rows = milestoneRows(m, weightKg: 62.5, waistCm: 100, pullups: 3);
    expect(st(rows, 'Weight kg'), MilestoneStatus.met);
    expect(st(rows, 'Waist cm (max)'), MilestoneStatus.behind);
    expect(st(rows, 'Pull-ups'), MilestoneStatus.met);
    expect(st(rows, 'Push-ups'), MilestoneStatus.unknown);
    rows = milestoneRows(m, waistCm: 90, pushups: 19);
    expect(st(rows, 'Push-ups'), MilestoneStatus.close);
    expect(nextMilestone(plan.milestones, 60)!['week'], 52);
  });

  test('report has the SPEC §8 lines', () {
    final text = buildReport(
      const ReportData(
        week: 2,
        phase: 0,
        date: '2026-12-20',
        wNow: 65,
        wPrev: 66,
        circumference: {'Waist': 89, 'Hip': null},
        rule: '4',
        suggestion: 'No change (on track)',
        decision: 'skipped',
        photoLine: 'PHOTO_SUMMARY | 1 | 2 | a | b | c',
      ),
    );
    final lines = text.split('\n');
    expect(lines.first, 'CHECK-IN — Week 2, Phase 0 (2026-12-20)');
    expect(lines[1], 'Weight: 14-day avg 65.00 kg (prev 66.00, change -1.00)');
    expect(lines[2], 'Waist 89.0 | Hip — cm | Scale BF —%');
    expect(
      lines.where(
        (l) => l.startsWith('Rule fired: 4 → No change (on track) (skipped)'),
      ),
      hasLength(1),
    );
    expect(lines.last, startsWith('PHOTO_SUMMARY'));
  });
}
