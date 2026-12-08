import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/personal_best.dart';
import 'package:recomp_tracker/engine/progression.dart';

void main() {
  // Fixture history: bench 60 × 8, 8, 6 (best e1RM 60 × 1.2667 = 76).
  const history = [LoggedSet(60, 8), LoggedSet(60, 8), LoggedSet(60, 6)];

  test('heavier weight at same reps is an e1RM PB only', () {
    final pbs = personalBests(const LoggedSet(62.5, 8), history);
    expect(pbs.map((p) => p.kind), [PbKind.e1rm]);
    expect(pbs.single.value, closeTo(62.5 * (1 + 8 / 30), 1e-9));
  });

  test('more reps at the same weight is both e1RM and reps-at-weight', () {
    final pbs = personalBests(const LoggedSet(60, 9), history);
    expect(pbs.map((p) => p.kind), [PbKind.e1rm, PbKind.repsAtWeight]);
    expect(pbs.last.value, 9);
  });

  test('matching or lower is no PB', () {
    expect(personalBests(const LoggedSet(60, 8), history), isEmpty);
    expect(personalBests(const LoggedSet(50, 10), history), isEmpty);
  });

  test('over 10 reps never counts for e1RM, but can for reps at weight', () {
    final pbs = personalBests(const LoggedSet(60, 12), history);
    expect(pbs, [const Pb(PbKind.repsAtWeight, 12)]);
  });

  test('a first-ever set is not a PB', () {
    expect(personalBests(const LoggedSet(60, 8), const []), isEmpty);
  });

  test('new weight with no earlier sets there: e1RM only', () {
    final pbs = personalBests(const LoggedSet(70, 5), history);
    expect(pbs.map((p) => p.kind), [PbKind.e1rm]);
  });

  test('bodyweight: reps at weight 0, no e1RM', () {
    final pbs = personalBests(const LoggedSet(0, 13), const [
      LoggedSet(0, 12),
      LoggedSet(0, 10),
    ]);
    expect(pbs, [const Pb(PbKind.repsAtWeight, 13)]);
  });
}
