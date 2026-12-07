import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'smoking_log.dart';

/// Settings section: cigarette price (US-46). Already placed in Settings.
class SmokingSettingsSection extends ConsumerWidget {
  const SmokingSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: TextFormField(
      initialValue: '${cigarettePrice(ref.read(appSettingsProvider))}',
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(
        labelText: 'Price per cigarette, ₹ (for money saved)',
      ),
      onChanged: (v) {
        if (num.tryParse(v) case final n? when n >= 0) {
          ref.read(appSettingsProvider.notifier).put(kCigarettePrice, v);
        }
      },
    ),
  );
}
