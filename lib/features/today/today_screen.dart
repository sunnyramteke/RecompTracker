import 'package:drift/drift.dart' show GeneratedColumn, Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../engine/nutrition.dart';
import '../../engine/plan_clock.dart';
import '../../engine/running.dart';
import '../../engine/schedule_resolver.dart';
import '../../engine/supplements.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';
import '../exercise/exercise_guide.dart';
import '../exercise/exercise_library_screen.dart';
import '../habits/sleep_fields.dart';
import '../meals/meals_screen.dart';
import '../progress/weekly_summary_card.dart';
import 'smoking_card.dart';

// Built once: intl formatters parse their pattern on construction.
final _dateFmt = DateFormat('EEEE d MMMM yyyy');
final _numFmt = NumberFormat.decimalPattern();

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Today')),
    body: PlanBuilder(builder: (context, plan) => _Today(plan)),
  );
}

class _Today extends ConsumerWidget {
  const _Today(this.plan);
  final Plan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayProvider);
    final day = planDay(plan, date);
    final text = Theme.of(context).textTheme;

    switch (day.status) {
      case PlanStatus.beforeStart:
        return _Message(
          'Plan starts ${DateFormat('d MMMM').format(plan.startDate)}',
        );
      case PlanStatus.complete:
        return const _Message('Plan complete — import the next plan');
      case PlanStatus.active:
    }

    final phase = day.phase!;
    final lightDay = ref.watch(lightDayProvider);
    final session = resolveSession(plan, day, lightDay: lightDay);
    final kcal = kcalTarget(
      plan,
      day.week,
      kcalOffset: ref.watch(kcalOffsetProvider),
    );
    final protein = nutritionTargetFor(plan, day.week).proteinG;
    final supplements = supplementsDue(
      plan,
      day.week,
      conditionsMet: ref.watch(supplementConditionsProvider),
      disabled: ref.watch(disabledSupplementsProvider),
    );
    final additions = week31Additions(plan, day.week);
    final key = dateKey(date);
    final meals = ref.watch(mealLogsProvider(key)).value ?? const [];
    final eaten = eatenOf(meals);
    final taken = {
      for (final l in ref.watch(supplementLogsProvider(key)).value ?? const [])
        if (l.taken) l.supplementId,
    };

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text(_dateFmt.format(date), style: text.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            Chip(label: Text('Week ${day.week}')),
            Chip(
              label: Text(
                'Phase ${phase.id} · ${phase.name} · wk ${day.phaseWeek}',
              ),
            ),
            if (day.isDeload)
              Chip(
                label: const Text('Deload'),
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .tertiaryContainer,
              ),
          ],
        ),
        if (day.isCheckInDay)
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            margin: const EdgeInsets.only(top: 8),
            child: ListTile(
              leading: const Icon(Icons.fact_check),
              title: const Text('Check-in due today'),
              trailing: FilledButton(
                onPressed: () => context.go('/more/checkin'),
                child: const Text('Start'),
              ),
            ),
          ),
        if (day.isPhotoDay)
          const _Banner(
            Icons.photo_camera,
            'Photo analysis due — paste the PHOTO_SUMMARY line at check-in',
          ),
        const _ResumeCard(),
        const WeeklySummaryTodayCard(),
        _DoctorCard(supplements),
        ReadinessCard(key, light: lightDay),
        SleepFields(key),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            icon: const Icon(Icons.edit_note),
            label: const Text('Daily log'),
            onPressed: () => context.go('/more/log'),
          ),
        ),
        _Section('Session', [
          if (session.phase3)
            _Banner(
              Icons.bolt,
              'Phase 3 changes:\n${plan.phase3Changes.map((c) => '• $c').join('\n')}',
            ),
          for (final part in session.parts)
            _PartTile(part, deload: day.isDeload),
        ]),
        _Section('Targets', [
          ListTile(
            leading: const Icon(Icons.local_fire_department),
            title: Text(
              kcal.talkToDoctor ? 'Talk to your doctor' : '${kcal.kcal} kcal',
            ),
            subtitle: Text(
              'Protein $protein g${kcal.maintenance ? ' · maintenance week' : ''}',
            ),
          ),
          _Counter(
            key,
            Icons.directions_walk,
            (v) =>
                '${_numFmt.format(v)} of '
                '${_numFmt.format(stepsTarget(plan, day.week, stepOffset: ref.watch(stepOffsetProvider)))} steps',
            (db) => db.dailyLog.steps,
            (r) => r.steps,
            1000,
          ),
          _Counter(
            key,
            Icons.water_drop,
            (v) => '$v of ${plan.dailyTargets.waterL} L water',
            (db) => db.dailyLog.waterL,
            (r) => r.waterL,
            0.25,
            subtitle:
                '+${plan.dailyTargets.waterExtraPerTrainingHourL} L per training hour',
          ),
        ]),
        _Section('Smoking', [SmokingCard(plan, day.week, today: date)]),
        _Section('Meals', [
          for (final slot in menuFor(plan, day, swaps: swapsOf(meals)))
            MealSlotTile(plan, day, slot, eaten: eaten.contains(slot.slot)),
          if (additions.isNotEmpty)
            ListTile(
              dense: true,
              leading: const Icon(Icons.add),
              title: const Text('From week 31, add'),
              subtitle: Text(additions.join('\n')),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.restaurant_menu),
              label: const Text('Macros and swaps'),
              onPressed: () => context.go('/food'),
            ),
          ),
        ]),
        _Section('Supplements', [
          for (final s in supplements) ...[
            CheckboxListTile(
              dense: true,
              value: taken.contains(s.id),
              onChanged: (v) => ref
                  .read(databaseProvider)
                  .putSupplement(
                    key,
                    s.id,
                    taken: v ?? false,
                    time: v == true
                        ? istTime(ref.read(clockProvider).now())
                        : null,
                  ),
              title: Text('${s.name} — ${s.dose}'),
              subtitle: Text(
                [timingOverride[s.id] ?? s.timing, s.note].nonNulls.join(' · '),
              ),
            ),
            if (s.stopIf.isNotEmpty) _StopCard(s),
          ],
        ]),
      ],
    );
  }
}

/// SPEC §14: "Stop and call doctor" is always one tap from Today.
class _DoctorCard extends ConsumerWidget {
  const _DoctorCard(this.due);
  final List<Supplement> due;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.errorContainer,
      child: ExpansionTile(
        leading: const Icon(Icons.health_and_safety),
        title: const Text('Stop and call doctor'),
        children: [
          const ListTile(
            dense: true,
            title: Text(
              'Chest pain, dizziness or unusual breathlessness during exercise: stop now.',
            ),
          ),
          for (final s in due.where((s) => s.stopIf.isNotEmpty)) _StopCard(s),
        ],
      ),
    );
  }
}

/// `stopIf` warning with the button that disables the supplement (SPEC §5.8).
class _StopCard extends ConsumerWidget {
  const _StopCard(this.s);
  final Supplement s;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    dense: true,
    leading: Icon(
      Icons.warning_amber,
      color: Theme.of(context).colorScheme.error,
    ),
    title: Text('${s.name}: stop if ${s.stopIf.join(', ')}'),
    trailing: TextButton(
      onPressed: () {
        ref.read(appSettingsProvider.notifier).toggleId(kDisabled, s.id, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${s.name} stopped. Call your doctor. Re-enable it in Settings.',
            ),
          ),
        );
      },
      child: const Text('Stop and call doctor'),
    ),
  );
}

/// A daily_log number with − / + buttons; each tap adds [step] in one statement.
class _Counter extends ConsumerWidget {
  const _Counter(
    this.date,
    this.icon,
    this.label,
    this.column,
    this.read,
    this.step, {
    this.subtitle,
  });
  final String date;
  final IconData icon;
  final String Function(num value) label;
  final GeneratedColumn<Object> Function(AppDatabase db) column;
  final num? Function(DailyLogData row) read;
  final num step;
  final String? subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final row = ref
        .watch(recentLogsProvider)
        .value
        ?.where((l) => l.date == date)
        .firstOrNull;
    final value = row == null ? 0 : read(row) ?? 0;
    final db = ref.read(databaseProvider);
    return ListTile(
      leading: Icon(icon),
      title: Text(label(value)),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Less',
            icon: const Icon(Icons.remove),
            onPressed: value <= 0
                ? null
                : () => db.addToDaily(date, column(db), -step),
          ),
          IconButton(
            tooltip: 'More',
            icon: const Icon(Icons.add),
            onPressed: () => db.addToDaily(date, column(db), step),
          ),
        ],
      ),
    );
  }
}

class _PartTile extends StatelessWidget {
  const _PartTile(this.part, {required this.deload});
  final SessionPart part;
  final bool deload;

  @override
  Widget build(BuildContext context) => switch (part) {
    WorkoutPart(:final workout, :final exercises, :final token) => Column(
      children: [
        ExpansionTile(
          leading: const Icon(Icons.fitness_center),
          title: Text(workout.name),
          subtitle: Text(
            [
              '${exercises.length} exercises',
              if (workout.rounds != null) '${workout.rounds} rounds',
              if (deload) 'deload: half sets, 90% load',
            ].join(' · '),
          ),
          children: [
            for (final p in exercises)
              ListTile(
                dense: true,
                leading: Consumer(
                  builder: (context, ref, _) => ExerciseThumb(
                    exercise: ref
                        .watch(contentProvider)
                        .value
                        ?.library
                        .exercises[p.exercise.id],
                    size: 40,
                  ),
                ),
                onTap: () => showExerciseGuide(context, p.exercise.id),
                title: Text(p.exercise.name),
                subtitle: Text(
                  [
                    '${p.sets} × ${p.exercise.repsText}',
                    if (p.exercise.rpe != null) 'RPE ${p.exercise.rpe}',
                    if (p.exercise.cue.isNotEmpty) p.exercise.cue,
                  ].join(' · '),
                ),
              ),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start workout'),
              onPressed: () => context.go('/today/workout/$token'),
            ),
          ),
        ),
      ],
    ),
    WalkPart(:final minutes) => ListTile(
      leading: const Icon(Icons.directions_walk),
      title: Text('$minutes-minute brisk walk'),
    ),
    ChecklistPart(:final title, :final items) when items.isEmpty => ListTile(
      leading: const Icon(Icons.self_improvement),
      title: Text(title),
    ),
    ChecklistPart(:final title, :final items) => ExpansionTile(
      leading: const Icon(Icons.checklist),
      title: Text(title),
      children: [for (final i in items) ListTile(dense: true, title: Text(i))],
    ),
    RunPart(:final run) => ListTile(
      leading: const Icon(Icons.directions_run),
      title: Text(run.description),
      subtitle: Text(
        [
          _runLabel[run.kind]!,
          if (run.minutes != null) '${run.minutes} min',
          if (run.orSport) 'or a sport',
        ].join(' · '),
      ),
      trailing: const Icon(Icons.timer),
      onTap: () => context.go(
        Uri(
          path: '/today/run',
          queryParameters: {
            'kind': run.kind.name,
            'set': run.description,
            if (run.orSport) 'sport': '1',
          },
        ).toString(),
      ),
    ),
    ActivityPart(:final label) => ListTile(
      leading: const Icon(Icons.sports_soccer),
      title: Text(label),
    ),
    UnknownPart(:final token) => ListTile(
      leading: const Icon(Icons.help_outline),
      title: Text(token),
    ),
  };
}

const _runLabel = {
  RunKind.runWalk: 'Run-walk',
  RunKind.easy: 'Easy run',
  RunKind.intervals: 'Intervals',
  RunKind.tempo: 'Tempo',
  RunKind.repeats: '1 km repeats',
  RunKind.long: 'Long run',
  RunKind.test: 'Test',
};

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(top: 12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          ...children,
        ],
      ),
    ),
  );
}

class _Banner extends StatelessWidget {
  const _Banner(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.secondaryContainer,
    margin: const EdgeInsets.only(top: 8),
    child: ListTile(leading: Icon(icon), title: Text(text)),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      EmptyState(icon: Icons.event, message: text);
}

/// Sleep + waking HR for today (SPEC §7); feeds the bad-day rule (§5.5).
class ReadinessCard extends ConsumerStatefulWidget {
  const ReadinessCard(this.date, {super.key, required this.light});
  final String date;
  final bool light;

  @override
  ConsumerState<ReadinessCard> createState() => _ReadinessState();
}

class _ReadinessState extends ConsumerState<ReadinessCard> {
  final _sleep = TextEditingController(), _hr = TextEditingController();
  bool _loaded = false;

  @override
  void dispose() {
    _sleep.dispose();
    _hr.dispose();
    super.dispose();
  }

  void _save() => ref
      .read(databaseProvider)
      .upsertDaily(
        widget.date,
        DailyLogCompanion(
          sleepH: Value(double.tryParse(_sleep.text)),
          wakingHr: Value(int.tryParse(_hr.text)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final row = ref
        .watch(recentLogsProvider)
        .value
        ?.where((l) => l.date == widget.date)
        .firstOrNull;
    if (!_loaded && ref.watch(recentLogsProvider).hasValue) {
      _loaded = true;
      _sleep.text = row?.sleepH?.toString() ?? '';
      _hr.text = row?.wakingHr?.toString() ?? '';
    }
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _sleep,
                    decoration: const InputDecoration(
                      labelText: 'Sleep last night (h)',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _hr,
                    decoration: const InputDecoration(labelText: 'Waking HR'),
                    keyboardType: TextInputType.number,
                  ),
                ),
                IconButton(
                  tooltip: 'Save readiness',
                  icon: const Icon(Icons.check),
                  onPressed: _save,
                ),
              ],
            ),
            if (widget.light)
              const ListTile(
                leading: Icon(Icons.hotel),
                title: Text(
                  'Light day: warm-up, first exercise and mobility only',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "Resume session (started 06:34)?" for a session left open (05 "Interruption and recovery").
class _ResumeCard extends ConsumerWidget {
  const _ResumeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(unfinishedSessionProvider).value;
    if (s == null) return const SizedBox.shrink();
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: const Icon(Icons.play_circle),
        title: Text(
          'Resume session (started ${DateFormat.Hm().format(s.startedAt)})?',
        ),
        trailing: FilledButton(
          onPressed: () => context.go('/today/workout/${s.workoutId}'),
          child: const Text('Resume'),
        ),
      ),
    );
  }
}
