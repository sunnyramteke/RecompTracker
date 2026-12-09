import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/progress_tiles.dart';

final start = DateTime.utc(2026, 12, 7);
final milestones = [
  for (final m
      in (jsonDecode(File('assets/plan/plan.json').readAsStringSync())
              as Map)['milestones']
          as List)
    (m as Map).cast<String, dynamic>(),
];
const names = {'goblet_squat': 'Goblet squat', 'bench_press': 'Bench press'};

List<MetricTileModel> tiles(
  DateTime today,
  int week, {
  Map<String, double> weights = const {},
  Map<String, int> cigs = const {},
  List<LiftSet> sets = const [],
}) => buildTiles(
  today: today,
  planStart: start,
  week: week,
  milestones: milestones,
  startWeightKg: 66,
  startWaistCm: 90,
  weights: weights,
  waists: const {},
  nextCheckIn: DateTime.utc(2026, 12, 20),
  liftSets: sets,
  liftNames: names,
  cigarettes: cigs,
  baselineCigarettes: 10,
  steps: const {'2026-12-08': 6000, '2026-12-09': 8000},
  stepsTarget: 7000,
  sleep: const {'2026-12-08': 6.0, '2026-12-09': 6.5},
);

MetricTileModel byId(List<MetricTileModel> t, String id) =>
    t.firstWhere((x) => x.id == id);

void main() {
  final wed = DateTime.utc(2026, 12, 9);

  test('fixture tiles, week 1', () {
    final t = tiles(
      wed,
      1,
      weights: {'2026-12-07': 66.4, '2026-12-08': 66.3, '2026-12-09': 66.2},
      cigs: {'2026-12-07': 9, '2026-12-08': 8},
      sets: [
        LiftSet('goblet_squat', DateTime.utc(2026, 12, 7), 10, 10),
        LiftSet('goblet_squat', wed, 12.5, 10),
        LiftSet('bench_press', DateTime.utc(2026, 12, 8), 20, 8),
      ],
    );
    expect(
      [for (final x in t) x.id],
      ['weight', 'waist', 'strength', 'cigarettes', 'steps', 'sleep'],
    );
    final w = byId(t, 'weight');
    expect(w.value, 66.2);
    expect(w.change.text, '+0.2 since start');
    expect(w.change.tone, Tone.neutral);
    expect(w.spark, [66.4, 66.3, 66.2]);
    final s = byId(t, 'strength');
    expect(s.label, 'Goblet squat e1RM');
    expect(s.value!.toStringAsFixed(1), '16.7');
    expect(s.change.text, '▲ 3.3 since Mon');
    expect(s.change.tone, Tone.good);
    final c = byId(t, 'cigarettes');
    expect(c.value, 8.5);
    expect(c.change.text, '▼ 1.5 vs baseline 10');
    expect(byId(t, 'waist').change.text, 'Baseline · next 20 Dec');
    expect(byId(t, 'steps').value, 7000);
    expect(byId(t, 'steps').change.text, 'Target 7k');
    expect(byId(t, 'steps').change.tone, Tone.good);
    expect(byId(t, 'sleep').change.tone, Tone.neutral);
  });

  test('week 10: smoke-free days', () {
    final tue = DateTime.utc(2027, 2, 9); // week 10 started Mon 8 Feb
    final c = byId(tiles(tue, 10, cigs: {'2027-02-08': 0}), 'cigarettes');
    expect(c.label, 'Smoke-free days');
    expect(c.value, 1);
  });

  test('weight change uses 7-day avg from 14 weigh-ins', () {
    final today = DateTime.utc(2026, 12, 20);
    final w = {
      for (var i = 0; i < 14; i++)
        '2026-12-${(7 + i).toString().padLeft(2, '0')}': i < 7 ? 66.0 : 65.5,
    };
    final t = byId(tiles(today, 2, weights: w), 'weight');
    expect(t.change.text, '−0.5 vs last week (7-day avg)');
    expect(t.change.tone, Tone.good);
    final few = byId(tiles(today, 2, weights: {'2026-12-20': 65.9}), 'weight');
    expect(few.change.text, '−0.1 since start');
  });

  test('empty data does not throw and has no value', () {
    final t = tiles(DateTime.utc(2026, 12, 7), 1);
    expect(byId(t, 'weight').value, isNull);
    expect(byId(t, 'strength').value, isNull);
    expect(byId(t, 'cigarettes').value, isNull);
  });
}
