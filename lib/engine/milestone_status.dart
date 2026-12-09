import '../core/range.dart';

// Next-milestone card (06 Milestone card, Rules). Pure Dart.

enum MilestoneStatus { met, close, behind }

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "28 Feb".
String dayMonth(DateTime d) => '${d.day} ${_months[d.month - 1]}';

/// First Monday after plan week 1 ends (06 Order #2).
DateTime firstSummaryDate(DateTime planStart) {
  final end = planStart.add(const Duration(days: 6));
  final gap = (8 - end.weekday) % 7;
  return end.add(Duration(days: gap == 0 ? 7 : gap));
}

/// "Your first weekly summary arrives Mon 14 Dec."
String firstSummaryText(DateTime planStart) {
  final d = firstSummaryDate(planStart);
  return 'Your first weekly summary arrives ${_days[d.weekday - 1]} ${dayMonth(d)}.';
}

/// Latest values the rows compare against; null = nothing logged yet.
class MilestoneCurrent {
  const MilestoneCurrent({
    this.weightKg,
    this.waistCm,
    this.pullups,
    this.pushups,
    this.jogMin, // longest continuous jog, minutes
    this.fiveKmMin, // best 5 km time, minutes
    this.restingHr,
  });
  final double? weightKg, waistCm, jogMin, fiveKmMin, restingHr;
  final int? pullups, pushups;
}

class MilestoneRowModel {
  const MilestoneRowModel({
    required this.field,
    required this.label,
    this.baseline,
    this.current,
    required this.currentText,
    required this.targetText,
    this.progress,
    required this.status,
  });
  final String field, label, currentText, targetText;
  final double? baseline, current;

  /// 0–1 clamped; null when there is no current value (no bar).
  final double? progress;
  final MilestoneStatus status;

  /// "66.2 → 62–63 kg".
  String get display => '$currentText → $targetText';
}

class MilestoneCardModel {
  const MilestoneCardModel({
    required this.week,
    required this.date,
    required this.daysLeft,
    required this.rows,
    required this.showStatus,
    required this.isResult,
  });
  final int week, daysLeft;
  final DateTime date; // last day of that plan week
  final List<MilestoneRowModel> rows; // in spec order, fields present only

  /// Status chips shown: from plan week 4, always on a result card.
  final bool showStatus;

  /// Milestone date has passed (shown for 7 days): met / not met per row.
  final bool isResult;

  String get header => 'NEXT MILESTONE · WEEK $week';
  String get dateText => '${dayMonth(date)} · $daysLeft days';
}

/// The card for [today] (plan calendar date) at plan [week], or null when the
/// plan has no milestone left and no result card to show.
/// [baseline] holds the plan start values (same shape as [MilestoneCurrent]).
MilestoneCardModel? milestoneCard({
  required List<Map<String, dynamic>> milestones,
  required DateTime planStart,
  required DateTime today,
  required int week,
  required MilestoneCurrent current,
  MilestoneCurrent baseline = const MilestoneCurrent(),
  bool betaBlocker = false,
}) {
  DateTime dateOf(Map<String, dynamic> m) =>
      planStart.add(Duration(days: (m['week'] as int) * 7 - 1));
  Map<String, dynamic>? pick;
  var result = false;
  for (final m in milestones) {
    final d = dateOf(m);
    if (!today.isAfter(d)) {
      pick = m;
      break;
    }
    if (today.difference(d).inDays <= 7) {
      pick = m;
      result = true;
      break;
    }
  }
  if (pick == null) return null;
  final date = dateOf(pick);
  return MilestoneCardModel(
    week: pick['week'] as int,
    date: date,
    daysLeft: result ? 0 : date.difference(today).inDays,
    rows: _rows(pick, current, baseline, betaBlocker),
    showStatus: result || week >= 4,
    isResult: result,
  );
}

final _jog = RegExp(r'^jog\s+(\d+(?:\.\d+)?)\s*min', caseSensitive: false);
final _fiveK = RegExp(
  r'^5\s*km\s*<\s*(\d+(?:\.\d+)?)\s*min',
  caseSensitive: false,
);

List<MilestoneRowModel> _rows(
  Map<String, dynamic> m,
  MilestoneCurrent c,
  MilestoneCurrent b,
  bool betaBlocker,
) {
  final rows = <MilestoneRowModel>[];

  void add(
    String field,
    String label,
    Range target,
    double? cur,
    double? base, {
    required bool lowerIsBetter,
    required String targetText,
    String Function(double)? fmt,
  }) {
    final bound = (lowerIsBetter ? target.max : target.min).toDouble();
    final s = cur == null
        ? MilestoneStatus.behind
        : lowerIsBetter
        ? (cur <= bound
              ? MilestoneStatus.met
              : cur <= bound * 1.1
              ? MilestoneStatus.close
              : MilestoneStatus.behind)
        : (cur >= bound
              ? MilestoneStatus.met
              : cur >= bound * 0.9
              ? MilestoneStatus.close
              : MilestoneStatus.behind);
    double? progress;
    if (cur != null) {
      final from = base ?? 0;
      progress = from == bound
          ? (s == MilestoneStatus.met ? 1 : 0)
          : ((cur - from) / (bound - from)).clamp(0.0, 1.0);
    }
    rows.add(
      MilestoneRowModel(
        field: field,
        label: label,
        baseline: base,
        current: cur,
        currentText: cur == null ? '—' : (fmt ?? _n)(cur),
        targetText: targetText,
        progress: progress,
        status: s,
      ),
    );
  }

  if (m['weightKg'] != null) {
    final r = Range.fromJson(m['weightKg'] as Object);
    add(
      'weight',
      'Weight',
      r,
      c.weightKg,
      b.weightKg,
      lowerIsBetter: true,
      targetText: '$r kg',
    );
  }
  final waist = m['waistCmMax'] ?? m['waistCm'];
  if (waist != null) {
    final r = Range.fromJson(waist as Object);
    add(
      'waist',
      'Waist',
      r,
      c.waistCm,
      b.waistCm,
      lowerIsBetter: true,
      targetText: m['waistCmMax'] != null ? '≤ $r cm' : '$r cm',
    );
  }
  if (m['pullups'] != null) {
    final r = Range.fromJson(m['pullups'] as Object);
    add(
      'pullups',
      'Pull-ups',
      r,
      c.pullups?.toDouble(),
      b.pullups?.toDouble(),
      lowerIsBetter: false,
      targetText: '$r',
    );
  }
  if (m['pushups'] != null) {
    final r = Range.fromJson(m['pushups'] as Object);
    add(
      'pushups',
      'Push-ups',
      r,
      c.pushups?.toDouble(),
      b.pushups?.toDouble(),
      lowerIsBetter: false,
      targetText: '$r',
    );
  }
  final run = m['run'] as String?;
  if (run != null) {
    final jog = _jog.firstMatch(run), five = _fiveK.firstMatch(run);
    if (jog != null) {
      add(
        'run',
        'Run',
        Range.single(num.parse(jog.group(1)!)),
        c.jogMin,
        null,
        lowerIsBetter: false,
        targetText: 'Jog ${jog.group(1)} min',
        fmt: (v) => '${_n(v)} min',
      );
    } else if (five != null) {
      add(
        'run',
        'Run',
        Range.single(num.parse(five.group(1)!)),
        c.fiveKmMin,
        b.fiveKmMin,
        lowerIsBetter: true,
        targetText: '5 km < ${five.group(1)} min',
        fmt: (v) => '${_n(v)} min',
      );
    } else {
      throw FormatException('Unknown run target: $run');
    }
  }
  if (m['restingHrMax'] != null && !betaBlocker) {
    final r = Range.fromJson(m['restingHrMax'] as Object);
    add(
      'restingHr',
      'Resting HR',
      r,
      c.restingHr,
      b.restingHr,
      lowerIsBetter: true,
      targetText: '≤ $r bpm',
    );
  }
  return rows;
}

String _n(double v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
