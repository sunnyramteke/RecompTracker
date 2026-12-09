import 'package:flutter/material.dart';

import '../../engine/smoking.dart';
import '../../ui/ui.dart';
import 'smoking_log.dart';

/// 07 Smoking card: today's count, taper dots (or smoke-free days) and the two actions.
class SmokingCard extends StatelessWidget {
  const SmokingCard({
    super.key,
    required this.model,
    required this.onLog,
    required this.onCraving,
    required this.onDetails,
  });
  final SmokingCardModel model;
  final VoidCallback onLog, onCraving, onDetails;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final m = model;
    final free = m.mode == SmokingMode.smokeFree;
    final slip = free && m.smokeFreeSince != null && m.today > 0;
    final muted = t.bodyMedium?.copyWith(color: c.muted);
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const CategorySwatch(SwatchCategory.habits),
                const SizedBox(width: AppSpace.s),
                Expanded(
                  child: Text(
                    free
                        ? 'SMOKE-FREE'
                        : 'SMOKING · WEEK ${m.week} LIMIT ${m.limit}',
                    style: t.labelSmall?.copyWith(color: c.muted),
                  ),
                ),
                AppButton(
                  label: 'Details',
                  variant: AppButtonVariant.text,
                  onPressed: onDetails,
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xs),
            Text.rich(
              TextSpan(
                text: '${free ? m.smokeFreeDays : m.today}',
                style: tabular(t.displayMedium?.copyWith(color: c.ink)),
                children: [
                  TextSpan(
                    text: free
                        ? '  days smoke-free · best ${m.bestSmokeFreeStreak}'
                        : '  of ${m.limit} today',
                    style: muted,
                  ),
                ],
              ),
            ),
            if (!free) ...[
              const SizedBox(height: AppSpace.s),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var i = 0; i < m.limit; i++)
                    Container(
                      key: ValueKey(
                        '${i < m.today ? 'dot-filled' : 'dot-empty'}$i',
                      ),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < m.today ? c.habits : null,
                        border: i < m.today
                            ? null
                            : Border.all(color: c.habits, width: 2),
                      ),
                    ),
                ],
              ),
              if (m.overLimit) ...[
                const SizedBox(height: AppSpace.s),
                Text(
                  "Over today's limit. Log anyway; tomorrow is a new day.",
                  style: muted,
                ),
              ],
            ],
            if (slip) ...[
              const SizedBox(height: AppSpace.s),
              Text(slipText, style: muted),
            ],
            const SizedBox(height: AppSpace.l),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: free ? 'Log a slip' : '+ Log a cigarette',
                    variant: free
                        ? AppButtonVariant.secondary
                        : AppButtonVariant.primary,
                    large: true,
                    onPressed: onLog,
                  ),
                ),
                const SizedBox(width: AppSpace.s),
                Expanded(
                  child: AppButton(
                    label: 'I have a craving',
                    variant: free
                        ? AppButtonVariant.primary
                        : AppButtonVariant.secondary,
                    large: true,
                    onPressed: onCraving,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
