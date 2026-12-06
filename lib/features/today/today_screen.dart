import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../engine/nutrition.dart';
import '../../engine/plan_clock.dart';
import '../../engine/running.dart';
import '../../engine/schedule_resolver.dart';
import '../../engine/smoking.dart';
import '../../engine/supplements.dart';
import '../../plan/plan.dart';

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
        return _Message('Plan starts ${DateFormat('d MMMM').format(plan.startDate)}');
      case PlanStatus.complete:
        return const _Message('Plan complete — import the next plan');
      case PlanStatus.active:
    }

    final phase = day.phase!;
    final lightDay = ref.watch(lightDayProvider);
    final session = resolveSession(plan, day, lightDay: lightDay);
    final kcal = kcalTarget(plan, day.week);
    final protein = nutritionTargetFor(plan, day.week).proteinG;
    final supplements = supplementsDue(
      plan,
      day.week,
      conditionsMet: ref.watch(supplementConditionsProvider),
      disabled: ref.watch(disabledSupplementsProvider),
    );
    final additions = week31Additions(plan, day.week);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text(DateFormat('EEEE d MMMM yyyy').format(date), style: text.titleMedium),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 4, children: [
          Chip(label: Text('Week ${day.week}')),
          Chip(label: Text('Phase ${phase.id} · ${phase.name} · wk ${day.phaseWeek}')),
          if (day.isDeload)
            Chip(
              label: const Text('Deload'),
              backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
            ),
        ]),
        if (day.isCheckInDay) const _Banner(Icons.fact_check, 'Check-in due today'),
        if (day.isPhotoDay)
          const _Banner(Icons.photo_camera, 'Photo analysis due — paste the PHOTO_SUMMARY line at check-in'),
        _DoctorCard(supplements),
        _Readiness(dateKey(date), light: lightDay),
        _Section('Session', [
          if (session.phase3)
            _Banner(Icons.bolt, 'Phase 3 changes:\n${plan.phase3Changes.map((c) => '• $c').join('\n')}'),
          for (final part in session.parts) _PartTile(part, deload: day.isDeload),
        ]),
        _Section('Targets', [
          ListTile(
            leading: const Icon(Icons.local_fire_department),
            title: Text(kcal.talkToDoctor ? 'Talk to your doctor' : '${kcal.kcal} kcal'),
            subtitle: Text('Protein $protein g${kcal.maintenance ? ' · maintenance week' : ''}'),
          ),
          ListTile(
            leading: const Icon(Icons.directions_walk),
            title: Text('${NumberFormat.decimalPattern().format(stepsTarget(plan, day.week))} steps'),
          ),
          ListTile(
            leading: const Icon(Icons.water_drop),
            title: Text('${plan.dailyTargets.waterL} L water'),
            subtitle: Text('+${plan.dailyTargets.waterExtraPerTrainingHourL} L per training hour'),
          ),
          ListTile(
            leading: const Icon(Icons.smoke_free),
            title: Text('Cigarettes: at most ${cigaretteTarget(plan, day.week)}'),
            subtitle: Text('Quitline ${plan.smoking.quitline}'),
          ),
        ]),
        _Section('Meals', [
          for (final slot in menuFor(plan, day))
            ListTile(
              dense: true,
              leading: Text(slot.time),
              title: Text(slot.items.isEmpty
                  ? '300 ml water'
                  : slot.items.map((i) => i.count > 1 ? '${i.count}× ${i.food.name}' : i.food.name).join('\n')),
            ),
          if (additions.isNotEmpty)
            ListTile(
              dense: true,
              leading: const Icon(Icons.add),
              title: const Text('From week 31, add'),
              subtitle: Text(additions.join('\n')),
            ),
        ]),
        _Section('Supplements', [
          for (final s in supplements)
            ListTile(
              dense: true,
              title: Text('${s.name} — ${s.dose}'),
              subtitle: Text([timingOverride[s.id] ?? s.timing, s.note].nonNulls.join(' · ')),
            ),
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
          const ListTile(dense: true, title: Text('Chest pain, dizziness or unusual breathlessness during exercise: stop now.')),
          for (final s in due.where((s) => s.stopIf.isNotEmpty))
            ListTile(
              dense: true,
              title: Text('${s.name}: ${s.stopIf.join(', ')}'),
              trailing: TextButton(
                onPressed: () => ref.read(appSettingsProvider.notifier).toggleId(kDisabled, s.id, true),
                child: const Text('Stop it'),
              ),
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
        WorkoutPart(:final workout, :final exercises, :final token) => Column(children: [
          ExpansionTile(
            leading: const Icon(Icons.fitness_center),
            title: Text(workout.name),
            subtitle: Text([
              '${exercises.length} exercises',
              if (workout.rounds != null) '${workout.rounds} rounds',
              if (deload) 'deload: half sets, 90% load',
            ].join(' · ')),
            children: [
              for (final p in exercises)
                ListTile(
                  dense: true,
                  title: Text(p.exercise.name),
                  subtitle: Text([
                    '${p.sets} × ${p.exercise.repsText}',
                    if (p.exercise.rpe != null) 'RPE ${p.exercise.rpe}',
                    if (p.exercise.cue.isNotEmpty) p.exercise.cue,
                  ].join(' · ')),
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
        ]),
        WalkPart(:final minutes) =>
          ListTile(leading: const Icon(Icons.directions_walk), title: Text('$minutes-minute brisk walk')),
        ChecklistPart(:final title, :final items) when items.isEmpty =>
          ListTile(leading: const Icon(Icons.self_improvement), title: Text(title)),
        ChecklistPart(:final title, :final items) => ExpansionTile(
            leading: const Icon(Icons.checklist),
            title: Text(title),
            children: [for (final i in items) ListTile(dense: true, title: Text(i))],
          ),
        RunPart(:final run) => ListTile(
            leading: const Icon(Icons.directions_run),
            title: Text(run.description),
            subtitle: Text([
              _runLabel[run.kind]!,
              if (run.minutes != null) '${run.minutes} min',
              if (run.orSport) 'or a sport',
            ].join(' · ')),
          ),
        ActivityPart(:final label) => ListTile(leading: const Icon(Icons.sports_soccer), title: Text(label)),
        UnknownPart(:final token) => ListTile(leading: const Icon(Icons.help_outline), title: Text(token)),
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
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(title, style: Theme.of(context).textTheme.titleMedium),
            ),
            ...children,
          ]),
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
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(text, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
        ),
      );
}

/// Sleep + waking HR for today (SPEC §7); feeds the bad-day rule (§5.5).
class _Readiness extends ConsumerStatefulWidget {
  const _Readiness(this.date, {required this.light});
  final String date;
  final bool light;

  @override
  ConsumerState<_Readiness> createState() => _ReadinessState();
}

class _ReadinessState extends ConsumerState<_Readiness> {
  final _sleep = TextEditingController(), _hr = TextEditingController();
  bool _loaded = false;

  @override
  void dispose() {
    _sleep.dispose();
    _hr.dispose();
    super.dispose();
  }

  void _save() => ref.read(databaseProvider).upsertDaily(
        widget.date,
        DailyLogCompanion(
          sleepH: Value(double.tryParse(_sleep.text)),
          wakingHr: Value(int.tryParse(_hr.text)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final row = ref.watch(recentLogsProvider).value?.where((l) => l.date == widget.date).firstOrNull;
    if (!_loaded && ref.watch(recentLogsProvider).hasValue) {
      _loaded = true;
      _sleep.text = row?.sleepH?.toString() ?? '';
      _hr.text = row?.wakingHr?.toString() ?? '';
    }
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: TextField(
                controller: _sleep,
                decoration: const InputDecoration(labelText: 'Sleep last night (h)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
            IconButton(tooltip: 'Save readiness', icon: const Icon(Icons.check), onPressed: _save),
          ]),
          if (widget.light)
            const ListTile(
              leading: Icon(Icons.hotel),
              title: Text('Light day: warm-up, first exercise and mobility only'),
            ),
        ]),
      ),
    );
  }
}
