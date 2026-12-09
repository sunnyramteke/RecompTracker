import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../engine/set_timer.dart';
import '../../ui/ui.dart';

/// The active card of a time-based set (03 Hold timer): Start hold, 3-2-1,
/// hold, switch sides (per side runs twice), auto-log at 0. "Done" logs the
/// seconds actually held; "Stop" cancels without logging.
class HoldRow extends StatefulWidget {
  const HoldRow({
    super.key,
    required this.setNo,
    required this.setCount,
    required this.targetSec,
    required this.perSide,
    required this.onDone,
    this.onStart,
  });
  final int setNo, setCount, targetSec;
  final bool perSide;
  final ValueChanged<int> onDone;
  final VoidCallback? onStart; // the player cancels a running rest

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
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(const SnackBar(content: Text('Switch sides')));
        _apply(n.start()); // 3-2-1 again, no tap needed
      case TimerPhase.done:
        _tick?.cancel();
        AppHaptics.setDone();
        widget.onDone(n.best);
      case TimerPhase.idle || TimerPhase.countdown:
        break;
    }
  }

  void _start() {
    widget.onStart?.call();
    _apply(_t.start());
    _tick?.cancel();
    _tick = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _apply(_t.tick()),
    );
  }

  void _cancel() {
    _tick?.cancel();
    setState(() => _t = SetTimer(widget.targetSec, perSide: widget.perSide));
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final side = _t.side == 1 ? 'left' : 'right';
    final each = widget.perSide ? ' each side' : '';
    final (big, label) = switch (_t.phase) {
      TimerPhase.idle => (
        '${widget.targetSec} s',
        'Target ${widget.targetSec} s$each',
      ),
      TimerPhase.countdown => (
        '${_t.left}',
        'Get ready${widget.perSide ? ' · $side side' : ''}',
      ),
      TimerPhase.hold => (
        '${_t.left ~/ 60}:${(_t.left % 60).toString().padLeft(2, '0')}',
        'Hold${widget.perSide ? ' · $side side' : ''}',
      ),
      _ => ('', ''),
    };
    final idle = _t.phase == TimerPhase.idle;
    return Container(
      padding: const EdgeInsets.all(AppSpace.m),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.brand, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.hero),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Set ${widget.setNo} of ${widget.setCount}$each',
            style: text.labelLarge,
          ),
          const SizedBox(height: AppSpace.s),
          Text(
            label,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: c.muted),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              big,
              textAlign: TextAlign.center,
              style: tabular(text.displayMedium),
            ),
          ),
          const SizedBox(height: AppSpace.m),
          if (idle)
            AppButton(label: 'Start hold', large: true, onPressed: _start)
          else
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Stop',
                    large: true,
                    variant: AppButtonVariant.secondary,
                    onPressed: _cancel,
                  ),
                ),
                if (_t.phase == TimerPhase.hold) ...[
                  const SizedBox(width: AppSpace.m),
                  Expanded(
                    child: AppButton(
                      label: '✓ Done',
                      large: true,
                      onPressed: () {
                        _tick?.cancel();
                        AppHaptics.setDone();
                        widget.onDone(math.max(1, _t.elapsed));
                      },
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
