import 'package:flutter/material.dart';

import 'sparkline.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

/// Change tone. No red tone exists: movement the wrong way is [neutral].
enum MetricTone { good, neutral }

/// 06 Metric tiles: label, value + unit, change line (▲/▼ glyph + text), optional sparkline.
/// Pass [up] = null for no glyph. Whole tile is tappable.
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.change,
    this.up,
    this.tone = MetricTone.neutral,
    this.points,
    this.onTap,
  });
  final String label, value;
  final String? unit, change;
  final bool? up;
  final MetricTone tone;
  final List<double>? points;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final changeColor = tone == MetricTone.good ? c.success : c.muted;
    final glyph = up == null ? '' : (up! ? '▲ ' : '▼ ');
    return Semantics(
      button: onTap != null,
      excludeSemantics: true,
      label: [
        label,
        '$value${unit == null ? '' : ' $unit'}',
        ?change,
      ].join(', '),
      onTap: onTap,
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: t.labelSmall?.copyWith(color: c.muted)),
                const SizedBox(height: AppSpace.xs),
                Text.rich(
                  TextSpan(
                    text: value,
                    children: [
                      if (unit != null)
                        TextSpan(
                          text: ' $unit',
                          style: t.bodyMedium?.copyWith(color: c.muted),
                        ),
                    ],
                  ),
                  style: tabular(t.headlineSmall?.copyWith(color: c.ink)),
                ),
                if (change != null)
                  Text(
                    '$glyph$change',
                    style: tabular(t.labelMedium?.copyWith(color: changeColor)),
                  ),
                if (points != null) ...[
                  const SizedBox(height: AppSpace.s),
                  Sparkline(points!),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
