import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../engine/progress_tiles.dart';
import '../../ui/ui.dart';

/// 2-column grid of [MetricTile]s (06 Metric tiles); a tile opens its chart.
class MetricGrid extends StatelessWidget {
  const MetricGrid(this.tiles, {super.key});
  final List<MetricTileModel> tiles;

  static String _value(MetricTileModel m) {
    final v = m.value;
    if (v == null) return '—';
    final dp = m.id == 'steps' ? 0 : (v == v.roundToDouble() ? 0 : 1);
    return v.toStringAsFixed(dp);
  }

  @override
  Widget build(BuildContext context) {
    Widget tile(MetricTileModel m) {
      // Change text already carries its ▲/▼ glyph; the tile adds none.
      return MetricTile(
        label: m.label,
        value: _value(m),
        unit: m.unit.isEmpty ? null : m.unit,
        change: m.change.text,
        tone: m.change.tone == Tone.good ? MetricTone.good : MetricTone.neutral,
        points: m.spark,
        onTap: () => context.push(
          m.id == 'cigarettes' ? AppRoutes.history : AppRoutes.chart(m.chart),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) const SizedBox(height: AppSpace.s),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile(tiles[i])),
                const SizedBox(width: AppSpace.s),
                Expanded(
                  child: i + 1 < tiles.length
                      ? tile(tiles[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
