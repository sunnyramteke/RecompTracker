import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../engine/exercise_guide.dart';
import '../../ui/ui.dart';
import '../workout/workout_summary.dart';

/// A finished session's summary, reopened from Train ("View summary").
class SessionSummaryRoute extends ConsumerWidget {
  const SessionSummaryRoute({super.key, required this.sessionId});
  final int sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Summary')),
    body: FutureBuilder<(WorkoutSessionData, List<SetLogData>)>(
      future: () async {
        final db = ref.read(databaseProvider);
        final s = await (db.select(
          db.workoutSession,
        )..where((t) => t.id.equals(sessionId))).getSingle();
        final sets =
            await (db.select(db.setLog)
                  ..where((t) => t.sessionId.equals(sessionId))
                  ..orderBy([(t) => OrderingTerm.asc(t.id)]))
                .get();
        return (s, sets);
      }(),
      builder: (context, snap) {
        final plan = ref.watch(planProvider).value;
        final data = snap.data;
        if (snap.hasError) {
          return EmptyState(
            icon: Icons.error_outline,
            message: '${snap.error}',
          );
        }
        if (data == null || plan == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final w = plan.workouts[data.$1.workoutId];
        final names = exerciseNames(plan);
        return WorkoutSummary(
          session: data.$1,
          sets: data.$2,
          planned:
              w?.exercises.fold<int>(0, (a, e) => a + e.sets) ?? data.$2.length,
          exercises: w?.exercises ?? const [],
          name: (id) => exerciseDisplayName(names, id),
        );
      },
    ),
  );
}
