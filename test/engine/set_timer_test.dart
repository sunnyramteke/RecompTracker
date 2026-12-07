import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/set_timer.dart';

SetTimer ticks(SetTimer t, int n) {
  for (var i = 0; i < n; i++) {
    t = t.tick();
  }
  return t;
}

void main() {
  test('idle ignores ticks until started', () {
    final t = SetTimer(30);
    expect(ticks(t, 5).phase, TimerPhase.idle);
  });

  test('3-2-1 countdown, then hold, then done at the target', () {
    var t = SetTimer(5).start();
    expect([t.phase, t.left], [TimerPhase.countdown, 3]);
    t = t.tick();
    expect(t.left, 2);
    t = t.tick();
    expect(t.left, 1);
    t = t.tick(); // countdown over
    expect([t.phase, t.left], [TimerPhase.hold, 5]);
    t = ticks(t, 4);
    expect([t.phase, t.left, t.elapsed], [TimerPhase.hold, 1, 4]);
    t = t.tick();
    expect(t.phase, TimerPhase.done);
    expect(t.best, 5);
    expect(ticks(t, 3).best, 5); // auto-stopped: more ticks change nothing
  });

  test('per side runs twice with a switch in between', () {
    var t = ticks(SetTimer(2, perSide: true).start(), 3);
    expect(t.side, 1);
    t = ticks(t, 2);
    expect([t.phase, t.side], [TimerPhase.switchSides, 2]);
    expect(ticks(t, 9).phase, TimerPhase.switchSides); // waits for the user
    t = ticks(t.start(), 3);
    expect([t.phase, t.side, t.left], [TimerPhase.hold, 2, 2]);
    t = ticks(t, 2);
    expect(t.phase, TimerPhase.done);
    expect(t.best, 2);
  });

  test('stop ends the side early and keeps the held seconds', () {
    var t = ticks(SetTimer(30).start(), 3 + 7).stop();
    expect(t.phase, TimerPhase.done);
    expect(t.best, 7);
  });

  test('stop on the first side of a per-side set moves to the switch', () {
    final t = ticks(SetTimer(30, perSide: true).start(), 3 + 4).stop();
    expect([t.phase, t.side, t.best], [TimerPhase.switchSides, 2, 4]);
  });

  test('stop during the countdown does nothing', () {
    final t = SetTimer(30).start().stop();
    expect(t.phase, TimerPhase.countdown);
  });
}
