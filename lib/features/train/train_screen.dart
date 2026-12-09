import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app.dart';
import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../data/database.dart';
import '../../data/timeline_queries.dart';
import '../../engine/plan_clock.dart';
import '../../engine/schedule_resolver.dart';
import '../../engine/week_summary.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';
import '../today/today_snapshot.dart' show movedSessionMinute;
import 'session_card.dart';
import 'train_providers.dart';
import 'week_strip.dart';

String _hm(int m) =>
    '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

/// Train tab root (04): week strip, selected day's card, this-week list, link tiles.
class TrainScreen extends ConsumerStatefulWidget {
  const TrainScreen({super.key});
  @override
  ConsumerState<TrainScreen> createState() => _TrainState();
}

class _TrainState extends ConsumerState<TrainScreen> {
  int? _selected; // null = today
  final _cardKey = GlobalKey();

  void _select(int i) {
    setState(() => _selected = i);
    final ctx = _cardKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: AppMotion.fast,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PlanBuilder(
      builder: (context, plan) => ref
          .watch(trainDataProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => EmptyState(
              icon: Icons.error_outline,
              message: 'Train could not be loaded\n\n$e',
            ),
            data: (data) => _body(context, plan, data),
          ),
    ),
  );

  Widget _body(BuildContext context, Plan plan, TrainData data) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final today = ref.watch(todayProvider);
    final pd = planDay(plan, today);
    final days = data.week.days;
    final todayIdx = days.indexWhere((d) => d.isToday);
    final sel = _selected ?? (todayIdx < 0 ? 0 : todayIdx);
    final d = days[sel];
    final key = dateKey(d.date);
    final settings = ref.watch(appSettingsProvider);
    final time = _hm(movedSessionMinute(settings, key) ?? 6 * 60 + 30);
    final parts = resolveSession(
      plan,
      planDay(plan, d.date),
      lightDay: d.badges.contains('Light day'),
    ).parts;
    final workout = parts.whereType<WorkoutPart>().firstOrNull;
    final run = parts.whereType<RunPart>().firstOrNull?.run;
    final done = data.sessions[key];

    void preview() => workout != null
        ? context.push(AppRoutes.trainWorkout(workout.token))
        : _detailsSheet(context, d, parts);
    void start() {
      if (workout != null) {
        return unawaited(context.push(AppRoutes.todayWorkout(workout.token)));
      }
      if (run != null) {
        return unawaited(
          context.push(
            AppRoutes.todayRun({
              'kind': run.kind.name,
              'set': run.description,
              if (run.orSport) 'sport': '1',
            }),
          ),
        );
      }
      context.push(AppRoutes.log());
    }

    final actions = cardActions(
      d,
      preview: preview,
      start: start,
      exercises: () => context.push(AppRoutes.exercises),
      summary: () => done != null
          ? context.push(AppRoutes.trainSummary(done.session.id))
          : context.push(AppRoutes.log(key)),
      logIt: () => context.push(AppRoutes.log(key)),
      yoga: () => _yogaSheet(context, key, parts),
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.screen,
        MediaQuery.paddingOf(context).top + AppSpace.s,
        AppSpace.screen,
        kNavClearance(context),
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Train',
                style: t.headlineSmall?.copyWith(color: c.ink),
              ),
            ),
            if (pd.status == PlanStatus.active)
              Flexible(
                child: Text(
                  'Week ${pd.week} · ${pd.phase?.name ?? ''}',
                  style: t.labelMedium?.copyWith(color: c.muted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.m),
        WeekStrip(week: data.week, selected: sel, onSelect: _select),
        const SizedBox(height: AppSpace.cardGap),
        KeyedSubtree(
          key: _cardKey,
          child: SessionCard(day: d, done: done, time: time, actions: actions),
        ),
        const SizedBox(height: AppSpace.s),
        const SectionLabel('This week'),
        ListCard(
          children: [
            for (var i = 0; i < 7; i++)
              _DayRow(days[i], i == sel, () => _select(i)),
          ],
        ),
        const SizedBox(height: AppSpace.cardGap),
        _tiles(context, data),
      ],
    );
  }

  Widget _tiles(BuildContext context, TrainData data) {
    final lib = ref.watch(contentProvider).value?.library.exercises.length;
    final run = data.lastRun;
    Widget tile(IconData icon, String label, String caption, String route) =>
        Expanded(child: _Tile(icon, label, caption, () => context.push(route)));
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tile(
            Icons.menu_book_rounded,
            'Exercises',
            lib == null ? '' : '$lib in library',
            AppRoutes.exercises,
          ),
          const SizedBox(width: AppSpace.s),
          tile(
            Icons.directions_run_rounded,
            'Run log',
            run == null ? 'From week 3' : 'Last: ${run.date}',
            AppRoutes.trainRun,
          ),
          const SizedBox(width: AppSpace.s),
          tile(
            Icons.calendar_month_rounded,
            'Plan',
            '52 weeks',
            AppRoutes.plan,
          ),
        ],
      ),
    );
  }

  void _detailsSheet(
    BuildContext context,
    DaySummary d,
    List<SessionPart> parts,
  ) => showModalBottomSheet<void>(
    context: context,
    builder: (_) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(AppSpace.l),
        children: [
          Text(d.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpace.s),
          Text(d.subtitle),
          for (final p in parts.whereType<ChecklistPart>())
            for (final i in p.items) Text('• $i'),
        ],
      ),
    ),
  );

  void _yogaSheet(BuildContext context, String key, List<SessionPart> parts) =>
      showModalBottomSheet<void>(
        context: context,
        builder: (sheet) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(AppSpace.l),
            children: [
              for (final p in parts.whereType<ChecklistPart>())
                for (final i in p.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.s),
                    child: Text(i),
                  ),
              AppButton(
                label: 'Done',
                variant: AppButtonVariant.primary,
                onPressed: () async {
                  await ref
                      .read(databaseProvider)
                      .markTimeline(key, 'session', TimelineMark.done);
                  ref.invalidate(trainDataProvider);
                  if (sheet.mounted) Navigator.pop(sheet);
                },
              ),
            ],
          ),
        ),
      );
}

class _DayRow extends StatelessWidget {
  const _DayRow(this.d, this.selected, this.onTap);
  final DaySummary d;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '${dayLabel(d)}, ${d.title}, ${statusLabel(d.status)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          color: selected ? c.surface2 : null,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.l,
            vertical: AppSpace.s,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                child: d.status == DayStatus.rest
                    ? null
                    : StatusDot(d.status, size: 22),
              ),
              const SizedBox(width: AppSpace.s),
              SizedBox(
                width: 34,
                child: Text(
                  d.weekday,
                  style: t.bodyMedium?.copyWith(color: c.muted),
                ),
              ),
              CategorySwatch(
                d.isRest ? SwatchCategory.habits : SwatchCategory.training,
              ),
              const SizedBox(width: AppSpace.s),
              Expanded(
                child: Text(
                  d.title,
                  style: t.bodyLarge?.copyWith(color: c.ink),
                ),
              ),
              if (d.isToday)
                Text(
                  'today',
                  style: t.labelMedium?.copyWith(
                    color: c.brand,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.label, this.caption, this.onTap);
  final IconData icon;
  final String label, caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.m,
            vertical: AppSpace.s10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: c.brand, size: 24),
              Text(
                label,
                style: t.labelLarge?.copyWith(
                  color: c.ink,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(caption, style: t.labelSmall?.copyWith(color: c.muted)),
            ],
          ),
        ),
      ),
    );
  }
}
