import '../core/range.dart';
import '../plan/plan.dart';
import 'plan_clock.dart';

enum RunKind { runWalk, easy, intervals, tempo, repeats, long, test }

class RunPlan {
  const RunPlan(this.kind, this.description, {this.minutes, this.orSport = false});
  final RunKind kind;
  final String description;
  final Range? minutes;
  final bool orSport; // LONG_RUN_OR_SPORT: the user may pick a sport instead
}

const _deloadEasy = RunPlan(RunKind.easy, 'Easy run 25 min', minutes: Range.single(25));

/// Resolves a run token for [day] (SPEC §5.3). Returns null for non-run tokens.
RunPlan? resolveRun(Plan plan, PlanDay day, String token) {
  final week = day.week;
  final r = plan.running;
  RunBlock? block(List<RunBlock> list) => list.where((b) => b.weeks.contains(week)).firstOrNull;

  switch (token) {
    case 'RUNWALK':
      final b = block(r.phase1);
      if (b == null) return RunPlan(RunKind.runWalk, 'No run-walk entry for week $week');
      // Run-walk is already easy; on deload keep it rather than a continuous run.
      return RunPlan(
        RunKind.runWalk,
        day.isDeload ? '${b.set} (easy pace)' : b.set ?? '',
        minutes: b.totalMin == null ? null : Range.single(b.totalMin!),
      );

    case 'INTERVALS':
      final b = block(r.phase2Intervals);
      if (b == null || day.isDeload) return _deloadEasy;
      return RunPlan(RunKind.intervals, b.set ?? '');

    case 'TEMPO_OR_INTERVALS':
      // shortcut: tempo duration isn't in plan.json, so deload uses the 25 min easy run.
      if (day.isDeload) return _deloadEasy;
      final text = r.phase3['wed'] ?? '';
      final options = text.replaceFirst(RegExp(r'^Alternate:\s*'), '').split(' / ');
      if (options.length != 2) return RunPlan(RunKind.tempo, text);
      return day.phaseWeek.isOdd
          ? RunPlan(RunKind.tempo, options[0])
          : RunPlan(RunKind.repeats, options[1]);

    case 'LONG_RUN_OR_SPORT':
      final test = r.tests.where((t) => t.week == week).firstOrNull;
      if (test != null) {
        return RunPlan(RunKind.test, '5 km time trial — target ${test.target}');
      }
      if (day.phase?.id == 2) {
        final b = block(r.phase2Long);
        if (b?.min != null) {
          return RunPlan(RunKind.long, 'Long easy run ${b!.min} min', minutes: b.min, orSport: true);
        }
      }
      return RunPlan(RunKind.long, r.phase3['sat'] ?? 'Long easy run', orSport: true);
  }
  return null;
}
