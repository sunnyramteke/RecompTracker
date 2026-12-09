import 'dart:async';

import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/app_text.dart';

/// 01 §Rest timer bar. Named `PlayerRestTimerBar` because Phase 2's
/// `RestTimerBar` (controls.dart) is exported by the same barrel until US-62.
/// Wall-clock [end] + injected [now] so it stays right after backgrounding.
class PlayerRestTimerBar extends StatefulWidget {
  const PlayerRestTimerBar({
    super.key,
    required this.end,
    required this.now,
    required this.totalSec,
    required this.onAdjust,
    required this.onSkip,
    this.next, // "Rest · next Set 3" or "Next: Row"
  });

  final DateTime end;
  final DateTime Function() now;
  final int totalSec;
  final String? next;
  final ValueChanged<int> onAdjust; // -15 / +15
  final VoidCallback onSkip;

  /// 3 dp line + 8 + 48 touch + 8 padding. Add to list padding (plus the system inset).
  static const height = 3.0 + 8 + 48 + 8;

  /// Bottom padding a scrolling set list needs so the active card clears the bar.
  static double listPadding(BuildContext context, {required bool visible}) =>
      visible ? height + MediaQuery.paddingOf(context).bottom : 0;

  @override
  State<PlayerRestTimerBar> createState() => _PlayerRestTimerBarState();
}

class _PlayerRestTimerBarState extends State<PlayerRestTimerBar> {
  Timer? _tick;
  int? _shown;

  int get _left =>
      widget.end.difference(widget.now()).inSeconds.clamp(0, 86400);

  @override
  void initState() {
    super.initState();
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
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final frac = widget.totalSec <= 0
        ? 0.0
        : (left / widget.totalSec).clamp(0.0, 1.0);
    final time = '${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}';
    return _BarSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Container(height: 3, color: c.surface2),
              FractionallySizedBox(
                widthFactor: frac,
                child: Container(height: 3, color: c.training),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            child: Row(
              children: [
                Icon(Icons.timer_outlined, size: 20, color: c.training),
                const SizedBox(width: 8),
                Flexible(
                  child: Semantics(
                    label: 'Rest, $time left',
                    excludeSemantics: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(time, style: AppText.restTime),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.next ?? 'Rest',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.labelSmall?.copyWith(fontSize: 12, color: c.muted),
                  ),
                ),
                _Adjust('−15', () => widget.onAdjust(-15)),
                _Adjust('+15', () => widget.onAdjust(15)),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  onPressed: widget.onSkip,
                  child: const Text('Skip'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Adjust extends StatelessWidget {
  const _Adjust(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 48,
    height: 48,
    child: Center(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(36, 32),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        onPressed: onTap,
        child: Text(label),
      ),
    ),
  );
}

// TODO(US-58): swap for GlassLayer (US-51, lib/ui/glass_layer.dart) once merged.
class _BarSurface extends StatelessWidget {
  const _BarSurface({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Material(color: AppColors.of(context).surface, child: child);
}
