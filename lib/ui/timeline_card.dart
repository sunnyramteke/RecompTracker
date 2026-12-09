import 'package:flutter/material.dart';

import 'theme/app_colors.dart';

/// Expanded content container: `surface`, radius 16, clipped, 1 dp hairlines between rows (01 §Timeline).
class TimelineCard extends StatelessWidget {
  const TimelineCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final c = AppColors.of(context);
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: c.hairline),
            children[i],
          ],
        ],
      ),
    );
  }
}
