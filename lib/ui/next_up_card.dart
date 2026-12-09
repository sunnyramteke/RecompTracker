import 'package:flutter/material.dart';

import 'theme/app_colors.dart';

/// "now" if started, "in N min" if within 90 min, else "next".
String nextUpWhen(DateTime start, DateTime now) {
  final m = start.difference(now).inMinutes;
  if (m <= 0) return 'now';
  return m <= 90 ? 'in $m min' : 'next';
}

/// Brand-filled card for the next timeline item (01 §Next Up, 02 §Next Up content).
/// Per-kind labels (Log/Skip, Start/Details...) are passed in by the caller.
class NextUpCard extends StatelessWidget {
  const NextUpCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.when,
    required this.categoryColor,
    required this.secondaryLabel,
    required this.primaryLabel,
    required this.onSecondary,
    required this.onPrimary,
  });

  /// Nothing left today: no buttons.
  const NextUpCard.allDone({super.key})
    : title = 'All done for today',
      subtitle = 'Wind down and sleep on time.',
      time = null,
      when = null,
      categoryColor = null,
      secondaryLabel = null,
      primaryLabel = null,
      onSecondary = null,
      onPrimary = null;

  final String title, subtitle;
  final String? time, when, secondaryLabel, primaryLabel;
  final Color? categoryColor;
  final VoidCallback? onSecondary, onPrimary;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final head = t.labelSmall?.copyWith(color: c.onBrand, letterSpacing: 1.2);
    final hasButtons = primaryLabel != null;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.brand,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (time != null)
              Row(
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: dark ? c.onBrand : categoryColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('NEXT UP', style: head),
                  Expanded(
                    child: Text(
                      '$time · $when'.toUpperCase(),
                      style: head,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            if (time != null) const SizedBox(height: 6),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: t.titleLarge?.copyWith(color: c.onBrand),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: t.bodyMedium?.copyWith(color: c.onBrand),
            ),
            if (hasButtons) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _Btn(
                      label: secondaryLabel!,
                      onTap: onSecondary,
                      fill: null,
                      fg: c.onBrand,
                      border: c.onBrand,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Btn(
                      label: primaryLabel!,
                      onTap: onPrimary,
                      fill: c.onBrand,
                      fg: c.brand,
                      icon: Icons.check_rounded,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({
    required this.label,
    required this.onTap,
    required this.fill,
    required this.fg,
    this.border,
    this.icon,
  });
  final String label;
  final VoidCallback? onTap;
  final Color? fill, border;
  final Color fg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Material(
    color: fill ?? const Color.fromARGB(0, 0, 0, 0), // transparent
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: border == null
          ? BorderSide.none
          : BorderSide(color: border!, width: 1.5),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: fg, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
