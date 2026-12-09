import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/milestone_status.dart';

final start = DateTime.utc(2026, 12, 7);
final milestones = [
  for (final m
      in (jsonDecode(File('assets/plan/plan.json').readAsStringSync())
              as Map)['milestones']
          as List)
    (m as Map).cast<String, dynamic>(),
];

MilestoneCardModel? card(
  DateTime today,
  int week, {
  MilestoneCurrent current = const MilestoneCurrent(
    weightKg: 66.2,
    waistCm: 90,
    pullups: 0,
  ),
  bool beta = false,
}) => milestoneCard(
  milestones: milestones,
  planStart: start,
  today: today,
  week: week,
  current: current,
  baseline: const MilestoneCurrent(weightKg: 66, waistCm: 90, pullups: 0),
  betaBlocker: beta,
);

void main() {
  test('week 1: week 12, 28 Feb, 81 days, five rows, no chips', () {
    final c = card(DateTime.utc(2026, 12, 9), 1)!;
    expect(c.week, 12);
    expect(c.header, 'NEXT MILESTONE · WEEK 12');
    expect(c.dateText, '28 Feb · 81 days');
    expect(
      [for (final r in c.rows) r.field],
      ['weight', 'waist', 'pullups', 'pushups', 'run'],
    );
    expect(c.showStatus, isFalse);
    expect(c.rows[0].display, '66.2 → 62–63 kg');
    expect(c.rows[1].display, '90 → ≤ 85 cm');
    expect(c.rows[3].display, '— → 20');
    expect(c.rows[4].display, '— → Jog 20 min');
    expect(c.rows[3].progress, isNull);
    expect(c.rows[0].progress, closeTo(0, 1e-9)); // moved away: clamped
  });

  test('status rule', () {
    final c = card(
      DateTime.utc(2027, 1, 1),
      4,
      current: const MilestoneCurrent(
        weightKg: 66,
        waistCm: 84,
        pullups: 1,
        pushups: 19,
        jogMin: 5,
      ),
    )!;
    final s = {for (final r in c.rows) r.field: r.status};
    expect(s['weight'], MilestoneStatus.close); // 66 <= 63 * 1.1
    expect(s['waist'], MilestoneStatus.met);
    expect(s['pullups'], MilestoneStatus.behind); // 1 < 1.8
    expect(s['pushups'], MilestoneStatus.close); // 19 >= 18
    expect(s['run'], MilestoneStatus.behind);
    expect(c.rows[1].progress, 1);
  });

  test('beta blocker hides resting HR; week 26 includes it otherwise', () {
    final d = DateTime.utc(2027, 3, 10); // after week 12 + 7 days
    expect(card(d, 12)!.week, 26);
    expect(card(d, 12)!.rows.last.field, 'restingHr');
    expect(
      card(d, 12, beta: true)!.rows.any((r) => r.field == 'restingHr'),
      isFalse,
    );
  });

  test('result card for 7 days after the date, then next milestone', () {
    final r = card(DateTime.utc(2027, 3, 3), 13)!;
    expect(r.isResult, isTrue);
    expect(r.week, 12);
    expect(r.showStatus, isTrue);
    expect(card(DateTime.utc(2027, 3, 7), 13)!.isResult, isTrue);
    expect(card(DateTime.utc(2027, 3, 8), 13)!.week, 26);
  });

  test('first summary date helper', () {
    expect(firstSummaryDate(start), DateTime.utc(2026, 12, 14));
    expect(
      firstSummaryText(start),
      'Your first weekly summary arrives Mon 14 Dec.',
    );
  });
}
