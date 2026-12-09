import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../engine/smoking.dart';
import '../../ui/ui.dart';
import 'trigger_sheet.dart';

/// Settings key: price of one cigarette in ₹ (default 18).
const kCigarettePrice = 'cigarette_price';

num cigarettePrice(Map<String, String> settings) =>
    num.tryParse(settings[kCigarettePrice] ?? '') ?? 18;

/// Dots that fill as cigarettes are logged against the day's target.
class CigaretteDots extends StatelessWidget {
  const CigaretteDots({super.key, required this.count, required this.target});
  final int count, target;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.of(context).habits;
    return Wrap(
      spacing: 2,
      children: [
        for (var i = 0; i < (count > target ? count : target); i++)
          Icon(
            i < count ? Icons.circle : Icons.circle_outlined,
            size: 14,
            color: color,
          ),
      ],
    );
  }
}

/// The one optional question after a cigarette: its trigger. One tap, or skip.
class TriggerPrompt extends ConsumerWidget {
  const TriggerPrompt({super.key, required this.id, required this.onDone});
  final int id;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
    spacing: AppSpace.s,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      const Text('What came before it?'),
      for (final MapEntry(key: id, value: label) in cigaretteTriggers.entries)
        ActionChip(
          label: Text(label),
          onPressed: () {
            ref.read(databaseProvider).setCigaretteTrigger(this.id, id);
            onDone();
          },
        ),
      TextButton(onPressed: onDone, child: const Text('Skip')),
    ],
  );
}

/// Shown instead of any alarm when a cigarette is logged after the quit date.
const slipText = 'Slips happen. Your quit date still stands.';

/// 07 Logging: log now, ask the trigger in a sheet, then offer Undo for 5 s.
/// [countBefore] is today's count before this cigarette.
Future<void> logCigaretteFlow(
  BuildContext context,
  WidgetRef ref, {
  required String date,
  required int countBefore,
}) async {
  final db = ref.read(databaseProvider);
  final messenger = ScaffoldMessenger.of(context);
  unawaited(HapticFeedback.mediumImpact());
  final id = await db.logCigarette(date, ref.read(clockProvider).now());
  if (!context.mounted) return;
  final trigger = await showTriggerSheet(context);
  if (trigger != null) await db.setCigaretteTrigger(id, trigger);
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 5),
      content: Text('Logged · ${countBefore + 1} today'),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => db.undoCigarette(date),
      ),
    ),
  );
}
