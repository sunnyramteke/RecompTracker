import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/plates.dart';

void main() {
  test('spec examples', () {
    expect(platesFor(60).perSide, [20]);
    expect(platesFor(62.5).perSide, [20, 1.25]);
  });

  test('every 2.5 kg from 20 to 150 loads exactly and sums back', () {
    for (var w = 20.0; w <= 150; w += 2.5) {
      final l = platesFor(w);
      expect(l.loadable, w, reason: '$w kg');
      expect(20 + 2 * l.perSide.fold<double>(0, (a, p) => a + p), w);
    }
  });

  test('impossible weight offers the nearest loadable one', () {
    expect(platesFor(61).loadable, 60); // 61 is nearer 60 than 62.5
    expect(platesFor(62).loadable, 62.5);
    expect(platesFor(62).perSide, [
      20,
      1.25,
    ]); // plates match the offered weight
    expect(platesFor(61.25).loadable, 60); // tie goes down
  });

  test('at or below the bar is the empty bar', () {
    expect(platesFor(15).perSide, isEmpty);
    expect(platesFor(15).loadable, 20);
  });

  test('custom bar and plates', () {
    final l = platesFor(35, bar: 15, plates: [10, 5]);
    expect(l.perSide, [10]);
    expect(l.loadable, 35);
  });
}
