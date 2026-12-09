import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/app_text.dart';

/// "N of M done" under the Next Up card; skipped items count as not done.
class DayProgressBar extends StatelessWidget {
  const DayProgressBar({super.key, required this.done, required this.total});
  final int done, total;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final frac = total <= 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Container(
              height: 6,
              color: c.surface2,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: frac,
                child: ColoredBox(
                  color: c.brand,
                  child: const SizedBox(height: 6),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$done of $total done',
          style: tabular(
            Theme.of(context).textTheme.labelSmall?.copyWith(color: c.muted),
          ),
        ),
      ],
    );
  }
}
