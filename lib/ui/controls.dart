import 'dart:async';

import 'package:flutter/material.dart' hide Stepper;

import 'haptics.dart';
import 'theme/app_theme.dart';

/// − value + control. Long-press repeats; every change fires a selection click.
class Stepper extends StatefulWidget {
  const Stepper({
    super.key,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.label,
    this.size = 48,
    this.onValueTap,
  });
  final String value;
  final VoidCallback onMinus, onPlus;
  final VoidCallback? onValueTap; // e.g. the plate calculator on a weight
  final String? label;
  final double size; // 56 for workout set controls

  @override
  State<Stepper> createState() => _StepperState();
}

class _StepperState extends State<Stepper> {
  Timer? _repeat;

  void _press(VoidCallback f) {
    f();
    AppHaptics.stepperChange();
  }

  void _hold(VoidCallback Function() f) {
    _repeat?.cancel();
    _repeat = Timer.periodic(
      const Duration(milliseconds: 120),
      (_) => _press(f()),
    );
  }

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  Widget _button(IconData icon, String tip, VoidCallback Function() cb) =>
      GestureDetector(
        onLongPressStart: (_) => _hold(cb),
        onLongPressEnd: (_) => _stop(),
        onLongPressCancel: _stop,
        // Semantics, not a tooltip: a tooltip's own long-press would swallow the repeat gesture.
        child: Semantics(
          label: tip,
          button: true,
          excludeSemantics: true,
          child: IconButton.filledTonal(
            iconSize: 24,
            constraints: BoxConstraints.tightFor(
              width: widget.size,
              height: widget.size,
            ),
            // Read the widget's callback at fire time so a repeat sees the latest state.
            onPressed: () => _press(cb()),
            icon: Icon(icon),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _button(
        Icons.remove,
        'Decrease${widget.label == null ? '' : ' ${widget.label}'}',
        () => widget.onMinus,
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 64),
        child: InkWell(
          onTap: widget.onValueTap,
          child: Text(
            widget.value,
            textAlign: TextAlign.center,
            style: tabular(Theme.of(context).textTheme.titleLarge),
          ),
        ),
      ),
      _button(
        Icons.add,
        'Increase${widget.label == null ? '' : ' ${widget.label}'}',
        () => widget.onPlus,
      ),
    ],
  );
}

/// Sticky countdown on a wall-clock end time, so it stays right after the app was in the background.
class RestTimerBar extends StatefulWidget {
  const RestTimerBar({
    super.key,
    required this.end,
    required this.now,
    this.next,
    required this.onAdjust,
    required this.onSkip,
  });
  final DateTime end;
  final DateTime Function() now; // injected clock
  final String? next;
  final ValueChanged<int> onAdjust; // seconds, ±15
  final VoidCallback onSkip;

  @override
  State<RestTimerBar> createState() => _RestTimerBarState();
}

class _RestTimerBarState extends State<RestTimerBar> {
  Timer? _tick;
  int? _shown;

  int get _left =>
      widget.end.difference(widget.now()).inSeconds.clamp(0, 86400);

  @override
  void initState() {
    super.initState();
    // Polls at 250 ms for a prompt second change but rebuilds only when it changes.
    _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (_left != _shown) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = _shown = _left;
    final t = Theme.of(context).textTheme;
    return Material(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.l,
          vertical: AppSpace.s,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize:
                    MainAxisSize.min, // a bottom bar must not fill the screen
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rest ${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}',
                    style: tabular(t.headlineSmall),
                  ),
                  if (widget.next != null)
                    Text('Next: ${widget.next}', style: t.labelLarge),
                ],
              ),
            ),
            TextButton(
              onPressed: () => widget.onAdjust(-15),
              child: const Text('−15'),
            ),
            TextButton(
              onPressed: () => widget.onAdjust(15),
              child: const Text('+15'),
            ),
            TextButton(onPressed: widget.onSkip, child: const Text('Skip')),
          ],
        ),
      ),
    );
  }
}

/// Numbered steps with tick-off. Ticks live in memory only (they reset when the screen closes).
class StepList extends StatefulWidget {
  const StepList({super.key, required this.steps});
  final List<String> steps;

  @override
  State<StepList> createState() => _StepListState();
}

class _StepListState extends State<StepList> {
  final _done = <int>{};

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final (i, s) in widget.steps.indexed)
          CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            value: _done.contains(i),
            onChanged: (on) =>
                setState(() => on! ? _done.add(i) : _done.remove(i)),
            title: Text(
              '${i + 1}. $s',
              style: t.bodyLarge?.copyWith(
                decoration: _done.contains(i)
                    ? TextDecoration.lineThrough
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}
