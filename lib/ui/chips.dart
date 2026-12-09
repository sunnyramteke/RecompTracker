import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

/// 01 Chips: single/multi-select chip. Selected = brand fill plus a tick (never colour alone).
/// Callers handle "tap again to clear" in [onTap].
class SelectChip extends StatelessWidget {
  const SelectChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final fg = selected ? c.onBrand : c.ink;
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: label,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(
            child: Container(
              height: 40,
              constraints: const BoxConstraints(minWidth: 40),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.m),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? c.brand : c.surface,
                borderRadius: BorderRadius.circular(AppRadius.chip),
                border: Border.all(color: selected ? c.brand : c.hairline),
              ),
              child: Text(
                selected ? '✓ $label' : label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: fg),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 01 Chips: small label inside a row. Not tappable unless [onTap] is given
/// (supplement chip: [done] fills `success` and prefixes a tick).
class InfoChip extends StatelessWidget {
  const InfoChip(
    this.label, {
    super.key,
    this.onSurface2 = false,
    this.done = false,
    this.onTap,
  });
  final String label;
  final bool onSurface2, done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final chip = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s,
        vertical: AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: done ? c.success : (onSurface2 ? c.surface : c.surface2),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        done ? '✓ $label' : label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: done ? c.onSuccess : c.ink),
      ),
    );
    if (onTap == null) return chip;
    return Semantics(
      button: true,
      selected: done,
      excludeSemantics: true,
      label: label,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(child: chip),
        ),
      ),
    );
  }
}
