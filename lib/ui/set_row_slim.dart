import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

enum SetRowState { done, pending, personalBest }

/// 01 §SetRowSlim: "Set N" · value · tick (or Personal best badge).
class SetRowSlim extends StatelessWidget {
  const SetRowSlim({
    super.key,
    required this.setNo,
    required this.value,
    required this.state,
  });

  final int setNo;
  final String value; // "16 kg × 10 · RPE 7"; pending: "16 kg × —"
  final SetRowState state;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final pending = state == SetRowState.pending;
    final pb = state == SetRowState.personalBest;
    final ink = pending ? c.muted : c.ink;
    // Opacity on the children (not the row) so a swipe background never shows through.
    final body = Opacity(
      opacity: state == SetRowState.done ? 0.62 : 1,
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              'Set $setNo',
              style: t.labelLarge?.copyWith(color: ink),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: t.bodyMedium?.copyWith(
                color: ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (pb)
            // Stand-in until StatusBadge (US-52) is wired in US-58.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: c.badgeBest,
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
              child: Text(
                'Personal best',
                style: t.labelSmall?.copyWith(color: c.onBadgeBest),
              ),
            )
          else if (state == SetRowState.done)
            Icon(Icons.check_circle_rounded, size: 20, color: c.success),
        ],
      ),
    );
    return Semantics(
      container: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        alignment: Alignment.centerLeft,
        child: body,
      ),
    );
  }
}
