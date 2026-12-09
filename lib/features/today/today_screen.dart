import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../engine/day_timeline.dart';
import '../../engine/nutrition.dart';
import '../../engine/plan_clock.dart';
import '../../engine/running.dart';
import '../../engine/schedule_resolver.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';
import '../exercise/exercise_guide.dart';
import '../exercise/exercise_library_screen.dart';
import '../progress/weekly_summary_card.dart';
import '../shopping/shopping_topup_card.dart';
import 'smoking_card.dart';
import 'today_next_up.dart';
import 'today_providers.dart';
import 'today_snapshot.dart';
import 'today_stats.dart';
import 'today_timeline.dart';

export 'today_providers.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Transparent app bar over the content; glass once scrolled (02 Layout 1).
  @override
  Widget build(BuildContext context) => Scaffold(
    extendBodyBehindAppBar: true,
    appBar: GlassAppBar(controller: _scroll, title: const _Title()),
    body: PlanBuilder(builder: (context, plan) => _Today(plan, _scroll)),
  );
}

/// Day name (caps, muted) over the date (02 Layout 1).
class _Title extends ConsumerWidget {
  const _Title();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayProvider);
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          DateFormat('EEEE').format(date).toUpperCase(),
          style: t.labelSmall?.copyWith(color: AppColors.of(context).muted),
        ),
        Text(
          DateFormat('d MMM').format(date),
          style: t.headlineSmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _Today extends ConsumerWidget {
  const _Today(this.plan, this.controller);
  final Plan plan;
  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayProvider);
    final t = resolveToday(
      plan,
      date,
      ref.watch(todayRowsProvider) ?? const TodayRows(),
    );
    final day = t.day;
    final active = day.status == PlanStatus.active;
    final snap = ref.watch(todaySnapshotProvider);
    final additions = active ? week31Additions(plan, day.week) : const [];
    final pad = MediaQuery.paddingOf(context);
    const gap = SizedBox(height: AppSpace.cardGap);

    // Not lazy: a short page, and every row stays built for scroll-to and tests.
    return SingleChildScrollView(
      controller: controller,
      padding: EdgeInsets.fromLTRB(
        AppSpace.screen,
        pad.top + AppSpace.s,
        AppSpace.screen,
        pad.bottom + AppSpace.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _Badges(plan, t)),
              TextButton.icon(
                icon: const Icon(Icons.edit_note),
                label: const Text('Daily log'),
                onPressed: () => context.go('/more/log'),
              ),
            ],
          ),
          gap,
          switch (snap) {
            AsyncData(:final value) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TodayStats(plan, t, value),
                gap,
                TodayNextUp(plan, t, value.nextUp),
                gap,
                DayProgressBar(
                  done: value.timeline
                      .where((i) => i.status == TimelineStatus.done)
                      .length,
                  total: value.timeline.length,
                ),
                gap,
                TodayTimeline(plan, t, value.timeline, value.nextUp.item?.key),
                if (additions.isNotEmpty)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.add),
                    title: const Text('From week 31, add'),
                    subtitle: Text(additions.join('\n')),
                  ),
              ],
            ),
            AsyncError(:final error) => ListTile(
              leading: const Icon(Icons.error_outline),
              title: const Text('Timeline unavailable'),
              subtitle: Text('$error'),
            ),
            _ => const SizedBox.shrink(),
          },
          if (active && day.isPhotoDay)
            const _Banner(
              Icons.photo_camera,
              'Photo analysis due — paste the PHOTO_SUMMARY line at check-in',
            ),
          const _ResumeCard(),
          const WeeklySummaryTodayCard(),
          if (active) ...[
            gap,
            _HabitsRow(plan, day.week, date),
            const ShoppingTopUpCard(),
            _Section('Session', [
              if (t.session.phase3)
                _Banner(
                  Icons.bolt,
                  'Phase 3 changes:\n${plan.phase3Changes.map((c) => '• $c').join('\n')}',
                ),
              for (final part in t.session.parts)
                _PartTile(part, deload: day.isDeload),
            ]),
            _DoctorCard(t.supplements),
          ],
        ],
      ),
    );
  }
}

/// Week, phase and the Deload / Light day / Maintenance badges (01 Badges, 02 Layout 1).
class _Badges extends ConsumerWidget {
  const _Badges(this.plan, this.t);
  final Plan plan;
  final TodayDay t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = t.day;
    final sleep = ref
        .watch(recentLogsProvider)
        .value
        ?.where((l) => l.date == dateKey(day.date))
        .firstOrNull
        ?.sleepH;
    return Wrap(
      spacing: AppSpace.s,
      runSpacing: AppSpace.xs,
      children: switch (day.status) {
        PlanStatus.beforeStart => [
          StatusBadge(
            'Plan starts ${DateFormat('d MMMM').format(plan.startDate)}',
          ),
        ],
        PlanStatus.complete => [
          const StatusBadge('Plan complete — import the next plan'),
        ],
        PlanStatus.active => [
          StatusBadge('Week ${day.week}'),
          StatusBadge(day.phase!.name),
          if (day.isDeload) const StatusBadge('Deload', kind: BadgeKind.deload),
          if (t.light)
            Tooltip(
              message: sleep != null && sleep < 6
                  ? 'Under 6 h sleep: warm-up, first exercise and mobility only'
                  : 'Waking HR 10+ above your average: warm-up, first exercise and mobility only',
              triggerMode: TooltipTriggerMode.tap,
              child: const StatusBadge('Light day', kind: BadgeKind.light),
            ),
          if (kcalTarget(plan, day.week).maintenance)
            const StatusBadge('Maintenance week', kind: BadgeKind.maintenance),
        ],
      },
    );
  }
}

/// Habits compact row (02 Layout 7): cigarette count vs limit and the + button.
class _HabitsRow extends StatelessWidget {
  const _HabitsRow(this.plan, this.week, this.today);
  final Plan plan;
  final int week;
  final DateTime today;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: AppSpace.s),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
          child: Row(
            children: [
              const CategorySwatch(SwatchCategory.habits),
              const SizedBox(width: AppSpace.s),
              Text('HABITS', style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ),
        SmokingCard(plan, week, today: today),
      ],
    ),
  );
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
      onPressed: () => _stopSupplement(context, ref, s),
      child: const Text('Stop and call doctor'),
    ),
  );
}

void _stopSupplement(BuildContext context, WidgetRef ref, Supplement s) {
  ref.read(appSettingsProvider.notifier).toggleId(kDisabled, s.id, true);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        '${s.name} stopped. Call your doctor. Re-enable it in Settings.',
      ),
    ),
  );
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

/// Waking HR for today (SPEC §7); with SleepFields' hours it feeds the bad-day rule (§5.5).
class ReadinessCard extends ConsumerStatefulWidget {
  const ReadinessCard(this.date, {super.key, required this.light});
  final String date;
  final bool light;

  @override
  ConsumerState<ReadinessCard> createState() => _ReadinessState();
}

class _ReadinessState extends ConsumerState<ReadinessCard> {
  final _hr = TextEditingController();
  bool _loaded = false;

  @override
  void dispose() {
    _hr.dispose();
    super.dispose();
  }

  void _save() => ref
      .read(databaseProvider)
      .upsertDaily(
        widget.date,
        DailyLogCompanion(wakingHr: Value(int.tryParse(_hr.text))),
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
