import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/app.dart';
import '../../ui/ui.dart';

/// Train tab: the plan's workouts. Exercise library and run log join in later stories.
class TrainScreen extends StatelessWidget {
  const TrainScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Train')),
    body: PlanBuilder(
      builder: (context, plan) => plan.workouts.isEmpty
          ? const EmptyState(
              icon: Icons.fitness_center,
              message: 'No workouts in the plan',
            )
          : ListView(
              children: [
                ListTile(
                  leading: const Icon(Icons.menu_book),
                  title: const Text('Exercises'),
                  subtitle: const Text(
                    'Photos, cues and mistakes for every move',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.exercises),
                ),
                for (final MapEntry(key: id, value: w) in plan.workouts.entries)
                  ListTile(
                    title: Text(w.name),
                    subtitle: Text(
                      'Phase ${w.phase} · ${w.exercises.length} exercises',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.trainWorkout(id)),
                  ),
              ],
            ),
    ),
  );
}
