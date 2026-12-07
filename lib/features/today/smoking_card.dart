import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../engine/smoking.dart';
import '../../plan/plan.dart';

/// One-tap cigarette counter, smoke-free days, craving timer, quitline (SPEC §5.9).
class SmokingCard extends ConsumerWidget {
  const SmokingCard(this.plan, this.week, {super.key, required this.today});
  final Plan plan;
  final int week;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = dateKey(today);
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
      today,
      last == null ? null : parseDate(last),
      plan.startDate,
    );
    final db = ref.read(databaseProvider);
    final target = cigaretteTarget(plan, week);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: const Icon(Icons.smoke_free),
          title: Text('Cigarettes today: $count of at most $target'),
          subtitle: Text('$free day${free == 1 ? '' : 's'} smoke-free'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Undo one',
                icon: const Icon(Icons.remove),
                onPressed: count == 0
                    ? null
                    : () => db.undoCigarette(date),
              ),
              IconButton.filledTonal(
                tooltip: 'Log a cigarette',
                icon: const Icon(Icons.add),
                onPressed: () =>
                    db.logCigarette(date, ref.read(clockProvider).now()),
              ),
            ],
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
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const CravingDialog(),
                ),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.call),
                label: Text('Quitline ${plan.smoking.quitline}'),
                onPressed: () => launchUrl(
                  Uri(
                    scheme: 'tel',
                    path: plan.smoking.quitline.replaceAll('-', ''),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 4-minute craving timer with the breathing cue (plan: 4 s in, 6 s out).
class CravingDialog extends StatefulWidget {
  const CravingDialog({super.key});

  @override
  State<CravingDialog> createState() => _CravingDialogState();
}

class _CravingDialogState extends State<CravingDialog> {
  static const _total = 240;
  int _elapsed = 0;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _elapsed++);
      if (_elapsed >= _total) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = _total - _elapsed;
    final done = left <= 0;
    final inhale = _elapsed % 10 < 4;
    return AlertDialog(
      title: Text(
        done
            ? 'Craving passed'
            : '${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!done)
            Text(
              inhale ? 'Breathe in…' : 'Breathe out…',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 12),
          const Text(
            'Cravings pass in 3–5 minutes. Slow breaths, 4 s in and 6 s out. '
            'Drink water, or do 10 squats.',
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(done ? 'Done' : 'Stop'),
        ),
      ],
    );
  }
}
