import '../core/range.dart';
import 'progression.dart';

// Check-in and adjustment engine (SPEC §5.7), report (§8), milestones (§5.10). Pure Dart.

/// 'yyyy-MM-dd' of a plan calendar date (UTC midnight).
String isoDate(DateTime d) => d.toIso8601String().substring(0, 10);

/// Mean of [values] (keyed 'yyyy-MM-dd') over [days] days ending [end] inclusive, shifted back
/// by [offset] days. Null when fewer than [min] days have a value.
double? windowMean(
  Map<String, double> values,
  DateTime end, {
  int days = 14,
  int min = 10,
  int offset = 0,
}) {
  final xs = [
    for (var i = offset; i < offset + days; i++)
      values[isoDate(end.subtract(Duration(days: i)))],
  ].nonNulls.toList();
  return xs.length < min ? null : xs.reduce((a, b) => a + b) / xs.length;
}

class Adjustment {
  const Adjustment(
    this.rule,
    this.suggestion, {
    this.kcal = 0,
    this.steps = 0,
    this.choice = false,
  });
  final String rule;
  final String suggestion;
  final int kcal; // suggested kcalOffset change
  final int steps; // suggested step-target change
  final bool choice; // true: the user picks the kcal change OR the steps change, never both

  bool get actionable => kcal != 0 || steps != 0;
}

const notEnoughData = Adjustment(
  '—',
  'Not enough data (need 10 weigh-ins in each 14-day window)',
);

/// Weeks 1–30 table, first match wins; weeks 31–52 compare [wNow] with [wMonthAgo] (mean of the
/// 14 days ending 28 days before the check-in).
Adjustment adjust({
  required int week,
  double? wNow,
  double? wPrev,
  double? wMonthAgo,
  double? dWaist,
}) {
  if (week >= 31) {
    if (wNow == null || wMonthAgo == null) return notEnoughData;
    return wNow - wMonthAgo > 1.0
        ? const Adjustment(
            '31–52',
            'Weight up over 4 weeks: −150 kcal',
            kcal: -150,
          )
        : const Adjustment('31–52', 'No change');
  }
  if (wNow == null || wPrev == null) return notEnoughData;
  final dW = double.parse(
    (wNow - wPrev).toStringAsFixed(2),
  ); // 64.4 − 65 must hit −0.6 exactly
  if (dW < -1.5) return const Adjustment('1', '+150 kcal', kcal: 150);
  if (dW > -0.4 && dWaist != null && dWaist <= -1.0) {
    return const Adjustment('2', 'No change (recomposition)');
  }
  if (dW > -0.4 && dWaist != null && dWaist >= 0) {
    return const Adjustment(
      '3',
      '−150 kcal or +2,000 steps (pick one)',
      kcal: -150,
      steps: 2000,
      choice: true,
    );
  }
  if (dW >= -1.0 && dW <= -0.6) {
    return const Adjustment('4', 'No change (on track)');
  }
  if (dW > -0.4 && dWaist == null) {
    return const Adjustment('5', 'No change (no earlier waist to compare)');
  }
  return const Adjustment('5', 'No change');
}

/// One logged strength set joined with its session date.
class SetPoint {
  const SetPoint(
    this.date,
    this.exerciseId,
    this.weightKg,
    this.reps,
    this.rpe,
  );
  final String date;
  final String exerciseId;
  final double weightKg;
  final int reps;
  final double? rpe;
}

/// Best e1RM per session date, oldest first (sets over 10 reps are ignored, SPEC §5.4).
List<MapEntry<String, double>> e1rmSeries(
  Iterable<SetPoint> sets,
  String exerciseId,
) {
  final byDate = <String, double>{};
  for (final s in sets.where((s) => s.exerciseId == exerciseId)) {
    final v = e1rm(s.weightKg, s.reps);
    if (v != null && v > (byDate[s.date] ?? 0)) byDate[s.date] = v;
  }
  return byDate.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
}

/// Heaviest set (then most reps), as `w×r@rpe`; null without sets.
String? topSet(Iterable<SetPoint> sets, String exerciseId) {
  SetPoint? best;
  for (final s in sets.where((s) => s.exerciseId == exerciseId)) {
    if (best == null ||
        s.weightKg > best.weightKg ||
        (s.weightKg == best.weightKg && s.reps > best.reps)) {
      best = s;
    }
  }
  if (best == null) return null;
  String f(num n) => n == n.roundToDouble() ? '${n.round()}' : '$n';
  return '${f(best.weightKg)}×${best.reps}${best.rpe == null ? '' : '@${f(best.rpe!)}'}';
}

const mainLifts = ['squat', 'deadlift', 'bb_bench'];

/// Advice flags (SPEC §5.7): advice only, never a rule.
List<String> adviceFlags(
  Iterable<SetPoint> sets, {
  double? hrNow,
  double? hrPrev,
}) {
  var dropping = 0;
  for (final id in mainLifts) {
    final s = e1rmSeries(sets, id).map((e) => e.value).toList();
    if (s.length >= 3 &&
        s[s.length - 1] < s[s.length - 2] &&
        s[s.length - 2] < s[s.length - 3]) {
      dropping++;
    }
  }
  return [
    if (dropping >= 2) '+150 kcal on training days; check sleep (2+ main lifts dropped two sessions in a row)',
    if (hrNow != null && hrPrev != null && hrNow - hrPrev >= 5)
      'Easy runs only this week; tell your doctor if it continues (waking HR up ${(hrNow - hrPrev).toStringAsFixed(0)})',
  ];
}

class ReportData {
  const ReportData({
    required this.week,
    required this.phase,
    required this.date,
    this.wNow,
    this.wPrev,
    this.circumference = const {},
    this.bodyFatPct,
    this.hr,
    this.steps,
    this.sleep,
    this.cigarettes,
    this.topSets = const {},
    this.runs = '—',
    this.missedSessions = 0,
    this.missedReasons = '—',
    this.missedMeals = 0,
    this.notes = '—',
    this.energy,
    this.mood,
    this.libido,
    required this.rule,
    required this.suggestion,
    required this.decision,
    this.photoLine,
  });

  final int week, phase;
  final String date;
  final double? wNow, wPrev;
  final Map<String, double?> circumference; // Waist, Hip, Chest, Arm, Thigh
  final double? bodyFatPct, hr, steps, sleep, cigarettes, energy, mood, libido;
  final Map<String, String?> topSets; // label → w×r@rpe
  final String runs, missedReasons, notes, rule, suggestion, decision;
  final int missedSessions, missedMeals;
  final String? photoLine;
}

String _n(num? v, [int digits = 1]) =>
    v == null ? '—' : v.toStringAsFixed(digits);

String buildReport(ReportData r) {
  final dW = r.wNow != null && r.wPrev != null ? r.wNow! - r.wPrev! : null;
  final change = dW == null
      ? '—'
      : '${dW > 0 ? '+' : ''}${dW.toStringAsFixed(2)}';
  return [
    'CHECK-IN — Week ${r.week}, Phase ${r.phase} (${r.date})',
    'Weight: 14-day avg ${_n(r.wNow, 2)} kg (prev ${_n(r.wPrev, 2)}, change $change)',
    '${r.circumference.entries.map((e) => '${e.key} ${_n(e.value)}').join(' | ')} cm | Scale BF ${_n(r.bodyFatPct)}%',
    'Waking HR avg ${_n(r.hr, 0)} | Steps avg ${_n(r.steps, 0)} | Sleep avg ${_n(r.sleep)} h | Cigarettes/day ${_n(r.cigarettes)}',
    'Top sets: ${r.topSets.entries.map((e) => '${e.key} ${e.value ?? '—'}').join(' | ')}',
    'Runs: ${r.runs}',
    'Missed sessions: ${r.missedSessions} (${r.missedReasons}) | Missed meals: ${r.missedMeals}',
    'Pain / acidity / bloating: ${r.notes}',
    'Energy ${_n(r.energy)}/10 | Mood ${_n(r.mood, 0)}/10 | Libido ${_n(r.libido, 0)}/10',
    'Rule fired: ${r.rule} → ${r.suggestion} (${r.decision})',
    if (r.photoLine != null && r.photoLine!.isNotEmpty) r.photoLine!,
  ].join('\n');
}

/// `PHOTO_SUMMARY | bf_low | bf_high | apt | rounded_shoulders | top_priority` (SPEC §4.2 storeLine).
/// Null when the line does not have the six fields.
({
  double? bfLow,
  double? bfHigh,
  String apt,
  String roundedShoulders,
  String topPriority,
})?
parsePhotoSummary(String line) {
  final p = line.split('|').map((s) => s.trim()).toList();
  if (p.length != 6 || p[0] != 'PHOTO_SUMMARY') return null;
  return (
    bfLow: double.tryParse(p[1]),
    bfHigh: double.tryParse(p[2]),
    apt: p[3],
    roundedShoulders: p[4],
    topPriority: p[5],
  );
}

enum MilestoneStatus { met, close, behind, unknown }

class MilestoneRow {
  const MilestoneRow(this.label, this.target, this.current, this.status);
  final String label, target, current;
  final MilestoneStatus status;
}

MilestoneStatus _status(num? value, num target, {required bool lowerIsBetter}) {
  if (value == null) return MilestoneStatus.unknown;
  if (lowerIsBetter ? value <= target : value >= target) {
    return MilestoneStatus.met;
  }
  return (value - target).abs() <= target * 0.1
      ? MilestoneStatus.close
      : MilestoneStatus.behind;
}

/// The next milestone not yet past (or the last one) for [week].
Map<String, dynamic>? nextMilestone(
  List<Map<String, dynamic>> milestones,
  int week,
) =>
    milestones.where((m) => (m['week'] as num) >= week).firstOrNull ??
    milestones.lastOrNull;

/// Each field of [m] against the latest data (SPEC §5.10): met, close (within 10%) or behind.
List<MilestoneRow> milestoneRows(
  Map<String, dynamic> m, {
  double? weightKg,
  double? waistCm,
  int? pullups,
  int? pushups,
  double? fiveKMin,
  double? restingHr,
}) {
  String cur(num? v) => v == null
      ? '—'
      : Range.single(double.parse(v.toStringAsFixed(1))).toString();
  MilestoneRow row(
    String label,
    Object target,
    num? v,
    num bound, {
    required bool lower,
  }) => MilestoneRow(
    label,
    '$target',
    cur(v),
    _status(v, bound, lowerIsBetter: lower),
  );
  final run = m['run'] as String?;
  final fiveK = run == null
      ? null
      : RegExp(r'5 km < (\d+)').firstMatch(run)?.group(1);
  return [
    if (m['weightKg'] != null)
      row(
        'Weight kg',
        Range.fromJson(m['weightKg'] as Object),
        weightKg,
        Range.fromJson(m['weightKg'] as Object).max,
        lower: true,
      ),
    if (m['waistCmMax'] != null)
      row(
        'Waist cm (max)',
        m['waistCmMax'] as num,
        waistCm,
        m['waistCmMax'] as num,
        lower: true,
      ),
    if (m['waistCm'] != null)
      row(
        'Waist cm',
        Range.fromJson(m['waistCm'] as Object),
        waistCm,
        Range.fromJson(m['waistCm'] as Object).max,
        lower: true,
      ),
    if (m['pullups'] != null)
      row(
        'Pull-ups',
        Range.fromJson(m['pullups'] as Object),
        pullups,
        Range.fromJson(m['pullups'] as Object).min,
        lower: false,
      ),
    if (m['pushups'] != null)
      row(
        'Push-ups',
        m['pushups'] as num,
        pushups,
        m['pushups'] as num,
        lower: false,
      ),
    if (run != null)
      fiveK == null
          ? MilestoneRow(
              'Run',
              run,
              '—',
              MilestoneStatus.unknown,
            ) // free text, e.g. "jog 20 min"
          : row(
              '5 km (min)',
              '< $fiveK',
              fiveKMin,
              num.parse(fiveK),
              lower: true,
            ),
    if (m['restingHrMax'] != null)
      row(
        'Resting HR (max)',
        m['restingHrMax'] as num,
        restingHr,
        m['restingHrMax'] as num,
        lower: true,
      ),
  ];
}
