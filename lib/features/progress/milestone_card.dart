import 'package:flutter/material.dart';

import '../../engine/milestone_status.dart';
import '../../ui/ui.dart';

/// 06 Milestone card: header, one row per target (bar + now → target + chip).
class MilestoneCard extends StatelessWidget {
  const MilestoneCard(this.model, {super.key});
  final MilestoneCardModel model;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final muted = t.bodySmall?.copyWith(color: c.muted);
    final m = model;
    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  m.isResult ? 'WEEK ${m.week} MILESTONE · RESULT' : m.header,
                  style: t.labelSmall?.copyWith(color: c.muted),
                ),
              ),
              if (!m.isResult) Text(m.dateText, style: tabular(muted)),
            ],
          ),
          if (!m.showStatus)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.xs),
              child: Text(
                "Status shows from week 4, once there's a trend.",
                style: muted,
              ),
            ),
          const SizedBox(height: AppSpace.s),
          for (final r in m.rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    child: Text(r.label, style: t.bodyMedium),
                  ),
                  Expanded(child: _Bar(r.progress)),
                  const SizedBox(width: AppSpace.s),
                  SizedBox(
                    width: 112,
                    child: Text(
                      r.display,
                      textAlign: TextAlign.end,
                      style: tabular(muted),
                    ),
                  ),
                  if (m.showStatus) ...[
                    const SizedBox(width: AppSpace.xs),
                    _chip(r, m.isResult),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Never red; colour is backed by the label.
  Widget _chip(MilestoneRowModel r, bool result) => switch (r.status) {
    MilestoneStatus.met => const InfoChip('Met', done: true),
    MilestoneStatus.close when !result => const InfoChip('Close'),
    _ => InfoChip(result ? 'Not met' : 'Behind'),
  };
}

class _Bar extends StatelessWidget {
  const _Bar(this.value);
  final double? value; // null: no current value, no bar

  @override
  Widget build(BuildContext context) {
    if (value == null) return const SizedBox(height: 6);
    final c = AppColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 6,
        child: LinearProgressIndicator(
          value: value,
          minHeight: 6,
          color: c.brand,
          backgroundColor: c.track,
        ),
      ),
    );
  }
}
