import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../engine/readiness.dart';
import 'providers.dart';

// Hand-written (no codegen): riverpod_generator cannot resolve drift's generated row types.

/// Daily logs from 7 days before today (readiness and later M3 screens).
final recentLogsProvider = StreamProvider.autoDispose<List<DailyLogData>>((ref) {
  final today = ref.watch(todayProvider);
  return ref.watch(databaseProvider).watchDailySince(dateKey(today.subtract(const Duration(days: 7))));
});

/// Bad-day rule (SPEC §5.5) from today's sleep/HR and the previous days' HR.
final lightDayProvider = Provider.autoDispose<bool>((ref) {
  final key = dateKey(ref.watch(todayProvider));
  final logs = ref.watch(recentLogsProvider).value ?? const [];
  final todayRow = logs.where((l) => l.date == key).firstOrNull;
  return isLightDay(
    sleepH: todayRow?.sleepH,
    wakingHr: todayRow?.wakingHr?.toDouble(),
    previousHr: [for (final l in logs) if (l.date != key && l.wakingHr != null) l.wakingHr!.toDouble()],
    betaBlocker: ref.watch(betaBlockerProvider),
  );
});

/// Today's (or the latest) session row for a workout id; null before the first set.
final openSessionProvider = StreamProvider.autoDispose.family<WorkoutSessionData?, String>(
  (ref, workoutId) =>
      ref.watch(databaseProvider).watchOpenSession(dateKey(ref.watch(todayProvider)), workoutId),
);

final sessionSetsProvider = StreamProvider.autoDispose.family<List<SetLogData>, int>(
  (ref, sessionId) => ref.watch(databaseProvider).watchSets(sessionId),
);

/// One day's `daily_log` row, by 'yyyy-MM-dd'.
final dayLogProvider = StreamProvider.autoDispose.family<DailyLogData?, String>(
  (ref, date) => ref.watch(databaseProvider).watchDay(date),
);

final mealLogsProvider = StreamProvider.autoDispose.family<List<MealLogData>, String>(
  (ref, date) => ref.watch(databaseProvider).watchMeals(date),
);

final supplementLogsProvider = StreamProvider.autoDispose.family<List<SupplementLogData>, String>(
  (ref, date) => ref.watch(databaseProvider).watchSupplements(date),
);

/// Latest day up to today with a cigarette logged (SPEC §5.9 smoke-free days).
final lastSmokeProvider = StreamProvider.autoDispose<String?>(
  (ref) => ref.watch(databaseProvider).watchLastSmokeDate(dateKey(ref.watch(todayProvider))),
);
