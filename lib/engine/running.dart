import '../core/range.dart';
import '../plan/plan.dart';
import 'plan_clock.dart';

enum RunKind { runWalk, easy, intervals, tempo, repeats, long, test }

class RunPlan {
  const RunPlan(
    this.kind,
    this.description, {
    this.minutes,
    this.orSport = false,
  });
  final RunKind kind;
  final String description;
  final Range? minutes;
  final bool orSport; // LONG_RUN_OR_SPORT: the user may pick a sport instead
}

const _deloadEasy = RunPlan(
  RunKind.easy,
  'Easy run 25 min',
  minutes: Range.single(25),
);

/// Resolves a run token for [day] (SPEC §5.3). Returns null for non-run tokens.
RunPlan? resolveRun(Plan plan, PlanDay day, String token) {
  final week = day.week;
  final r = plan.running;
  RunBlock? block(List<RunBlock> list) =>
      list.where((b) => b.weeks.contains(week)).firstOrNull;

  switch (token) {
    case 'RUNWALK':
      final b = block(r.phase1);
      if (b == null) {
        return RunPlan(RunKind.runWalk, 'No run-walk entry for week $week');
      }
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
      final options = text
          .replaceFirst(RegExp(r'^Alternate:\s*'), '')
          .split(' / ');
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
          return RunPlan(
            RunKind.long,
            'Long easy run ${b!.min} min',
            minutes: b.min,
            orSport: true,
          );
        }
      }
      return RunPlan(
        RunKind.long,
        r.phase3['sat'] ?? 'Long easy run',
        orSport: true,
      );
  }
  return null;
}

/// One timer segment. [seconds] null = distance rep, the user taps Next when done.
class RunSegment {
  const RunSegment(this.label, this.seconds);
  final String label;
  final int? seconds;
  @override
  bool operator ==(Object other) =>
      other is RunSegment && other.label == label && other.seconds == seconds;
  @override
  int get hashCode => Object.hash(label, seconds);
  @override
  String toString() => 'RunSegment($label, $seconds)';
}

int _sec(String n, String unit) =>
    (double.parse(n) * (unit.startsWith('s') ? 1 : 60)).round();

/// Splits a run `set` string into timer segments (SPEC §7 Run screen).
/// Handles "8x(1 min jog + 2 min walk)", "20 min continuous jog" and
/// "6x400 m @ 5:45/km, 90 s walk" / "5x1 km @ 5:40/km, 2 min jog". Empty if unknown.
List<RunSegment> runSegments(String set) {
  final walk = RegExp(
    r'^(\d+)x\(([\d.]+) (min|s) jog \+ ([\d.]+) (min|s) walk\)',
  ).firstMatch(set);
  if (walk != null) {
    return [
      for (var i = 1, n = int.parse(walk[1]!); i <= n; i++) ...[
        RunSegment('Jog $i/$n', _sec(walk[2]!, walk[3]!)),
        RunSegment('Walk $i/$n', _sec(walk[4]!, walk[5]!)),
      ],
    ];
  }
  final reps = RegExp(
    r'^(\d+)x([\d.]+ k?m) @ ([\d:]+/km), ([\d.]+) (min|s) (walk|jog)',
  ).firstMatch(set);
  if (reps != null) {
    final n = int.parse(reps[1]!);
    return [
      for (var i = 1; i <= n; i++) ...[
        RunSegment('${reps[2]} @ ${reps[3]} ($i/$n)', null),
        if (i < n)
          RunSegment(
            '${reps[6]![0].toUpperCase()}${reps[6]!.substring(1)} $i/${n - 1}',
            _sec(reps[4]!, reps[5]!),
          ),
      ],
    ];
  }
  final steady = RegExp(r'^([\d.]+) min (.+)$').firstMatch(set);
  if (steady != null) return [RunSegment(steady[2]!, _sec(steady[1]!, 'min'))];
  return const [];
}
