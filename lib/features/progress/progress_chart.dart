import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../ui/ui.dart';

/// One data series; x is days since plan start.
class ChartLine {
  const ChartLine(
    this.spots,
    this.color, {
    this.dots = false,
    this.filledX = const {},
    this.width = 2,
  });
  final List<FlSpot> spots; // oldest first
  final Color color;
  final bool dots;
  final Set<double> filledX; // x of filled dots (personal bests)
  final double width;
}

/// Breaks [spots] where consecutive points are more than [maxGap] days apart,
/// so the line shows the gap instead of interpolating across it (06 Gaps).
List<FlSpot> withGaps(List<FlSpot> spots, {double maxGap = 7}) => [
  for (final (i, s) in spots.indexed) ...[
    if (i > 0 && s.x - spots[i - 1].x > maxGap) FlSpot.nullSpot,
    s,
  ],
];

/// Line chart for the Progress tabs (06 Charts): optional shaded band, deload
/// week shading, dashed target lines and milestone markers. Tap shows the date
/// and value; long-press reports the day.
class ProgressChart extends StatelessWidget {
  const ProgressChart({
    super.key,
    required this.title,
    required this.lines,
    required this.start,
    this.minX,
    this.legend,
    this.band,
    this.deloadWeeks = const [],
    this.targets = const [],
    this.markers = const [],
    this.invert = false,
    this.onLongPress,
    this.headline,
    this.context,
    this.semantics,
  });

  final String title;
  final List<ChartLine> lines;
  final DateTime start; // plan start: x = 0
  final double? minX; // null: from the first point
  final List<String>? legend; // one label per line
  final (List<FlSpot>, List<FlSpot>)? band; // low, high
  final List<int> deloadWeeks;
  final List<double> targets; // dashed horizontal lines
  final List<double> markers; // vertical lines (x)
  final bool invert; // lower is better: draw upside down
  final ValueChanged<DateTime>? onLongPress;
  final String? headline, context, semantics; // chart screen header (06)

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final sign = invert ? -1.0 : 1.0;
    List<FlSpot> visible(List<FlSpot> s) => [
      for (final p in s)
        if (minX == null || p.x >= minX!) FlSpot(p.x, p.y * sign),
    ];
    final data = [for (final l in lines) (l, withGaps(visible(l.spots)))]
        .where((e) => e.$2.isNotEmpty)
        .toList();
    final xs = [for (final e in data) ...e.$2.where((s) => s.isNotNull())];

    Widget chart() {
      final lo = minX ?? xs.map((s) => s.x).reduce((a, b) => a < b ? a : b);
      final hi = xs.map((s) => s.x).reduce((a, b) => a > b ? a : b);
      final maxX = hi > lo ? hi : lo + 1;
      final bars = [
        for (final (l, spots) in data)
          LineChartBarData(
            spots: spots,
            color: l.color,
            barWidth: l.width,
            dotData: FlDotData(
              show: l.dots,
              checkToShowDot: (s, _) =>
                  spots.length < 60 || l.filledX.contains(s.x),
              getDotPainter: (s, _, _, _) {
                final filled = l.filledX.contains(s.x);
                final fill = filled ? l.color : c.surface;
                final r = filled ? 4.0 : 2.5;
                // Shape per series so lines differ without colour.
                return switch (lines.indexOf(l) % 3) {
                  1 => FlDotSquarePainter(
                    size: r * 2,
                    color: fill,
                    strokeColor: l.color,
                    strokeWidth: 1.5,
                  ),
                  2 => FlDotCrossPainter(size: r * 2, color: l.color),
                  _ => FlDotCirclePainter(
                    radius: r,
                    color: fill,
                    strokeColor: l.color,
                    strokeWidth: 1.5,
                  ),
                };
              },
            ),
          ),
        if (band != null)
          for (final b in [band!.$1, band!.$2])
            LineChartBarData(
              spots: [for (final p in b) FlSpot(p.x, p.y * sign)],
              color: c.brand.withValues(alpha: 0.3),
              barWidth: 1,
              dotData: const FlDotData(show: false),
            ),
      ];
      final bandFrom = data.length; // index of the band's low line
      String date(double x) =>
          DateFormat('d MMM').format(start.add(Duration(days: x.round())));
      String value(double y) => (y * sign).toStringAsFixed(1);
      return LineChart(
        LineChartData(
          minX: lo,
          maxX: maxX,
          clipData: const FlClipData.all(),
          lineBarsData: bars,
          betweenBarsData: [
            if (band != null)
              BetweenBarsData(
                fromIndex: bandFrom,
                toIndex: bandFrom + 1,
                color: c.brand.withValues(alpha: 0.12),
              ),
          ],
          rangeAnnotations: RangeAnnotations(
            verticalRangeAnnotations: [
              for (final w in deloadWeeks)
                if (w * 7 > lo && (w - 1) * 7 < maxX)
                  VerticalRangeAnnotation(
                    x1: ((w - 1) * 7.0).clamp(lo, maxX),
                    x2: (w * 7.0).clamp(lo, maxX),
                    color: c.track,
                  ),
            ],
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              for (final y in targets)
                HorizontalLine(
                  y: y * sign,
                  color: c.muted,
                  strokeWidth: 1,
                  dashArray: [6, 4],
                ),
            ],
            verticalLines: [
              for (final x in markers)
                if (x >= lo && x <= maxX)
                  VerticalLine(
                    x: x,
                    color: c.muted,
                    strokeWidth: 1,
                    dashArray: [2, 3],
                  ),
            ],
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              axisNameWidget: Text(
                'days since plan start',
                style: t.labelSmall,
              ),
              sideTitles: const SideTitles(showTitles: true, reservedSize: 22),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (y, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(
                    (y * sign).toStringAsFixed(y % 1 == 0 ? 0 : 1),
                    style: t.labelSmall,
                  ),
                ),
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => c.ink,
              getTooltipItems: (spots) => [
                for (final s in spots)
                  s.barIndex >= bandFrom
                      ? null
                      : LineTooltipItem(
                          '${date(s.x)}\n${value(s.y)}',
                          t.labelSmall!.copyWith(color: c.bg),
                        ),
              ],
            ),
            touchCallback: (event, response) {
              final s = response?.lineBarSpots?.firstOrNull;
              if (event is FlLongPressStart && s != null) {
                onLongPress?.call(start.add(Duration(days: s.x.round())));
              }
            },
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      label: semantics,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (headline != null)
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: AppSpace.s,
                children: [
                  Text(headline!, style: tabular(t.headlineMedium)),
                  if (this.context != null)
                    Text(
                      this.context!,
                      style: t.bodyMedium?.copyWith(color: c.muted),
                    ),
                ],
              )
            else
              Text(title, style: t.titleSmall),
            if (legend != null)
              Wrap(
                spacing: AppSpace.m,
                children: [
                  for (final (i, label) in legend!.indexed)
                    Text(
                      '${const ['●', '■', '✕'][i % 3]} $label',
                      style: t.labelSmall?.copyWith(color: lines[i].color),
                    ),
                ],
              ),
            const SizedBox(height: AppSpace.s),
            SizedBox(
              height: 180,
              child: xs.isEmpty
                  ? const Center(child: Text('No data yet'))
                  : chart(),
            ),
          ],
        ),
      ),
    );
  }
}
