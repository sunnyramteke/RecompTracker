enum TimerPhase { idle, countdown, hold, switchSides, done }

/// Hold timer for time-based sets (05 §3): 3-2-1 countdown, hold to the target,
/// auto-stop. A per-side set runs twice with a [TimerPhase.switchSides] pause in
/// between. Pure and immutable: the UI calls [tick] once per second and reads
/// the phase change to fire haptics; no clock is read here.
class SetTimer {
  const SetTimer._(
    this.targetSec,
    this.sides,
    this.phase,
    this.side,
    this.left,
    this.elapsed,
    this.best,
  );

  factory SetTimer(int targetSec, {bool perSide = false}) =>
      SetTimer._(targetSec, perSide ? 2 : 1, TimerPhase.idle, 1, 0, 0, 0);

  static const countdownSec = 3;

  final int targetSec, sides;
  final TimerPhase phase;
  final int side; // 1-based
  final int left; // countdown number, or seconds left in the hold
  final int elapsed; // held so far on this side
  final int best; // longest completed or current side: the amount to log

  bool get isDone => phase == TimerPhase.done;

  SetTimer _with(TimerPhase p, {int? side, int? left, int? elapsed}) {
    final e = elapsed ?? this.elapsed;
    return SetTimer._(
      targetSec,
      sides,
      p,
      side ?? this.side,
      left ?? this.left,
      e,
      e > best ? e : best,
    );
  }

  /// Begins the countdown (from idle, or for the second side).
  SetTimer start() =>
      phase == TimerPhase.idle || phase == TimerPhase.switchSides
      ? _with(TimerPhase.countdown, left: countdownSec, elapsed: 0)
      : this;

  /// Ends the current side early (keeps what was held).
  SetTimer stop() => phase == TimerPhase.hold ? _finishSide() : this;

  SetTimer _finishSide() => side < sides
      ? _with(TimerPhase.switchSides, side: side + 1)
      : _with(TimerPhase.done);

  /// One second passed.
  SetTimer tick() {
    switch (phase) {
      case TimerPhase.countdown:
        return left > 1
            ? _with(TimerPhase.countdown, left: left - 1)
            : _with(TimerPhase.hold, left: targetSec, elapsed: 0);
      case TimerPhase.hold:
        final n = _with(TimerPhase.hold, left: left - 1, elapsed: elapsed + 1);
        return n.left <= 0 ? n._finishSide() : n;
      case TimerPhase.idle || TimerPhase.switchSides || TimerPhase.done:
        return this;
    }
  }
}
