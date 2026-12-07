import 'dart:developer' as developer;

import '../plan/plan.dart';
import 'plan_clock.dart';
import 'running.dart';

sealed class SessionPart {
  const SessionPart(this.token);
  final String token;
}

class WorkoutPart extends SessionPart {
  const WorkoutPart(super.token, this.workout, this.exercises);
  final Workout workout;
  final List<PlannedExercise> exercises;
}

class PlannedExercise {
  const PlannedExercise(this.exercise, this.sets, {this.loadFactor = 1.0});
  final Exercise exercise;
  final int sets;
  final double loadFactor; // × last working weight; 0.9 on deload
}

class WalkPart extends SessionPart {
  const WalkPart(super.token, this.minutes);
  final int minutes;
}

class ChecklistPart extends SessionPart {
  const ChecklistPart(super.token, this.title, this.items);
  final String title;
  final List<String> items;
}

class RunPart extends SessionPart {
  const RunPart(super.token, this.run);
  final RunPlan run;
}

class ActivityPart extends SessionPart {
  const ActivityPart(super.token, this.label);
  final String label;
}

class UnknownPart extends SessionPart {
  const UnknownPart(super.token);
}

class TodaySession {
  const TodaySession(this.token, this.parts, {this.phase3 = false});
  final String token; // the raw schedule string
  final List<SessionPart> parts;
  final bool phase3; // show plan.phase3Changes as a banner
}

const coreChecklist = [
  'RKC plank 3 × 20–30 s',
  'Pallof press 2 × 10/side',
  'Calf raise 2 × 15',
];

/// Today's session (SPEC §5.2, §4.3). [lightDay] comes from the readiness rule
/// (§5.5): keep the first exercise and mobility only (warm-up stays in the player).
TodaySession resolveSession(Plan plan, PlanDay day, {bool lightDay = false}) {
  if (day.phase == null) return const TodaySession('', []);
  final raw = plan.schedule['${day.phase!.id}']?[day.weekday] ?? '';
  var phase3 = false;
  final parts = <SessionPart>[];

  for (final component in raw.split('+').where((c) => c.isNotEmpty)) {
    final options = component.split('|');
    final token = options.length > 1
        ? (day.phaseWeek.isOdd ? options[0] : options[1])
        : component;
    if (token == 'P3') {
      phase3 = true;
      continue;
    }
    parts.add(_part(plan, day, token));
  }

  if (lightDay) {
    final first = parts.whereType<WorkoutPart>().firstOrNull;
    parts
      ..clear()
      ..addAll([
        if (first != null && first.exercises.isNotEmpty)
          WorkoutPart(
            first.token,
            first.workout,
            first.exercises.take(1).toList(),
          ),
        ChecklistPart('MOBILITY', 'Daily mobility', plan.dailyMobility),
      ]);
  }
  return TodaySession(raw, parts, phase3: phase3);
}

SessionPart _part(Plan plan, PlanDay day, String token) {
  final workout = plan.workouts[token];
  if (workout != null) {
    return WorkoutPart(token, workout, [
      for (final e in workout.exercises)
        day.isDeload
            ? PlannedExercise(e, (e.sets / 2).ceil(), loadFactor: 0.9)
            : PlannedExercise(e, e.sets),
    ]);
  }
  final run = resolveRun(plan, day, token);
  if (run != null) return RunPart(token, run);

  return switch (token) {
    'WALK30' => WalkPart(token, 30),
    'MOBILITY' => ChecklistPart(token, 'Daily mobility', plan.dailyMobility),
    'CORE' => ChecklistPart(token, 'Core', coreChecklist),
    'REST' => ChecklistPart(token, 'Rest day', const []),
    'YOGA' => ChecklistPart(token, 'Yoga', const ['30-minute yoga flow']),
    'SPORT_EASY' || 'SPORT_OR_SWIM' => ActivityPart(
      token,
      'Football, badminton or swim — 45–60 min easy',
    ),
    _ => _unknown(token),
  };
}

SessionPart _unknown(String token) {
  developer.log('Unknown schedule token "$token"', name: 'schedule');
  return UnknownPart(token);
}
