import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/app.dart';
import '../../core/clock.dart';
import '../../ui/ui.dart';
import '../exercise/exercise_guide.dart';

/// Read-only view of plan.json (SPEC §7).
class PlanBrowserScreen extends StatelessWidget {
  const PlanBrowserScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Plan')),
    body: PlanBuilder(
      builder: (context, plan) => ListView(
        children: [
          ExpansionTile(
            title: const Text('Phases'),
            children: [
              for (final p in plan.phases)
                ListTile(
                  title: Text('Phase ${p.id} · ${p.name}'),
                  subtitle: Text(
                    'Weeks ${p.weeks} (${p.start} → ${p.end})'
                    '${p.entryCheck == null ? '' : '\nEntry: ${p.entryCheck}'}',
                  ),
                ),
              ListTile(
                title: const Text('Deload weeks'),
                subtitle: Text(
                  '${plan.deloadWeeks.join(', ')}\n${plan.deloadRule}',
                ),
              ),
            ],
          ),
          ExpansionTile(
            title: const Text('Workouts'),
            initiallyExpanded: true,
            children: [
              for (final MapEntry(key: id, value: w) in plan.workouts.entries)
                ListTile(
                  title: Text(w.name),
                  subtitle: Text(
                    'Phase ${w.phase} · ${w.exercises.length} exercises',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.planWorkout(id)),
                ),
            ],
          ),
          _list('Warm-up', plan.warmup),
          _list('Cool-down', plan.cooldown),
          _list('Daily mobility', plan.dailyMobility),
          ExpansionTile(
            title: const Text('Meal plan'),
            children: [
              for (final day in weekdayShort)
                ExpansionTile(
                  title: Text(day),
                  children: [
                    for (final MapEntry(key: slot, value: ids)
                        in plan.mealPlan[day]!.entries)
                      ListTile(
                        dense: true,
                        leading: Text(plan.mealSlots[slot]?.time ?? slot),
                        title: Text(
                          ids.isEmpty
                              ? '300 ml water'
                              : ids
                                    .map((id) => plan.foods[id]!.name)
                                    .join('\n'),
                        ),
                      ),
                  ],
                ),
            ],
          ),
          _list('Phase 3 changes', plan.phase3Changes),
          _list('Progression rules', plan.progressionRules),
          _list('Adjustment rules', [
            for (final r in plan.adjustmentRules)
              '${r.phase == null ? '' : '${r.phase}: '}${r.condition} → ${r.action}',
          ]),
        ],
      ),
    ),
  );

  Widget _list(String title, List<String> items) => ExpansionTile(
    title: Text(title),
    children: [for (final i in items) ListTile(dense: true, title: Text(i))],
  );
}

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => PlanBuilder(
    builder: (context, plan) {
      final w = plan.workouts[id];
      return Scaffold(
        appBar: AppBar(title: Text(w?.name ?? id)),
        body: w == null
            ? const EmptyState(
                icon: Icons.search_off,
                message: 'No such workout',
              )
            : ListView(
                children: [
                  if (w.rounds != null)
                    ListTile(
                      title: Text(
                        '${w.rounds} rounds, ${w.restBetweenRoundsSec ?? 0} s rest between rounds',
                      ),
                    ),
                  for (final e in w.exercises)
                    ListTile(
                      onTap: () => showExerciseGuide(context, e.id),
                      title: Text(e.name),
                      subtitle: Text(
                        [
                          '${e.sets} × ${e.repsText}',
                          if (e.rpe != null) 'RPE ${e.rpe}',
                          if (e.restSec != null) 'rest ${e.restSec} s',
                          if (e.cue.isNotEmpty) e.cue,
                          if (e.substitutes.isNotEmpty)
                            'Swap: ${e.substitutes.join(', ')}',
                        ].join('\n'),
                      ),
                    ),
                ],
              ),
      );
    },
  );
}
