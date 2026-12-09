import 'package:flutter/material.dart';

import 'theme/app_colors.dart';

/// 2 dp line, no axes. Renders nothing with fewer than 2 points.
class Sparkline extends StatelessWidget {
  const Sparkline(this.points, {super.key, this.height = 28});
  final List<double> points;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _Painter(points, AppColors.of(context).brand),
        ),
      ),
    );
  }
}

class _Painter extends CustomPainter {
  _Painter(this.p, this.color);
  final List<double> p;
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final lo = p.reduce((a, b) => a < b ? a : b);
    final hi = p.reduce((a, b) => a > b ? a : b);
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    final path = Path();
    for (var i = 0; i < p.length; i++) {
      final x = s.width * i / (p.length - 1);
      final y = hi == lo
          ? s.height / 2
          : s.height - (p[i] - lo) / span * s.height;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Painter o) => o.p != p || o.color != color;
}
