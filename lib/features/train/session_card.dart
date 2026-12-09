import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/clock.dart';
import '../../engine/week_summary.dart';
import '../../ui/ui.dart';
import 'train_providers.dart';

typedef CardAction = ({
  String label,
  AppButtonVariant variant,
  VoidCallback onTap,
});

/// "Done 06:34 · 52 min · 14 of 14 sets" (04 Session card).
String doneLine(DoneSession s) {
  final start = s.session.startedAt, end = s.session.finishedAt ?? start;
  final min = end.difference(start).inMinutes;
  return 'Done ${istTime(start)} · $min min · ${s.setsDone} of ${s.setsPlanned} sets';
}

/// Which buttons the card shows for a day state (04 Session card table).
List<CardAction> cardActions(
  DaySummary d, {
  required VoidCallback preview, // Preview / Details
  required VoidCallback start,
  required VoidCallback summary,
  required VoidCallback exercises,
  required VoidCallback logIt,
  required VoidCallback yoga,
}) {
  CardAction a(String l, AppButtonVariant v, VoidCallback f) =>
      (label: l, variant: v, onTap: f);
  const sec = AppButtonVariant.secondary,
      pri = AppButtonVariant.primary,
      txt = AppButtonVariant.text;
  if (d.status == DayStatus.rest) return [a('Open yoga checklist', pri, yoga)];
  if (d.status == DayStatus.done) {
    return [a('View summary', sec, summary), a('Exercises', txt, exercises)];
  }
  if (d.isToday) {
    return [
      a(d.kind == DayKind.strength ? 'Preview' : 'Details', sec, preview),
      a('Start', pri, start),
    ];
  }
  if (d.status == DayStatus.upcoming) {
    return [a('Preview', sec, preview)];
  }
  return [a('Log it now', sec, logIt)];
}

/// 04 Session card for the selected day.
class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.day,
    required this.done,
    required this.time,
    required this.actions,
  });
  final DaySummary day;
  final DoneSession? done;
  final String time; // 'HH:mm'
  final List<CardAction> actions;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final d = day;
    final when = d.isToday
        ? 'TODAY'
        : DateFormat('EEE d MMM').format(d.date).toUpperCase();
    final top = '$when · ${d.isRest ? 'ALL DAY' : time}';
    final badges = {
      for (final b in d.badges)
        b: switch (b) {
          'Deload' => BadgeKind.deload,
          'Light day' => BadgeKind.light,
          _ => BadgeKind.maintenance,
        },
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategorySwatch(
                d.isRest ? SwatchCategory.habits : SwatchCategory.training,
              ),
              const SizedBox(width: AppSpace.s),
              Flexible(
                child: Text(top, style: t.labelSmall?.copyWith(color: c.muted)),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          Text(d.title, style: t.titleLarge?.copyWith(color: c.ink)),
          const SizedBox(height: AppSpace.xs),
          Text(
            done != null && d.status == DayStatus.done
                ? doneLine(done!)
                : d.subtitle,
            style: t.bodyMedium?.copyWith(color: c.muted),
          ),
          if (badges.isNotEmpty) ...[
            const SizedBox(height: AppSpace.s),
            Wrap(
              spacing: AppSpace.s,
              runSpacing: AppSpace.xs,
              children: [
                for (final e in badges.entries)
                  StatusBadge(e.key, kind: e.value),
              ],
            ),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: AppSpace.m),
            Row(
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpace.s),
                  Flexible(
                    child: AppButton(
                      label: actions[i].label,
                      variant: actions[i].variant,
                      onPressed: actions[i].onTap,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
