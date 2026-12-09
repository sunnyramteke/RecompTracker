import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/app_text.dart';

/// Protein integer g.
String formatGrams(double v) => v.round().toString();

/// Steps as `3.2k`; one decimal, ".0" dropped; below 1000 plain.
String formatSteps(double v) {
  if (v < 1000) return v.round().toString();
  return '${(v / 1000).toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '')}k';
}

/// Water up to 2 decimals, trailing zeros dropped.
String formatLitres(double v) => v
    .toStringAsFixed(2)
    .replaceFirst(RegExp(r'0+$'), '')
    .replaceFirst(RegExp(r'\.$'), '');

/// Day stat (protein, steps, water): value vs target, 01 §Stat tile.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.target,
    required this.unit,
    required this.unitWords,
    required this.color,
    required this.format,
    this.onTap,
  });

  final String label, unit, unitWords;
  final double value, target;

  /// Category colour for the bar (food, training or habits).
  final Color color;
  final String Function(double) format;
  final VoidCallback? onTap;

  bool get met => value >= target;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final tone = met ? c.success : null;
    final caption = met ? 'Target met' : '${format(target - value)} to go';
    final frac = target <= 0 ? 1.0 : (value / target).clamp(0.0, 1.0);
    final muted = t.labelSmall?.copyWith(color: tone ?? c.muted);
    return Semantics(
      container: true,
      button: onTap != null,
      excludeSemantics: true,
      onTap: onTap,
      label:
          '$label, ${format(value)} of ${format(target)} $unitWords, '
          '${met ? 'target met' : '${format(target - value)} to go'}.'
          '${onTap != null ? ' Double tap to add.' : ''}',
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(label, style: muted)),
                      if (met) Text('✓', style: muted),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      text: format(value),
                      style: AppText.statValue.copyWith(color: tone ?? c.ink),
                      children: [
                        TextSpan(
                          text: ' $unit',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: tone ?? c.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: Container(
                      height: 4,
                      color: c.track,
                      alignment: Alignment.centerLeft,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: frac),
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                        builder: (_, f, _) => FractionallySizedBox(
                          widthFactor: f,
                          child: ColoredBox(
                            color: tone ?? color,
                            child: const SizedBox(height: 4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(caption, style: muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
