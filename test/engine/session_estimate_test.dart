import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/session_estimate.dart';

void main() {
  test('sets × (45 s + rest) + 10 min warm-up + 6 min cool-down', () {
    expect(estimateSessionMinutes(const []), 16);
    // 3 sets × (45 + 90) s = 6.75 min → 22.75 → 23
    expect(estimateSessionMinutes(const [90, 90, 90]), 23);
    // 6 × (45 + 60) s = 10.5 min → 26.5 → 27
    expect(estimateSessionMinutes(List.filled(6, 60)), 27);
  });

  test('circuit: rest only after the last exercise of each round', () {
    // 3 rounds × (2 exercises: 45 s, then 45 s + 60 s rest) = 3 × 150 s = 7.5 min
    expect(estimateSessionMinutes(const [0, 60, 0, 60, 0, 60]), 24);
  });
}
