import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/app.dart';
import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../engine/reminders.dart';
import '../../notifications/notifications.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conditions = ref.watch(supplementConditionsProvider);
    final disabled = ref.watch(disabledSupplementsProvider);
    final simulated = ref.watch(simulatedDateProvider);
    final settings = ref.watch(appSettingsProvider);
    final put = ref.read(appSettingsProvider.notifier).put;
    final eq = ref.watch(equipmentSettingsProvider);
    final nights = (settings[kClassNights] ?? '').split(',');
    Widget field(String label, String key, String initial) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TextFormField(
            initialValue: initial,
            decoration: InputDecoration(labelText: label),
            onChanged: (v) => put(key, v),
          ),
        );
    final header = Theme.of(context).textTheme.titleSmall;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: PlanBuilder(
        builder: (context, plan) => ListView(children: [
          const ListTile(leading: Icon(Icons.info_outline), title: Text(disclaimer)),
          ListTile(title: Text('Equipment', style: header)),
          field('Dumbbell sizes, kg (comma separated)', kDumbbells, eq.dumbbells.join(', ')),
          field('Cable stack step, kg', kCableStep, '${eq.cableStep}'),
          SwitchListTile(
            title: const Text('Beta-blocker'),
            subtitle: const Text('Turns the waking-HR bad-day test off'),
            value: settings[kBetaBlocker] == '1',
            onChanged: (on) => put(kBetaBlocker, on ? '1' : '0'),
          ),
          SwitchListTile(
            title: const Text('Squat rack available'),
            value: settings[kRack] != '0',
            onChanged: (on) => put(kRack, on ? '1' : '0'),
          ),
          ListTile(
            title: const Text('Class nights'),
            subtitle: Wrap(spacing: 6, children: [
              for (final d in weekdayShort)
                FilterChip(
                  label: Text(d),
                  selected: nights.contains(d),
                  onSelected: (on) => put(
                    kClassNights,
                    weekdayShort.where((x) => x == d ? on : nights.contains(x)).join(','),
                  ),
                ),
            ]),
          ),
          ListTile(title: Text('Supplement conditions', style: header)),
          for (final s in plan.supplements.where((s) => s.condition != null))
            SwitchListTile(
              title: Text(s.name),
              subtitle: Text(s.condition!),
              value: conditions.contains(s.id),
              onChanged: (on) => ref.read(appSettingsProvider.notifier).toggleId(kConditions, s.id, on),
            ),
          for (final s in plan.supplements.where((s) => disabled.contains(s.id)))
            ListTile(
              title: Text('${s.name} stopped'),
              trailing: TextButton(
                onPressed: () => ref.read(appSettingsProvider.notifier).toggleId(kDisabled, s.id, false),
                child: const Text('Re-enable'),
              ),
            ),
          ListTile(title: Text('Reminder times', style: header)),
          for (final MapEntry(key: id, value: fallback) in defaultReminderTimes.entries)
            ListTile(
              dense: true,
              title: Text(reminderLabels[id]!),
              trailing: Text(settings['$reminderSettingPrefix$id'] ?? fallback),
              onTap: () async {
                final [h, m] = (settings['$reminderSettingPrefix$id'] ?? fallback).split(':').map(int.parse).toList();
                final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: h, minute: m));
                if (t != null) {
                  put('$reminderSettingPrefix$id',
                      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}');
                }
              },
            ),
          const ListTile(dense: true, title: Text('Stand-and-walk reminders run hourly 10:00–18:00 on weekdays.')),
          if (notificationsSupported)
            const ListTile(
              leading: Icon(Icons.alarm),
              title: Text('Allow exact reminder times'),
              subtitle: Text('Without it, Android may deliver reminders a few minutes late'),
              onTap: requestExactReminders,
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
