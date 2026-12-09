import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

/// Caps `labelSmall` heading in `muted`, with an optional trailing hint / count.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.label, {super.key, this.trailing});
  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final s = Theme.of(context).textTheme.labelSmall?.copyWith(color: c.muted);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(label.toUpperCase(), style: s),
            ),
          ),
          if (trailing != null) Text(trailing!, style: tabular(s)),
        ],
      ),
    );
  }
}
