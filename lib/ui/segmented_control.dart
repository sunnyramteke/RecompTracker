import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

/// 05 Food home: 2-4 option segmented control, 48 dp. Selected = brand fill, announced via Semantics.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  }) : assert(options.length >= 2 && options.length <= 4);
  final List<({T value, String label})> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme.labelLarge;
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.all(AppSpace.xs),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      child: Row(
        children: [
          for (final o in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: o.value == value,
                excludeSemantics: true,
                label: o.label,
                onTap: () => onChanged(o.value),
                child: InkWell(
                  onTap: () => onChanged(o.value),
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s),
                    decoration: BoxDecoration(
                      color: o.value == value ? c.brand : null,
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                    child: Text(
                      o.label,
                      textAlign: TextAlign.center,
                      style: text?.copyWith(
                        color: o.value == value ? c.onBrand : c.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
