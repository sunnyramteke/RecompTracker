import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

enum BadgeKind { week, deload, light, maintenance, best }

/// 01 Badges: solid label, never tappable, text always present.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, {super.key, this.kind = BadgeKind.week});
  final String label;
  final BadgeKind kind;

  /// (fill, text) per kind; the contrast test checks every pair.
  static (Color, Color) pairOf(AppColors c, BadgeKind k) => switch (k) {
    BadgeKind.week => (c.badgeWeek, c.onBadgeWeek),
    BadgeKind.deload => (c.badgeDeload, c.onBadgeDeload),
    BadgeKind.light => (c.badgeLight, c.onBadgeLight),
    BadgeKind.maintenance => (c.badgeMaintenance, c.onBadgeMaintenance),
    BadgeKind.best => (c.badgeBest, c.onBadgeBest),
  };

  @override
  Widget build(BuildContext context) {
    final (fill, text) = pairOf(AppColors.of(context), kind);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: text),
        ),
      ),
    );
  }
}
