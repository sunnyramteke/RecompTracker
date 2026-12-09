import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import 'haptics.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

enum TimelineRowState { upcoming, current, done, skipped, snoozed }

/// Fraction of the row width a drag must pass to trigger (01 §Timeline).
const kSwipeThreshold = 0.4;

/// "‹title› marked done" + Undo for 5 s. The caller owns the undo itself.
void showMarkedDoneSnackBar(
  BuildContext context,
  String title,
  VoidCallback onUndo,
) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text('$title marked done'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(label: 'Undo', onPressed: onUndo),
      ),
    );
}

/// One timeline row (01 §Timeline, 02 §Row states). Presentation + gesture only.
class TimelineRow extends StatefulWidget {
  const TimelineRow({
    super.key,
    required this.title,
    required this.state,
    required this.categoryColor,
    this.time,
    this.meta,
    this.chips = const [],
    this.onToggle,
    this.onDone,
    this.onMore,
    this.onTap,
  });

  final String title;
  final TimelineRowState state;

  /// 8 dp swatch colour; the caller passes a theme token.
  final Color categoryColor;
  final String? time;

  /// Right-hand meta ("now", "66.2 kg", "+30 min").
  final String? meta;
  final List<Widget> chips;

  /// State-button tap: toggles done <-> not done (also the TalkBack path).
  final VoidCallback? onToggle;

  /// Swipe right past 40%. The caller writes state and shows the snackbar.
  final VoidCallback? onDone;

  /// Swipe left past 40%: open the action sheet.
  final VoidCallback? onMore;
  final VoidCallback? onTap;

  @override
  State<TimelineRow> createState() => _TimelineRowState();
}

class _TimelineRowState extends State<TimelineRow>
    with SingleTickerProviderStateMixin {
  // value = horizontal offset in dp.
  late final AnimationController _dx = AnimationController.unbounded(
    vsync: this,
  );
  double _width = 0;
  bool _crossed = false;

  bool get _swipeable => widget.state != TimelineRowState.done;

  @override
  void dispose() {
    _dx.dispose();
    super.dispose();
  }

  void _update(DragUpdateDetails d) {
    final v = (_dx.value + d.delta.dx).clamp(-_width, _width);
    _dx.value = v;
    final now = v.abs() >= _width * kSwipeThreshold;
    if (now && !_crossed) HapticFeedback.selectionClick();
    _crossed = now;
  }

  Future<void> _end([DragEndDetails? _]) async {
    final v = _dx.value;
    final pass = v.abs() >= _width * kSwipeThreshold;
    _crossed = false;
    final snap = AppMotion.of(context, const Duration(milliseconds: 200));
    if (pass && v > 0) {
      AppHaptics.setDone();
      widget.onDone?.call();
    } else if (pass) {
      widget.onMore?.call();
    }
    // Right-swipe slides out only if the caller keeps the row; snap back is the safe default.
    if (snap == Duration.zero) {
      _dx.value = 0;
    } else {
      await _dx.animateTo(0, duration: snap, curve: AppMotion.curve);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final s = widget.state;
    final done = s == TimelineRowState.done;
    final current = s == TimelineRowState.current;
    final skipped = s == TimelineRowState.skipped;

    final content = Opacity(
      opacity: done ? 0.62 : 1,
      child: Row(
        children: [
          _StateButton(state: s, title: widget.title, onTap: widget.onToggle),
          SizedBox(
            width: 42,
            child: Text(
              widget.time ?? '',
              style: tabular(t.bodyMedium?.copyWith(color: c.muted)),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: widget.categoryColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.bodyMedium?.copyWith(
                color: skipped ? c.muted : c.ink,
                fontWeight: current ? FontWeight.w500 : null,
              ),
            ),
          ),
          for (final chip in widget.chips) ...[const SizedBox(width: 6), chip],
          if (skipped) ...[const SizedBox(width: 6), const _SkippedChip()],
          if (widget.meta != null) ...[
            const SizedBox(width: 8),
            Text(
              widget.meta!,
              style: tabular(
                t.labelSmall?.copyWith(
                  fontSize: 13,
                  color: current ? c.brand : c.muted,
                  fontWeight: current ? FontWeight.w500 : null,
                ),
              ),
            ),
          ],
          const SizedBox(width: 12),
        ],
      ),
    );

    final fg = Material(
      color: current ? c.surface2 : c.surface,
      child: InkWell(
        onTap: widget.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: content,
        ),
      ),
    );

    return Semantics(
      customSemanticsActions: {
        if (_swipeable && widget.onDone != null)
          const CustomSemanticsAction(label: 'Mark done'): widget.onDone!,
        if (_swipeable && widget.onMore != null)
          const CustomSemanticsAction(label: 'More actions'): widget.onMore!,
      },
      child: LayoutBuilder(
        builder: (context, box) {
          _width = box.maxWidth;
          if (!_swipeable) return fg;
          return GestureDetector(
            // down: the offset tracks the finger exactly, no slop lost.
            dragStartBehavior: DragStartBehavior.down,
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: _update,
            onHorizontalDragEnd: _end,
            onHorizontalDragCancel: _end,
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _dx,
                    builder: (_, _) => _SwipeBackground(dx: _dx.value),
                  ),
                ),
                AnimatedBuilder(
                  animation: _dx,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(_dx.value, 0),
                    child: child,
                  ),
                  child: fg,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.dx});
  final double dx;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    if (dx == 0) return const SizedBox.shrink();
    final right = dx > 0;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: right ? c.onSuccess : c.ink,
      fontWeight: FontWeight.w500,
    );
    return ColoredBox(
      color: right ? c.success : c.surface2,
      child: Align(
        alignment: right ? Alignment.centerLeft : Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(right ? '✓ Done' : '··· More', style: style),
        ),
      ),
    );
  }
}

class _SkippedChip extends StatelessWidget {
  const _SkippedChip();

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Skipped',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: c.muted),
      ),
    );
  }
}

class _StateButton extends StatelessWidget {
  const _StateButton({
    required this.state,
    required this.title,
    required this.onTap,
  });
  final TimelineRowState state;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final done = state == TimelineRowState.done;
    return Semantics(
      button: true,
      checked: done,
      label: done ? 'Mark $title not done' : 'Mark $title done',
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(child: _StateIcon(state)),
        ),
      ),
    );
  }
}

class _StateIcon extends StatelessWidget {
  const _StateIcon(this.state);
  final TimelineRowState state;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    switch (state) {
      case TimelineRowState.done:
        return Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(color: c.success, shape: BoxShape.circle),
          child: Icon(Icons.check_rounded, size: 16, color: c.surface),
        );
      case TimelineRowState.snoozed:
        return Icon(Icons.schedule_rounded, size: 22, color: c.muted);
      case TimelineRowState.current:
        return CustomPaint(
          size: const Size(22, 22),
          painter: _RingPainter(c.brand, 2, dot: true),
        );
      case TimelineRowState.skipped:
        return CustomPaint(
          size: const Size(22, 22),
          painter: _RingPainter(c.muted, 1.5, dashed: true),
        );
      case TimelineRowState.upcoming:
        return CustomPaint(
          size: const Size(22, 22),
          painter: _RingPainter(c.muted, 1.5),
        );
    }
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.color, this.width, {this.dot = false, this.dashed = false});
  final Color color;
  final double width;
  final bool dot, dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final r = (size.width - width) / 2;
    final centre = size.center(Offset.zero);
    if (dashed) {
      const n = 10;
      for (var i = 0; i < n; i++) {
        canvas.drawArc(
          Rect.fromCircle(center: centre, radius: r),
          i * 2 * math.pi / n,
          math.pi / n,
          false,
          p,
        );
      }
    } else {
      canvas.drawCircle(centre, r, p);
    }
    if (dot) canvas.drawCircle(centre, 2.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.color != color || o.dashed != dashed || o.dot != dot;
}
