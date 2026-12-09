import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

/// 05 Recipe, Shopping: tick row. Unticked = 1.5 dp `muted` outline; ticked = `success` + tick
/// and struck-through 62% text, so state is never colour alone.
class CheckRow extends StatelessWidget {
  const CheckRow({
    super.key,
    required this.label,
    required this.checked,
    required this.onChanged,
    this.quantity,
  });
  final String label;
  final bool checked;
  final String? quantity;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final fade = checked ? c.ink.withValues(alpha: 0.62) : c.ink;
    return Semantics(
      checked: checked,
      inMutuallyExclusiveGroup: false,
      excludeSemantics: true,
      label: quantity == null ? label : '$label, $quantity',
      onTap: () => onChanged(!checked),
      child: InkWell(
        onTap: () => onChanged(!checked),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: checked ? c.success : null,
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                  border: checked
                      ? null
                      : Border.all(color: c.muted, width: 1.5),
                ),
                child: checked
                    ? Icon(Icons.check_rounded, size: 18, color: c.onSuccess)
                    : null,
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Text(
                  label,
                  style: t.bodyLarge?.copyWith(
                    color: fade,
                    decoration: checked ? TextDecoration.lineThrough : null,
                    decorationColor: fade,
                  ),
                ),
              ),
              if (quantity != null) ...[
                const SizedBox(width: AppSpace.m),
                Text(
                  quantity!,
                  style: tabular(t.bodyMedium?.copyWith(color: c.muted)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
