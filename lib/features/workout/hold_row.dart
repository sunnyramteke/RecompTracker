import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../engine/set_timer.dart';
import '../../ui/ui.dart';

/// The active row of a time-based set: Start, 3-2-1, hold, auto-stop; per-side
/// sets run twice. Calls [onDone] with the seconds held (the longer side).
class HoldRow extends StatefulWidget {
  const HoldRow({
    super.key,
    required this.setNo,
    required this.targetSec,
    required this.perSide,
    required this.onDone,
  });
  final int setNo, targetSec;
  final bool perSide;
  final ValueChanged<int> onDone;

  @override
  State<HoldRow> createState() => _HoldRowState();
}

class _HoldRowState extends State<HoldRow> {
  late var _t = SetTimer(widget.targetSec, perSide: widget.perSide);
  Timer? _tick;

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _apply(SetTimer n) {
    final was = _t.phase;
    setState(() => _t = n);
    if (n.phase == was) {
      if (n.phase == TimerPhase.countdown) HapticFeedback.selectionClick();
      return;
    }
    switch (n.phase) {
      case TimerPhase.hold:
        AppHaptics.setDone();
      case TimerPhase.switchSides:
        _tick?.cancel();
        HapticFeedback.heavyImpact(); // "Switch sides"
      case TimerPhase.done:
        _tick?.cancel();
        AppHaptics.setDone();
        widget.onDone(n.best);
      case TimerPhase.idle || TimerPhase.countdown:
        break;
    }
  }

  void _start() {
    _apply(_t.start());
    _tick?.cancel();
    _tick = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _apply(_t.tick()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final side = widget.perSide ? ' · side ${_t.side} of 2' : '';
    final (big, label, action) = switch (_t.phase) {
      TimerPhase.idle => (
        '${widget.targetSec} s',
        'Set ${widget.setNo}$side',
        FilledButton(onPressed: _start, child: const Text('Start')),
      ),
      TimerPhase.countdown => (
        '${_t.left}',
        'Get ready$side',
        const SizedBox.shrink(),
      ),
      TimerPhase.hold => (
        '${_t.left} s',
        'Hold$side',
        FilledButton.tonal(
          onPressed: () => _apply(_t.stop()),
          child: const Text('Stop'),
        ),
      ),
      TimerPhase.switchSides => (
        'Switch sides',
        'Side ${_t.side} of 2',
        FilledButton(onPressed: _start, child: const Text('Start')),
      ),
      TimerPhase.done => (
        'Done',
        'Set ${widget.setNo}',
        const SizedBox.shrink(),
      ),
    };
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: text.labelLarge),
              Text(big, style: tabular(text.headlineMedium)),
            ],
          ),
        ),
        action,
      ],
    );
  }
}
