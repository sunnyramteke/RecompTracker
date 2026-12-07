import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../engine/smoking.dart';
import '../../plan/plan.dart';
import '../habits/smoking_log.dart';

/// Today's compact smoking row: one-tap log + optional trigger, smoke-free days,
/// craving timer, quitline (SPEC §5.9, 07 Smoking).
class SmokingCard extends ConsumerStatefulWidget {
  const SmokingCard(this.plan, this.week, {super.key, required this.today});
  final Plan plan;
  final int week;
  final DateTime today;

  @override
  ConsumerState<SmokingCard> createState() => _SmokingCardState();
}

class _SmokingCardState extends ConsumerState<SmokingCard> {
  int? _askTrigger; // id of the cigarette just logged

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final date = dateKey(widget.today);
    final count =
        ref
            .watch(recentLogsProvider)
            .value
            ?.where((l) => l.date == date)
            .firstOrNull
            ?.cigarettes ??
        0;
    final last = ref.watch(lastSmokeProvider).value;
    final free = smokeFreeDays(
      widget.today,
      last == null ? null : parseDate(last),
      plan.startDate,
    );
    final db = ref.read(databaseProvider);
    final target = cigaretteTarget(plan, widget.week);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: const Icon(Icons.smoke_free),
          title: Text(
            smokeFreeMode(plan, widget.week)
                ? '$free day${free == 1 ? '' : 's'} smoke-free'
                : 'Cigarettes today: $count of at most $target',
          ),
          subtitle: Text(
            isSlip(plan, widget.today, count)
                ? slipText
                : smokeFreeMode(plan, widget.week)
                ? 'Target: none'
                : '$free day${free == 1 ? '' : 's'} smoke-free',
          ),
          onTap: () => context.push('/more/smoking'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Undo one',
                icon: const Icon(Icons.remove),
                onPressed: count == 0 ? null : () => db.undoCigarette(date),
              ),
              IconButton.filledTonal(
                tooltip: 'Log a cigarette',
                icon: const Icon(Icons.add),
                onPressed: () async {
                  final id = await db.logCigarette(
                    date,
                    ref.read(clockProvider).now(),
                  );
                  if (mounted) setState(() => _askTrigger = id);
                },
              ),
            ],
          ),
        ),
        if (_askTrigger case final id?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TriggerPrompt(
              id: id,
              onDone: () => setState(() => _askTrigger = null),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            children: [
              FilledButton.tonalIcon(
                icon: const Icon(Icons.air),
                label: const Text('Craving'),
                onPressed: () => context.push('/more/smoking/craving'),
              ),
              QuitlineButton(plan),
            ],
          ),
        ),
      ],
    );
  }
}

/// Calls the plan's quitline.
class QuitlineButton extends StatelessWidget {
  const QuitlineButton(this.plan, {super.key});
  final Plan plan;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    icon: const Icon(Icons.call),
    label: Text('Quitline ${plan.smoking.quitline}'),
    onPressed: () => launchUrl(
      Uri(scheme: 'tel', path: plan.smoking.quitline.replaceAll('-', '')),
    ),
  );
}
