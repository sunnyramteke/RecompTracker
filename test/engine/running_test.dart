import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/running.dart';

void main() {
  group('runSegments', () {
    test('run-walk alternates jog/walk per round', () {
      final s = runSegments('8x(1 min jog + 2 min walk)');
      expect(s.length, 16);
      expect(s.first, const RunSegment('Jog 1/8', 60));
      expect(s[1], const RunSegment('Walk 1/8', 120));
      expect(s.fold(0, (t, x) => t + x.seconds!), 24 * 60);
    });

    test('fractional minutes and deload suffix', () {
      final s = runSegments('6x(2 min jog + 1.5 min walk) (easy pace)');
      expect(s[1], const RunSegment('Walk 1/6', 90));
    });

    test('continuous jog is one timed segment', () {
      expect(runSegments('20 min continuous jog'), [
        const RunSegment('continuous jog', 1200),
      ]);
    });

    test(
      'distance reps are untimed, recoveries timed, no trailing recovery',
      () {
        final s = runSegments('6x400 m @ 5:45/km, 90 s walk');
        expect(s.length, 11);
        expect(s.first, const RunSegment('400 m @ 5:45/km (1/6)', null));
        expect(s[1], const RunSegment('Walk 1/5', 90));
        expect(s.last.seconds, isNull);
        expect(
          runSegments('5x1 km @ 5:40/km, 2 min jog')[1],
          const RunSegment('Jog 1/4', 120),
        );
      },
    );

    test('unknown text gives no segments (stopwatch)', () {
      expect(runSegments('Easy run 25 min'), isEmpty);
      expect(runSegments('40-50 min easy'), isEmpty);
    });
  });
}
