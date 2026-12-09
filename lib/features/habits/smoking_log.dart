import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../engine/smoking.dart';
import '../../ui/ui.dart';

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
