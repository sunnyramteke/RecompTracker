import 'package:drift/drift.dart'
    show BooleanExpressionOperators, ComparableExpr, OrderingTerm, Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../ui/ui.dart' hide Stepper;
import '../../data/database.dart';
import '../../engine/checkin.dart';
import '../../engine/nutrition.dart';
import '../../engine/plan_clock.dart';
import '../../engine/schedule_resolver.dart';
import '../../plan/plan.dart';

class CheckInScreen extends StatelessWidget {
  const CheckInScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const GlassAppBar(title: 'Check-in'),
    body: PlanBuilder(builder: (context, plan) => _Wizard(plan)),
  );
}

const _circ = ['Waist', 'Hip', 'Chest', 'Arm', 'Thigh'];

class _Wizard extends ConsumerStatefulWidget {
  const _Wizard(this.plan);
  final Plan plan;

  @override
  ConsumerState<_Wizard> createState() => _WizardState();
}

class _WizardState extends ConsumerState<_Wizard> {
  final _c = {
    for (final k in [
      ..._circ,
      'BF',
      'Push-ups',
      'Pull-ups',
      'Plank s',
      'Sit-reach cm',
      '5 km min',
      'Mood',
      'Libido',
    ])
      k: TextEditingController(),
    for (final k in [
      'PHOTO_SUMMARY',
      'Missed reasons',
      'Pain / acidity / bloating',
    ])
      k: TextEditingController(),
  };
  int _step = 0;
  String? _decision; // 'accepted kcal' | 'accepted steps' | 'skipped'
  String? _report;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  double? _num(String k) => double.tryParse(_c[k]!.text.trim());

  Widget _field(String k, {bool text = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: TextField(
      controller: _c[k],
      decoration: InputDecoration(labelText: k),
      keyboardType: text
          ? TextInputType.text
          : const TextInputType.numberWithOptions(decimal: true),
    ),
  );

  /// Suggestion from the weigh-ins and this wizard's waist.
  Adjustment _adjustment(
    PlanDay day,
    List<DailyLogData> daily,
    List<MeasurementData> ms,
  ) {
    final weights = {
      for (final d in daily)
        if (d.weightKg != null) d.date: d.weightKg!,
    };
    final waist = _num('Waist');
    final prev =
        ms
            .where((m) => m.waistCm != null && m.date != isoDate(day.date))
            .lastOrNull
            ?.waistCm ??
        (widget.plan.profile['waistCm'] as num?)?.toDouble();
    return adjust(
      week: day.week,
      wNow: windowMean(weights, day.date),
      wPrev: windowMean(weights, day.date, offset: 14),
      wMonthAgo: windowMean(weights, day.date, offset: 28),
      dWaist: waist == null || prev == null ? null : waist - prev,
    );
  }

  Future<void> _finish(
    PlanDay day,
    Adjustment adj,
    List<DailyLogData> daily,
    List<SetPoint> sets,
  ) async {
    setState(() => _saving = true);
    final plan = widget.plan, db = ref.read(databaseProvider);
    final date = isoDate(day.date),
        from = isoDate(day.date.subtract(const Duration(days: 13)));
    double? avg(num? Function(DailyLogData) f, {int days = 14}) {
      final xs = [
        for (final d in daily)
          if (d.date.compareTo(
                    isoDate(day.date.subtract(Duration(days: days - 1))),
                  ) >=
                  0 &&
              d.date.compareTo(date) <= 0 &&
              f(d) != null)
            f(d)!.toDouble(),
      ];
      return xs.isEmpty ? null : xs.reduce((a, b) => a + b) / xs.length;
    }

    final weights = {
      for (final d in daily)
        if (d.weightKg != null) d.date: d.weightKg!,
    };
    final recent = sets.where((s) => s.date.compareTo(from) >= 0);
    final runs = await (db.select(
      db.runLog,
    )..where((t) => t.date.isBiggerOrEqualValue(from))).get();
    final sessions = {
      for (final s in await (db.select(
        db.workoutSession,
      )..where((t) => t.date.isBiggerOrEqualValue(from))).get())
        s.date,
    };
    final eatenMeals =
        (await (db.select(db.mealLog)..where(
                  (t) =>
                      t.date.isBiggerOrEqualValue(from) & t.eaten.equals(true),
                ))
                .get())
            .length;
    var missedSessions = 0, plannedMeals = 0;
    for (var i = 0; i < 14; i++) {
      final d = planDay(plan, day.date.subtract(Duration(days: i)));
      if (d.status != PlanStatus.active) continue;
      if (resolveSession(plan, d).parts.any((p) => p is WorkoutPart) &&
          !sessions.contains(isoDate(d.date))) {
        missedSessions++;
      }
      plannedMeals += menuFor(plan, d).where((s) => s.items.isNotEmpty).length;
    }
    final km = runs.fold<double>(0, (a, r) => a + (r.distanceKm ?? 0));
    final hasMeasure = [..._circ, 'BF'].any((k) => _num(k) != null);
    final hasTests = [
      'Push-ups',
      'Pull-ups',
      'Plank s',
      'Sit-reach cm',
      '5 km min',
    ].any((k) => _num(k) != null);
    final photo = parsePhotoSummary(_c['PHOTO_SUMMARY']!.text);

    final report = buildReport(
      ReportData(
        week: day.week,
        phase: day.phase!.id,
        date: date,
        wNow: windowMean(weights, day.date),
        wPrev: windowMean(weights, day.date, offset: 14),
        circumference: {for (final k in _circ) k: _num(k)},
        bodyFatPct: _num('BF'),
        hr: avg((d) => d.wakingHr),
        steps: avg((d) => d.steps),
        sleep: avg((d) => d.sleepH),
        cigarettes: avg((d) => d.cigarettes),
        topSets: {
          'Squat': topSet(recent, 'squat'),
          'Deadlift': topSet(recent, 'deadlift'),
          'Bench': topSet(recent, 'bb_bench'),
          'Pull-ups': topSet(recent, 'pullup'),
          'OHP': topSet(recent, 'db_ohp'),
        },
        runs: runs.isEmpty
            ? 'none'
            : '${runs.length} runs, ${km.toStringAsFixed(1)} km',
        missedSessions: missedSessions,
        missedReasons: _c['Missed reasons']!.text.trim().isEmpty
            ? '—'
            : _c['Missed reasons']!.text.trim(),
        missedMeals: (plannedMeals - eatenMeals).clamp(0, plannedMeals),
        notes: _c['Pain / acidity / bloating']!.text.trim().isEmpty
            ? 'none'
            : _c['Pain / acidity / bloating']!.text.trim(),
        energy: avg((d) => d.energy_1_10),
        mood: _num('Mood'),
        libido: _num('Libido'),
        rule: adj.rule,
        suggestion: adj.suggestion,
        decision: _decision == null || _decision == 'skipped'
            ? 'skipped'
            : 'accepted',
        photoLine: photo == null ? null : _c['PHOTO_SUMMARY']!.text.trim(),
      ),
    );

    final waist = _num('Waist');
    final prevWaist =
        (await (db.select(db.measurement)
                  ..where((t) => t.waistCm.isNotNull())
                  ..orderBy([(t) => OrderingTerm.desc(t.date)])
                  ..limit(1))
                .getSingleOrNull())
            ?.waistCm;
    await db.transaction(() async {
      if (hasMeasure) {
        await db
            .into(db.measurement)
            .insert(
              MeasurementCompanion.insert(
                date: date,
                waistCm: Value(_num('Waist')),
                hipCm: Value(_num('Hip')),
                chestCm: Value(_num('Chest')),
                armCm: Value(_num('Arm')),
                thighCm: Value(_num('Thigh')),
                bodyfatScalePct: Value(_num('BF')),
              ),
            );
      }
      if (hasTests) {
        await db
            .into(db.performanceTest)
            .insert(
              PerformanceTestCompanion.insert(
                date: date,
                maxPushups: Value(_num('Push-ups')?.round()),
                maxPullups: Value(_num('Pull-ups')?.round()),
                plankS: Value(_num('Plank s')?.round()),
                sitReachCm: Value(_num('Sit-reach cm')),
                fiveKMin: Value(_num('5 km min')),
              ),
            );
      }
      if (photo != null) {
        await db
            .into(db.photoSummary)
            .insert(
              PhotoSummaryCompanion.insert(
                date: date,
                rawLine: _c['PHOTO_SUMMARY']!.text.trim(),
                bfLow: Value(photo.bfLow),
                bfHigh: Value(photo.bfHigh),
                apt: Value(photo.apt),
                roundedShoulders: Value(photo.roundedShoulders),
                topPriority: Value(photo.topPriority),
              ),
            );
      }
      if (_decision == 'accepted kcal' || _decision == 'accepted steps') {
        final kcal = _decision == 'accepted kcal';
        await db
            .into(db.planOverride)
            .insert(
              PlanOverrideCompanion.insert(
                date: date,
                kind: kcal ? 'kcal' : 'steps',
                delta: kcal ? adj.kcal : adj.steps,
                reason: Value('Week ${day.week} check-in, rule ${adj.rule}'),
              ),
            );
      }
      await db
          .into(db.checkin)
          .insert(
            CheckinCompanion.insert(
              date: date,
              week: day.week,
              dWeight: Value(_dWeight(daily, day)),
              dWaist: Value(
                waist == null || prevWaist == null ? null : waist - prevWaist,
              ),
              ruleFired: Value(adj.rule),
              suggestion: Value(adj.suggestion),
              accepted: Value(_decision != null && _decision != 'skipped'),
              reportText: Value(report),
            ),
          );
    });
    if (mounted) setState(() => _report = report);
  }

  double? _dWeight(List<DailyLogData> daily, PlanDay day) {
    final w = {
      for (final d in daily)
        if (d.weightKg != null) d.date: d.weightKg!,
    };
    final a = windowMean(w, day.date), b = windowMean(w, day.date, offset: 14);
    return a == null || b == null ? null : a - b;
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final day = planDay(plan, ref.watch(todayProvider));
    if (day.status != PlanStatus.active) {
      return const Center(child: Text('The plan is not running today'));
    }
    final daily = ref.watch(allDailyProvider).value ?? const [];
    final ms = ref.watch(measurementsProvider).value ?? const [];
    final sets = ref.watch(setPointsProvider).value ?? const [];
    final adj = _adjustment(day, daily, ms);

    if (_report != null) {
      return ListView(
        padding:
            EdgeInsets.all(16) +
            EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        children: [
          Text('Report saved', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          SelectableText(_report!),
          const SizedBox(height: 16),
          AppButton(
            icon: Icons.share,
            label: 'Share report',
            large: true,
            onPressed: () =>
                SharePlus.instance.share(ShareParams(text: _report!)),
          ),
        ],
      );
    }

    final showTests = day.week % 4 == 0; // every 4 weeks (SPEC §7)
    final showPhoto = day.isPhotoDay;
    final kcalNow = ref.watch(kcalOffsetProvider);
    final belowFloor =
        adj.kcal != 0 &&
        kcalTarget(plan, day.week, kcalOffset: kcalNow + adj.kcal).talkToDoctor;

    final steps = <(String, Widget)>[
      (
        'Measurements (cm)',
        Column(
          children: [
            for (final k in [..._circ, 'BF']) _field(k),
          ],
        ),
      ),
      if (showTests)
        (
          'Performance tests',
          Column(
            children: [
              for (final k in [
                'Push-ups',
                'Pull-ups',
                'Plank s',
                'Sit-reach cm',
                '5 km min',
              ])
                _field(k),
            ],
          ),
        ),
      if (showPhoto) ('Photo summary', _field('PHOTO_SUMMARY', text: true)),
      (
        'Notes',
        Column(
          children: [
            _field('Missed reasons', text: true),
            _field('Pain / acidity / bloating', text: true),
            _field('Mood'),
            _field('Libido'),
          ],
        ),
      ),
      (
        'Result',
        _Result(
          adj,
          belowFloor,
          _decision,
          (d) => setState(() => _decision = d),
          daily,
          sets,
          day,
        ),
      ),
    ];
    final last = _step == steps.length - 1;

    return Stepper(
      currentStep: _step,
      onStepTapped: (i) => setState(() => _step = i),
      onStepCancel: _step == 0 ? null : () => setState(() => _step--),
      onStepContinue: last
          ? (_decision == null || _saving
                ? null
                : () => _finish(day, adj, daily, sets))
          : () => setState(() => _step++),
      controlsBuilder: (context, d) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            AppButton(
              onPressed: d.onStepContinue,
              label: last ? 'Save and generate report' : 'Next',
            ),
            if (d.onStepCancel != null)
              AppButton(
                onPressed: d.onStepCancel,
                label: 'Back',
                variant: AppButtonVariant.text,
              ),
          ],
        ),
      ),
      steps: [
        for (final (i, s) in steps.indexed)
          Step(
            title: Text(s.$1),
            isActive: i == _step,
            state: i < _step ? StepState.complete : StepState.indexed,
            content: Align(alignment: Alignment.centerLeft, child: s.$2),
          ),
      ],
    );
  }
}

/// §5.7 result with accept / skip. Advice flags are shown but never applied.
class _Result extends StatelessWidget {
  const _Result(
    this.adj,
    this.belowFloor,
    this.decision,
    this.onDecide,
    this.daily,
    this.sets,
    this.day,
  );
  final Adjustment adj;
  final bool belowFloor;
  final String? decision;
  final void Function(String) onDecide;
  final List<DailyLogData> daily;
  final List<SetPoint> sets;
  final PlanDay day;

  @override
  Widget build(BuildContext context) {
    double? hr(int offset) => windowMean(
      {
        for (final d in daily)
          if (d.wakingHr != null) d.date: d.wakingHr!.toDouble(),
      },
      day.date,
      days: 7,
      min: 4,
      offset: offset,
    );
    final flags = adviceFlags(sets, hrNow: hr(0), hrPrev: hr(7));
    Widget choice(String label, String value) => SelectChip(
      label: label,
      selected: decision == value,
      onTap: () => onDecide(value),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rule ${adj.rule}: ${adj.suggestion}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final f in flags)
          ListTile(
            dense: true,
            leading: const Icon(Icons.tips_and_updates),
            title: Text(f),
          ),
        const SizedBox(height: 8),
        if (belowFloor)
          const Text(
            'The kcal change would take you below 1,700 kcal. Talk to your doctor.',
          ),
        Wrap(
          spacing: 8,
          children: [
            if (adj.kcal != 0 && !belowFloor)
              choice(
                'Accept ${adj.kcal > 0 ? '+' : '−'}${adj.kcal.abs()} kcal',
                'accepted kcal',
              ),
            if (adj.choice) choice('Accept +2,000 steps', 'accepted steps'),
            choice('Skip', 'skipped'),
          ],
        ),
      ],
    );
  }
}
