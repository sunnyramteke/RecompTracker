import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/exercise_guide.dart';
import 'package:recomp_tracker/engine/progression.dart';

LibraryItem item(
  String id,
  String name, {
  bool today = false,
  bool inPhase = false,
  String muscle = 'back',
  String equipment = 'Cable',
}) => LibraryItem(
  id: id,
  name: name,
  muscle: muscle,
  equipment: equipment,
  today: today,
  inPhase: inPhase,
);

void main() {
  final items = [
    item('pullup', 'Pull-up (assisted if <3)'),
    item('goblet_squat', 'Goblet squat', muscle: 'quadriceps'),
    item('lat_pulldown', 'Lat pulldown'),
    item('pullup_negative', 'Pull-up negative (5 s lower)'),
    item('face_pull', 'Cable face pull'),
    item('pull_through', 'Cable pull-through'),
    item('pushup', 'Push-up'),
  ];

  test('search "pull" finds the five pull exercises', () {
    expect(searchLibrary(items, query: 'pull').map((i) => i.id), [
      'face_pull',
      'pull_through',
      'lat_pulldown',
      'pullup',
      'pullup_negative',
    ]);
  });

  test('sort: today, then this phase, then A–Z', () {
    final r = searchLibrary([
      item('a', 'Alpha'),
      item('b', 'Bravo', inPhase: true),
      item('c', 'Charlie', today: true, inPhase: true),
      item('d', 'Delta', inPhase: true),
    ]);
    expect(r.map((i) => i.id), ['c', 'b', 'd', 'a']);
  });

  test('filters narrow by muscle, equipment and phase', () {
    expect(searchLibrary(items, muscle: 'quadriceps').map((i) => i.id), [
      'goblet_squat',
    ]);
    expect(searchLibrary(items, equipment: 'Barbell'), isEmpty);
    expect(searchLibrary(items, onlyPhase: true), isEmpty);
  });

  test('labels', () {
    expect(muscleLabel('middle back'), 'Mid back');
    expect(muscleLabel('lats'), 'Lats');
    expect(exerciseDisplayName({}, 'box_jump'), 'Box jump');
    expect(exerciseDisplayName({'plank': 'RKC plank'}, 'plank'), 'RKC plank');
  });

  test('top set and best e1RM', () {
    const a = [LoggedSet(40, 10), LoggedSet(50, 5), LoggedSet(50, 6)];
    const b = [LoggedSet(60, 12)]; // > 10 reps: no e1RM
    final t = topSet(a);
    expect((t.weightKg, t.amount), (50, 6));
    expect(bestE1rm([a, b]), closeTo(50 * (1 + 6 / 30), 1e-9));
    expect(bestE1rm([b]), isNull);
  });
}
