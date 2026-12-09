import 'package:flutter/material.dart';

import 'chips.dart';
import 'theme/app_theme.dart';

/// Horizontal-scroll single-select row of [SelectChip]. Tapping the selected chip again
/// reports `null` (clear). [sheetChips] are trailing "▾" chips that open a sheet via their own callback.
class ChipRow extends StatelessWidget {
  const ChipRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.sheetChips = const [],
  });
  final List<String> options;
  final String? selected;
  final ValueChanged<String?> onSelected;
  final List<({String label, bool active, VoidCallback onTap})> sheetChips;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final o in options) ...[
          SelectChip(
            label: o,
            selected: o == selected,
            onTap: () => onSelected(o == selected ? null : o),
          ),
          const SizedBox(width: AppSpace.s),
        ],
        for (final s in sheetChips) ...[
          SelectChip(label: '${s.label} ▾', selected: s.active, onTap: s.onTap),
          const SizedBox(width: AppSpace.s),
        ],
      ],
    ),
  );
}
