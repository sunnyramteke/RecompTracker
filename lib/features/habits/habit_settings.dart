import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../engine/reminders.dart';
import 'water_row.dart';

/// Settings section: water quick-add sizes, step estimate, water reminders
/// (US-47). Class nights already sit in Settings (Phase 1). Already placed in Settings.
class HabitSettingsSection extends ConsumerWidget {
  const HabitSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final put = ref.read(appSettingsProvider.notifier).put;
    return Column(
      children: [
        ListTile(
          title: Text(
            'Sleep, steps and water',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TextFormField(
            initialValue: waterSizesMl(settings).join(', '),
            decoration: const InputDecoration(
              labelText: 'Water quick-add sizes, ml (comma separated)',
            ),
            keyboardType: TextInputType.number,
            onChanged: (v) => put(kWaterSizes, v),
          ),
        ),
        SwitchListTile(
          title: const Text('Stand reminder "Done" adds 300 steps'),
          subtitle: const Text('An estimate for each hourly stand break'),
          value: settings[kStandSteps] != '0',
          onChanged: (on) => put(kStandSteps, on ? '1' : '0'),
        ),
        SwitchListTile(
          title: const Text('Hourly water reminders'),
          subtitle: const Text('09:30 to 19:30'),
          value: settings[kWaterHourly] == '1',
          onChanged: (on) => put(kWaterHourly, on ? '1' : '0'),
        ),
      ],
    );
  }
}
