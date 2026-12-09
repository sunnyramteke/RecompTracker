import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/app.dart';
import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../data/debug_seed.dart';
import '../../engine/plan_clock.dart';
import '../../engine/reminders.dart';
import '../../notifications/notifications.dart';
import '../../plan/plan.dart';
import '../../plan/plan_loader.dart';
import '../../ui/glass_app_bar.dart';
import '../../ui/theme/theme_mode.dart';
import '../habits/habit_settings.dart';
import '../habits/smoking_settings.dart';
import '../shopping/shopping_settings.dart';
import 'display_settings.dart';
import '../workout/workout_summary.dart' show fmtKg;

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
    final plates = ref.watch(plateSettingsProvider);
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
      appBar: const GlassAppBar(title: 'Settings'),
      body: PlanBuilder(
        builder: (context, plan) => ListView(
          children: [
            const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text(disclaimer),
            ),
            ListTile(
              title: const Text('Theme'),
              subtitle: const Text('Auto = dark from 20:00 to 06:00'),
              trailing: DropdownButton<String>(
                value: themeModes.contains(settings[kThemeMode])
                    ? settings[kThemeMode]
                    : 'system',
                onChanged: (v) => put(kThemeMode, v!),
                items: [
                  for (final m in themeModes)
                    DropdownMenuItem(value: m, child: Text(m)),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Glass effects'),
              subtitle: const Text('Blurred bars; off = solid'),
              value: ref.watch(glassEffectsProvider),
              onChanged: (on) => put(kGlassEffects, on ? '1' : '0'),
            ),
            field(
              "Doctor's phone number",
              kDoctorPhone,
              settings[kDoctorPhone] ?? '',
            ),
            ListTile(title: Text('Equipment', style: header)),
            field(
              'Dumbbell sizes, kg (comma separated)',
              kDumbbells,
              eq.dumbbells.join(', '),
            ),
            field('Cable stack step, kg', kCableStep, '${eq.cableStep}'),
            field('Barbell weight, kg', kBarKg, fmtKg(plates.bar)),
            field(
              'Plates per side, kg (comma separated)',
              kPlates,
              plates.plates.map(fmtKg).join(', '),
            ),
            ListTile(title: Text('Workout player', style: header)),
            SwitchListTile(
              title: const Text('Auto-advance to the next exercise'),
              value: settings[kAutoAdvance] != '0',
              onChanged: (on) => put(kAutoAdvance, on ? '1' : '0'),
            ),
            SwitchListTile(
              title: const Text('Sound when rest ends'),
              value: settings[kRestSound] != '0',
              onChanged: (on) => put(kRestSound, on ? '1' : '0'),
            ),
            SwitchListTile(
              title: const Text('Keep screen on during a session'),
              value: settings[kKeepAwake] != '0',
              onChanged: (on) => put(kKeepAwake, on ? '1' : '0'),
            ),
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
              subtitle: Wrap(
                spacing: 6,
                children: [
                  for (final d in weekdayShort)
                    FilterChip(
                      label: Text(d),
                      selected: nights.contains(d),
                      onSelected: (on) => put(
                        kClassNights,
                        weekdayShort
                            .where((x) => x == d ? on : nights.contains(x))
                            .join(','),
                      ),
                    ),
                ],
              ),
            ),
            ListTile(title: Text('Supplement conditions', style: header)),
            for (final s in plan.supplements.where((s) => s.condition != null))
              SwitchListTile(
                title: Text(s.name),
                subtitle: Text(s.condition!),
                value: conditions.contains(s.id),
                onChanged: (on) => ref
                    .read(appSettingsProvider.notifier)
                    .toggleId(kConditions, s.id, on),
              ),
            for (final s in plan.supplements.where(
              (s) => disabled.contains(s.id),
            ))
              ListTile(
                title: Text('${s.name} stopped'),
                trailing: TextButton(
                  onPressed: () => ref
                      .read(appSettingsProvider.notifier)
                      .toggleId(kDisabled, s.id, false),
                  child: const Text('Re-enable'),
                ),
              ),
            const SmokingSettingsSection(),
            const HabitSettingsSection(),
            const ShoppingSettingsSection(),
            ListTile(title: Text('Reminder times', style: header)),
            for (final MapEntry(key: id, value: fallback)
                in defaultReminderTimes.entries)
              ListTile(
                dense: true,
                title: Text(reminderLabels[id]!),
                trailing: Text(
                  settings['$reminderSettingPrefix$id'] ?? fallback,
                ),
                onTap: () async {
                  final [
                    h,
                    m,
                  ] = (settings['$reminderSettingPrefix$id'] ?? fallback)
                      .split(':')
                      .map(int.parse)
                      .toList();
                  final t = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(hour: h, minute: m),
                  );
                  if (t != null) {
                    put(
                      '$reminderSettingPrefix$id',
                      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
                    );
                  }
                },
              ),
            const ListTile(
              dense: true,
              title: Text(
                'Stand-and-walk reminders run hourly 10:00–18:00 on weekdays.',
              ),
            ),
            if (notificationsSupported)
              const ListTile(
                leading: Icon(Icons.alarm),
                title: Text('Allow exact reminder times'),
                subtitle: Text(
                  'Without it, Android may deliver reminders a few minutes late',
                ),
                onTap: requestExactReminders,
              ),
            ListTile(title: Text('Data', style: header)),
            ListTile(
              leading: const Icon(Icons.file_download),
              title: const Text('Import plan'),
              subtitle: Text('Current plan version ${plan.meta.version}'),
              onTap: () => importPlanFile(context, ref, plan.meta.version),
            ),
            ListTile(
              leading: const Icon(Icons.ios_share),
              title: const Text('Export data'),
              subtitle: const Text('All tables as JSON + one CSV per table'),
              onTap: () => _export(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.undo),
              title: const Text('Clear plan overrides'),
              subtitle: const Text(
                'Undo accepted check-in adjustments (kcal, steps)',
              ),
              onTap: () => _clearOverrides(context, ref),
            ),
            ListTile(title: Text('About', style: header)),
            const ListTile(
              title: Text('Content credits'),
              subtitle: Text(
                'Exercise photos and instructions: Free Exercise DB '
                '(github.com/yuhonas/free-exercise-db), released into the public '
                'domain under the Unlicense.',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Licences'),
              subtitle: const Text('Includes Manrope (SIL OFL)'),
              onTap: () => showLicensePage(context: context),
            ),
            if (kDebugMode) ...[
              ListTile(title: Text('Debug', style: header)),
              ref
                  .watch(contentHealthProvider)
                  .when(
                    loading: () => const ListTile(
                      title: Text('Content health: checking…'),
                    ),
                    error: (e, _) =>
                        ListTile(title: Text('Content health failed: $e')),
                    data: (p) => ListTile(
                      title: const Text('Content health'),
                      subtitle: Text(p.isEmpty ? 'No problems' : p.join('\n')),
                    ),
                  ),
              ListTile(
                title: const Text('Seed 28 days of fake data'),
                subtitle: const Text(
                  'Overwrites daily logs for the 28 days before the current date',
                ),
                onTap: () => _seed(context, ref, plan),
              ),
              ListTile(
                title: const Text('Simulated date'),
                subtitle: Text(
                  simulated == null
                      ? 'Off (real date)'
                      : DateFormat('yyyy-MM-dd').format(simulated),
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: simulated ?? ref.read(todayProvider),
                    firstDate: DateTime(2026),
                    lastDate: DateTime(2028, 12, 31),
                  );
                  if (picked != null) {
                    ref
                        .read(simulatedDateProvider.notifier)
                        .set(
                          DateTime.utc(picked.year, picked.month, picked.day),
                        );
                  }
                },
                trailing: simulated == null
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.clear),
                        onPressed: () =>
                            ref.read(simulatedDateProvider.notifier).set(null),
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<void> _clearOverrides(BuildContext context, WidgetRef ref) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Clear plan overrides?'),
      content: const Text(
        'Calorie and step targets go back to the plan. Your logs and past check-ins are kept.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Clear'),
        ),
      ],
    ),
  );
  if (ok != true) return;
  final n = await ref.read(databaseProvider).clearPlanOverrides();
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          n == 0 ? 'No overrides were active' : 'Cleared $n override(s)',
        ),
      ),
    );
  }
}

Future<void> _seed(BuildContext context, WidgetRef ref, Plan plan) async {
  final today = ref.read(todayProvider);
  final day = planDay(plan, today);
  await seedDebugData(
    ref.read(databaseProvider),
    today,
    phase: day.phase?.id ?? 1,
    week: day.week,
  );
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Seeded 28 days')));
  }
}

/// Picks a plan file and hot-swaps it in; true when imported. Also used by the
/// splash "Import plan file" action, with [currentVersion] 0 (no plan loaded).
Future<bool> importPlanFile(
  BuildContext context,
  WidgetRef ref,
  int currentVersion,
) async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: ['json'],
  );
  if (file == null || !context.mounted) return false;
  final String message;
  try {
    final text = utf8.decode(await file.readAsBytes());
    final plan = await importPlan(
      await getApplicationDocumentsDirectory(),
      text,
      currentVersion,
    );
    ref.invalidate(
      planProvider,
    ); // SPEC §10: hot-swap; the database is untouched
    message = 'Plan version ${plan.meta.version} imported';
  } catch (e) {
    if (!context.mounted) return false;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Plan not imported'),
        content: SingleChildScrollView(child: SelectableText('$e')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    return false;
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
  return true;
}

/// SPEC §11: one JSON file with every table + one CSV per table, via the share sheet.
Future<void> _export(BuildContext context, WidgetRef ref) async {
  final db = ref.read(databaseProvider);
  final data = await db.exportAll();
  final stamp = dateKey(ref.read(todayProvider));
  final dir = await Directory(
    '${(await getTemporaryDirectory()).path}/recomp_export_$stamp',
  ).create(recursive: true);
  final columns = {
    for (final t in db.allTables)
      t.actualTableName: [for (final c in t.$columns) c.name],
  };
  // Encoding a year of rows takes long enough to drop frames, so it runs off the UI isolate.
  final (json, csvs) = await Isolate.run(
    () => (
      const JsonEncoder.withIndent(' ').convert(data),
      {
        for (final MapEntry(key: name, value: cols) in columns.entries)
          name: toCsv(cols, data[name]!),
      },
    ),
  );
  final files = [
    await File('${dir.path}/recomp_$stamp.json').writeAsString(json),
    for (final MapEntry(key: name, value: csv) in csvs.entries)
      await File('${dir.path}/$name.csv').writeAsString(csv),
  ];
  await SharePlus.instance.share(
    ShareParams(
      subject: 'Recomp Tracker export $stamp',
      files: [for (final f in files) XFile(f.path)],
    ),
  );
}
