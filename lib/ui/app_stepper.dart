import 'dart:async';

import 'package:flutter/material.dart';

import 'haptics.dart';
import 'theme/app_colors.dart';
import 'theme/app_text.dart';
import 'theme/app_theme.dart';

/// 01 §Stepper: − value + on a bg inset, 56 dp buttons. Values are doubles; the
/// parent owns the state. With [steps] (dumbbell sizes) it jumps to the
/// previous/next size, otherwise it moves by [step]. Clamps at both ends.
class AppStepper extends StatefulWidget {
  const AppStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.name,
    required this.unit,
    this.step = 2.5,
    this.steps,
    this.min = 0,
    this.max = 300,
    this.onValueTap,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final String name; // "weight" / "reps": semantics "Decrease weight"
  final String unit; // "kg", "reps", "reps each side"
  final double step;
  final List<double>? steps; // ascending dumbbell sizes
  final double min, max;
  final VoidCallback? onValueTap; // plate calculator on barbell weights

  static const buttonSize = 56.0;

  /// The value one step [dir] (+1/-1) away, clamped; pure so it is testable.
  static double stepped(
    double v,
    int dir, {
    double step = 2.5,
    List<double>? steps,
    double min = 0,
    double max = 300,
  }) {
    double r;
    if (steps != null && steps.isNotEmpty) {
      r = dir > 0
          ? steps.firstWhere((s) => s > v, orElse: () => steps.last)
          : steps.lastWhere((s) => s < v, orElse: () => steps.first);
      // Off-list value stepping the wrong way must not jump past itself.
      if (dir > 0 && r < v) r = v;
      if (dir < 0 && r > v) r = v;
    } else {
      r = v + dir * step;
    }
    return r.clamp(min, max).toDouble();
  }

  @override
  State<AppStepper> createState() => _AppStepperState();
}

class _AppStepperState extends State<AppStepper> {
  Timer? _delay, _repeat;

  void _step(int dir) {
    final w = widget;
    final n = AppStepper.stepped(
      w.value,
      dir,
      step: w.step,
      steps: w.steps,
      min: w.min,
      max: w.max,
    );
    if (n == w.value) return;
    w.onChanged(n);
    AppHaptics.stepperChange();
  }

  void _down(int dir) {
    _stop();
    _step(dir);
    _delay = Timer(const Duration(milliseconds: 400), () {
      _repeat = Timer.periodic(
        const Duration(milliseconds: 150),
        (_) => _step(dir),
      );
    });
  }

  void _stop() {
    _delay?.cancel();
    _repeat?.cancel();
    _delay = _repeat = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  String get _text {
    final v = widget.value;
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
  }

  Widget _button(IconData icon, String verb, int dir) {
    final c = AppColors.of(context);
    return Semantics(
      label: '$verb ${widget.name}',
      button: true,
      excludeSemantics: true,
      onTap: () => _step(dir),
      // Listener, not a tap recogniser: press must step at once and keep repeating.
      child: Listener(
        onPointerDown: (_) => _down(dir),
        onPointerUp: (_) => _stop(),
        onPointerCancel: (_) => _stop(),
        child: Container(
          width: AppStepper.buttonSize,
          height: AppStepper.buttonSize,
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          child: Icon(icon, size: 24, color: c.brand),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _button(Icons.remove_rounded, 'Decrease', -1),
          Expanded(
            child: InkWell(
              onTap: widget.onValueTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 110),
                child: Semantics(
                  liveRegion: true,
                  label: '${widget.name} $_text ${widget.unit}',
                  excludeSemantics: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _text,
                        style: tabular(AppText.stepperValue(context)),
                      ),
                      Text(
                        widget.unit,
                        style: t.labelSmall?.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _button(Icons.add_rounded, 'Increase', 1),
        ],
      ),
    );
  }
}
