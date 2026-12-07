import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/core/range.dart';
import 'package:recomp_tracker/engine/target_band.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

void main() {
  final plan = parsePlan(File('assets/plan/plan.json').readAsStringSync());
  final start = plan.profile['weightKg'] as num;
  Range at(num week) => weightBand(plan.milestones, start, week);

  test('starts at the profile weight (66 kg) at week 0', () {
    expect(start, 66);
    expect(at(0), const Range.single(66));
    expect(at(-3), const Range.single(66));
  });

  test('hits the milestone ranges at weeks 12, 26 and 52', () {
    expect(at(12), const Range(62, 63));
    expect(at(26), const Range(60, 61));
    expect(at(52), const Range(60, 62));
    expect(at(60), const Range(60, 62));
  });

  test('linear in between', () {
    expect(at(6).min, closeTo(64, 1e-9));
    expect(at(6).max, closeTo(64.5, 1e-9));
    expect(at(19).min, closeTo(61, 1e-9));
    expect(at(39).max, closeTo(61.5, 1e-9));
    expect(weightBandWeeks(plan.milestones), [0, 12, 26, 52]);
  });
}
