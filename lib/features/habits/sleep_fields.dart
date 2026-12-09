import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../engine/sleep.dart';
import '../../ui/ui.dart';

/// Bedtime and wake time pickers on Today's morning card (07 Sleep, US-47).
/// Defaults come from the last entry; picking either time saves both and the
/// computed hours (`sleepH`, which the light-day rule reads).
class SleepFields extends ConsumerWidget {
  const SleepFields(this.date, {super.key});
  final String date; // 'yyyy-MM-dd'

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(recentLogsProvider).value ?? const [];
    final today = logs.where((l) => l.date == date).firstOrNull;
    final last =
        (logs
                .where(
                  (l) =>
                      l.date.compareTo(date) < 0 &&
                      l.bedtime != null &&
                      l.wakeTime != null,
                )
                .toList()
              ..sort((a, b) => a.date.compareTo(b.date)))
            .lastOrNull;
    final bed = today?.bedtime ?? last?.bedtime ?? '23:00';
    final wake = today?.wakeTime ?? last?.wakeTime ?? '06:00';
    final saved = today?.bedtime != null && today?.wakeTime != null;

    void save(String b, String w) => ref
        .read(databaseProvider)
        .upsertDaily(
          date,
          DailyLogCompanion(
            bedtime: Value(b),
            wakeTime: Value(w),
            sleepH: Value(sleepHours(b, w)),
          ),
        );

    Future<void> pick(String current, void Function(String) onPicked) async {
      final [h, m] = current.split(':').map(int.parse).toList();
      final t = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: h, minute: m),
      );
      if (t == null) return;
      onPicked(
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
      );
    }

    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: Icon(Icons.bedtime, color: AppColors.of(context).habits),
        title: Text(
          saved
              ? 'Slept ${sleepHours(bed, wake).toStringAsFixed(1)} h'
              : 'Sleep last night',
        ),
        subtitle: saved ? null : const Text('Tap a time to log'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () => pick(bed, (b) => save(b, wake)),
              child: Text('Bed $bed'),
            ),
            TextButton(
              onPressed: () => pick(wake, (w) => save(bed, w)),
              child: Text('Wake $wake'),
            ),
          ],
        ),
      ),
    );
  }
}
