import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../engine/week_summary.dart';
import '../../ui/ui.dart';

String dayLabel(DaySummary d) => DateFormat('EEE d MMM').format(d.date);

String statusLabel(DayStatus s) => switch (s) {
  DayStatus.done => 'done',
  DayStatus.partial => 'partly done',
  DayStatus.upcoming => 'upcoming',
  DayStatus.missed => 'missed',
  DayStatus.rest => 'rest day',
};

/// 04 Week strip: 7 day buttons, status dots, "N of M sessions".
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.week,
    required this.selected,
    required this.onSelect,
  });
  final TrainWeek week;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final planned = week.sessionsPlanned;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s10,
        vertical: AppSpace.s6,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _Day(week.days[i], i == selected, () => onSelect(i)),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.s),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: planned == 0 ? 0 : week.sessionsDone / planned,
                    minHeight: 6,
                    backgroundColor: c.surface2,
                    color: c.brand,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Text(
                '${week.sessionsDone} of $planned sessions',
                style: tabular(t.labelSmall?.copyWith(color: c.muted)),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day(this.d, this.selected, this.onTap);
  final DaySummary d;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final weight = d.isToday ? FontWeight.w500 : FontWeight.w400;
    final ink = d.isToday ? c.ink : c.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: '${dayLabel(d)}, ${d.title}, ${statusLabel(d.status)}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.button),
        child: AnimatedContainer(
          duration: AppMotion.fast,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(vertical: AppSpace.s),
          decoration: BoxDecoration(
            color: selected ? c.surface2 : null,
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          child: Column(
            children: [
              Text(
                d.weekday,
                style: t.labelSmall?.copyWith(color: ink, fontWeight: weight),
              ),
              const SizedBox(height: AppSpace.xs),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: d.isToday
                    ? BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: c.brand, width: 2),
                      )
                    : null,
                child: StatusDot(d.status),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                '${d.date.day}',
                style: tabular(
                  t.labelMedium?.copyWith(color: ink, fontWeight: weight),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 30 dp status dot; colour is backed by shape (tick, half fill, dash).
class StatusDot extends StatelessWidget {
  const StatusDot(this.status, {super.key, this.size = 30});
  final DayStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    if (status == DayStatus.rest) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Text('–', style: TextStyle(color: c.muted, fontSize: 18)),
        ),
      );
    }
    return CustomPaint(
      size: Size.square(size),
      painter: _DotPainter(status, c),
      child: status == DayStatus.done
          ? SizedBox.square(
              dimension: size,
              child: Icon(
                Icons.check_rounded,
                size: size * .6,
                color: c.onSuccess,
              ),
            )
          : null,
    );
  }
}

class _DotPainter extends CustomPainter {
  _DotPainter(this.status, this.c);
  final DayStatus status;
  final AppColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    final ring = Paint()..style = PaintingStyle.stroke;
    switch (status) {
      case DayStatus.done:
        canvas.drawCircle(center, r, Paint()..color = c.success);
      case DayStatus.partial:
        ring
          ..color = c.success
          ..strokeWidth = 2;
        final rect = Rect.fromCircle(center: center, radius: r - 1);
        canvas.drawArc(
          rect,
          math.pi / 2,
          math.pi,
          true,
          Paint()..color = c.success,
        );
        canvas.drawCircle(center, r - 1, ring);
      case DayStatus.upcoming:
        canvas.drawCircle(
          center,
          r - .75,
          ring
            ..color = c.muted
            ..strokeWidth = 1.5,
        );
      case DayStatus.missed:
        ring
          ..color = c.muted
          ..strokeWidth = 1.5;
        const n = 12;
        final rect = Rect.fromCircle(center: center, radius: r - .75);
        for (var i = 0; i < n; i++) {
          canvas.drawArc(rect, 2 * math.pi * i / n, math.pi / n, false, ring);
        }
      case DayStatus.rest:
        break;
    }
  }

  @override
  bool shouldRepaint(_DotPainter o) => o.status != status || o.c != c;
}
