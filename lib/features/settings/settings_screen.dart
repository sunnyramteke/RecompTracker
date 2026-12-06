import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/app.dart';
import '../../app/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conditions = ref.watch(supplementConditionsProvider);
    final disabled = ref.watch(disabledSupplementsProvider);
    final simulated = ref.watch(simulatedDateProvider);
    final header = Theme.of(context).textTheme.titleSmall;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: PlanBuilder(
        builder: (context, plan) => ListView(children: [
          const ListTile(leading: Icon(Icons.info_outline), title: Text(disclaimer)),
          ListTile(title: Text('Supplement conditions', style: header)),
          for (final s in plan.supplements.where((s) => s.condition != null))
            SwitchListTile(
              title: Text(s.name),
              subtitle: Text(s.condition!),
              value: conditions.contains(s.id),
              onChanged: (on) => ref.read(supplementConditionsProvider.notifier).set(s.id, on),
            ),
          for (final s in plan.supplements.where((s) => disabled.contains(s.id)))
            ListTile(
              title: Text('${s.name} stopped'),
              trailing: TextButton(
                onPressed: () => ref.read(disabledSupplementsProvider.notifier).set(s.id, false),
                child: const Text('Re-enable'),
              ),
            ),
          if (kDebugMode) ...[
            ListTile(title: Text('Debug', style: header)),
            ListTile(
              title: const Text('Simulated date'),
              subtitle: Text(simulated == null ? 'Off (real date)' : DateFormat('yyyy-MM-dd').format(simulated)),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: simulated ?? ref.read(todayProvider),
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2028, 12, 31),
                );
                if (picked != null) {
                  ref.read(simulatedDateProvider.notifier).set(DateTime.utc(picked.year, picked.month, picked.day));
                }
              },
              trailing: simulated == null
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.clear),
                      onPressed: () => ref.read(simulatedDateProvider.notifier).set(null),
                    ),
            ),
          ],
        ]),
      ),
    );
  }
}
