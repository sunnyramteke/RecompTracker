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
import '../../data/timeline_queries.dart';
import '../../engine/day_timeline.dart';
import '../../engine/next_up.dart';
import '../../engine/nutrition.dart';
import '../../engine/plan_clock.dart';
import '../../engine/running.dart';
import '../../engine/schedule_resolver.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';
import '../exercise/exercise_guide.dart';
import '../exercise/exercise_library_screen.dart';
import '../habits/sleep_fields.dart';
import '../habits/water_row.dart';
import '../meals/meals_screen.dart';
import '../progress/weekly_summary_card.dart';
import '../shopping/shopping_providers.dart';
import '../shopping/shopping_topup_card.dart';
import 'smoking_card.dart';
import 'today_snapshot.dart';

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

/// Engine hook (US-42). Widget tests override it so they don't depend on the engine.
final dayEngineProvider = Provider<DayEngine>((ref) => runDayEngine);

typedef TodayLogs = ({
  List<TimelineLogData> marks,
  bool sessionDone,
  bool checkInDone,
});

/// Timeline marks, finished session and check-in for a date. One-shot reads, not
/// drift streams: re-read every minute, when a session starts or ends, and after
/// every Today write to `timeline_log` (those writers invalidate it).
final todayLogsProvider = FutureProvider.autoDispose.family<TodayLogs, String>((
  ref,
  date,
) async {
  ref.watch(nowProvider);
  ref.watch(unfinishedSessionProvider);
  final db = ref.watch(databaseProvider);
  return (
    marks: await db.timelineFor(date),
    sessionDone: await sessionDoneOn(db, date),
    checkInDone: await checkInDoneOn(db, date),
  );
});

/// Today's rows from the live providers; null while any of them is loading.
final todayRowsProvider = Provider.autoDispose<TodayRows?>((ref) {
  final date = ref.watch(todayProvider);
  final key = dateKey(date);
  final settings = ref.watch(appSettingsProvider);
  final recent = ref.watch(recentLogsProvider).value;
  final meals = ref.watch(mealLogsProvider(key)).value;
  final logs = ref.watch(todayLogsProvider(key)).value;
  if (recent == null || meals == null || logs == null) return null;
  final shopType = shoppingDayToday(settings, date);
  return TodayRows(
    settings: settings,
    recent: recent,
    meals: meals,
    marks: logs.marks,
    sessionDone: logs.sessionDone,
    checkInDone: logs.checkInDone,
    stepOffset: ref.watch(stepOffsetProvider),
    shoppingDue:
        shopType != null &&
        shoppingDueFrom(
          ref.watch(storedShoppingListProvider(shopType)).value,
          date,
        ),
  );
});

/// Today's snapshot through the same [buildTodaySnapshot] as the home widget,
/// rebuilt on every log change and every minute ([nowProvider]).
final todaySnapshotProvider = Provider.autoDispose<AsyncValue<TodaySnapshot>>((
  ref,
) {
  final plan = ref.watch(planProvider).value;
  final rows = ref.watch(todayRowsProvider);
  if (plan == null || rows == null) return const AsyncLoading();
  try {
    return AsyncData(
      buildTodaySnapshot(
        plan,
        ref.watch(todayProvider),
        ref.watch(nowProvider),
        rows,
        engine: ref.watch(dayEngineProvider),
      ),
    );
  } catch (e, st) {
    // The rest of Today (doctor card, logs) must still render.
    return AsyncError(e, st);
  }
});

String _hm(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

class _Today extends ConsumerWidget {
  const _Today(this.plan);
  final Plan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayProvider);
    final key = dateKey(date);
    final t = resolveToday(
      plan,
      date,
      ref.watch(todayRowsProvider) ?? const TodayRows(),
    );
    final day = t.day;
    final active = day.status == PlanStatus.active;
    final snap = ref.watch(todaySnapshotProvider);
    final additions = active ? week31Additions(plan, day.week) : const [];

    // Not lazy: a short page, and every row stays built for scroll-to and tests.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(plan, t),
          if (active && day.isCheckInDay)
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
          if (active && day.isPhotoDay)
            const _Banner(
              Icons.photo_camera,
              'Photo analysis due — paste the PHOTO_SUMMARY line at check-in',
            ),
          const _ResumeCard(),
          const WeeklySummaryTodayCard(),
          switch (snap) {
            AsyncData(:final value) => Column(
              children: [
                _Rings(plan, t, value),
                _NextUp(plan, t, value.nextUp),
                _Section('Timeline', [
                  for (final status in [
                    [TimelineStatus.done, TimelineStatus.skipped],
                    [TimelineStatus.current],
                    [TimelineStatus.upcoming],
                  ])
                    for (final item in value.timeline)
                      if (status.contains(item.status))
                        _TimelineRow(plan, t, item),
                  if (additions.isNotEmpty)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.add),
                      title: const Text('From week 31, add'),
                      subtitle: Text(additions.join('\n')),
                    ),
                ]),
              ],
            ),
            AsyncError(:final error) => ListTile(
              leading: const Icon(Icons.error_outline),
              title: const Text('Timeline unavailable'),
              subtitle: Text('$error'),
            ),
            _ => const SizedBox.shrink(),
          },
          if (active)
            _Section('Session', [
              if (t.session.phase3)
                _Banner(
                  Icons.bolt,
                  'Phase 3 changes:\n${plan.phase3Changes.map((c) => '• $c').join('\n')}',
                ),
              for (final part in t.session.parts)
                _PartTile(part, deload: day.isDeload),
            ]),
          if (active) ...[
            _Section('Habits', [SmokingCard(plan, day.week, today: date)]),
            const ShoppingTopUpCard(),
            _DoctorCard(t.supplements),
            ReadinessCard(key, light: t.light),
            SleepFields(key),
          ],
        ],
      ),
    );
  }
}

/// Date, week, phase and the Deload / Light day / Maintenance week badges (04 Header).
class _Header extends ConsumerWidget {
  const _Header(this.plan, this.t);
  final Plan plan;
  final TodayDay t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = t.day;
    final accents = context.accents;
    final sleep = ref
        .watch(recentLogsProvider)
        .value
        ?.where((l) => l.date == dateKey(day.date))
        .firstOrNull
        ?.sleepH;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _dateFmt.format(day.date),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton.icon(
              icon: const Icon(Icons.edit_note),
              label: const Text('Daily log'),
              onPressed: () => context.go('/more/log'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: switch (day.status) {
            PlanStatus.beforeStart => [
              BadgeChip(
                'Plan starts ${DateFormat('d MMMM').format(plan.startDate)}',
              ),
            ],
            PlanStatus.complete => [
              const BadgeChip('Plan complete — import the next plan'),
            ],
            PlanStatus.active => [
              BadgeChip('Week ${day.week}'),
              BadgeChip(
                'Phase ${day.phase!.id} · ${day.phase!.name} · wk ${day.phaseWeek}',
              ),
              if (day.isDeload) BadgeChip('Deload', color: accents.warning),
              if (t.light)
                Tooltip(
                  message: sleep != null && sleep < 6
                      ? 'Under 6 h sleep: warm-up, first exercise and mobility only'
                      : 'Waking HR 10+ above your average: warm-up, first exercise and mobility only',
                  triggerMode: TooltipTriggerMode.tap,
                  child: BadgeChip('Light day', color: accents.warning),
                ),
              if (kcalTarget(plan, day.week).maintenance)
                BadgeChip('Maintenance week', color: accents.food),
            ],
          },
        ),
      ],
    );
  }
}

/// Protein, steps and water rings; a tap opens the quick-add sheet (04 Rings).
class _Rings extends ConsumerWidget {
  const _Rings(this.plan, this.t, this.s);
  final Plan plan;
  final TodayDay t;
  final TodaySnapshot s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = dateKey(t.day.date);
    final kcal = kcalTarget(
      plan,
      t.targetWeek,
      kcalOffset: ref.watch(kcalOffsetProvider),
    );
    String k(double v) => v >= 1000
        ? '${(v / 1000).toStringAsFixed(1).replaceFirst('.0', '')}k'
        : '${v.round()}';
    String l(double v) =>
        v.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');

    Widget ring(RingValue r, String value, String label, Widget sheet) =>
        InkWell(
          borderRadius: BorderRadius.circular(48),
          onTap: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: sheet,
              ),
            ),
          ),
          child: RingStat(
            progress: r.target <= 0 ? 1 : r.value / r.target,
            value: value,
            label: label,
            color: r.met ? context.accents.success : null,
            size: 88,
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ring(
                s.protein,
                '${s.protein.value.round()}/${s.protein.target.round()}',
                'Protein g',
                _ProteinSheet(plan, t.day),
              ),
              ring(
                s.steps,
                '${k(s.steps.value)}/${k(s.steps.target)}',
                'Steps',
                _Counter(
                  key,
                  Icons.directions_walk,
                  (v) =>
                      '${_numFmt.format(v)} of ${_numFmt.format(s.steps.target)} steps',
                  (db) => db.dailyLog.steps,
                  (r) => r.steps,
                  1000,
                ),
              ),
              ring(
                s.water,
                '${l(s.water.value)}/${l(s.water.target)}',
                'Water L',
                Consumer(
                  builder: (_, ref, _) => WaterRow(
                    plan,
                    t.day,
                    key,
                    swaps: swapsOf(
                      ref.watch(mealLogsProvider(key)).value ?? const [],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Text(
            kcal.talkToDoctor
                ? 'Talk to your doctor'
                : '${kcal.kcal} kcal${kcal.maintenance ? ' · maintenance week' : ''}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Protein detail: the day's meals with their ticks, and a link to macros and swaps.
class _ProteinSheet extends ConsumerWidget {
  const _ProteinSheet(this.plan, this.day);
  final Plan plan;
  final PlanDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meals =
        ref.watch(mealLogsProvider(dateKey(day.date))).value ?? const [];
    final eaten = eatenOf(meals);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final slot in menuFor(plan, day, swaps: swapsOf(meals)))
          MealSlotTile(plan, day, slot, eaten: eaten.contains(slot.slot)),
        TextButton.icon(
          icon: const Icon(Icons.restaurant_menu),
          label: const Text('Macros and swaps'),
          onPressed: () {
            Navigator.pop(context);
            context.go('/food');
          },
        ),
      ],
    );
  }
}

/// Opens the session: the player, the run screen, or the checklist (rest day yoga).
void _openSession(BuildContext context, WidgetRef ref, TodayDay t) {
  final parts = t.session.parts;
  final workout = parts.whereType<WorkoutPart>().firstOrNull;
  final run = parts.whereType<RunPart>().firstOrNull?.run;
  if (workout != null) return context.go('/today/workout/${workout.token}');
  if (run != null) {
    return context.go(
      Uri(
        path: '/today/run',
        queryParameters: {
          'kind': run.kind.name,
          'set': run.description,
          if (run.orSport) 'sport': '1',
        },
      ).toString(),
    );
  }
  _checklist(context, ref, t, 'session', [
    for (final p in parts.whereType<ChecklistPart>()) ...p.items,
  ]);
}

/// A checklist sheet (yoga, mobility); "Done" ticks the timeline row.
void _checklist(
  BuildContext context,
  WidgetRef ref,
  TodayDay t,
  String itemKey,
  List<String> items,
) => showModalBottomSheet<void>(
  context: context,
  builder: (sheet) => SafeArea(
    child: ListView(
      shrinkWrap: true,
      children: [
        for (final i in items)
          ListTile(
            leading: const Icon(Icons.check_box_outline_blank),
            title: Text(i),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: () {
                _mark(ref, dateKey(t.day.date), itemKey, TimelineMark.done);
                Navigator.pop(sheet);
              },
              child: const Text('Done'),
            ),
          ),
        ),
      ],
    ),
  ),
);

/// Writes (or with a null [mark], clears) a timeline mark and re-reads Today's logs.
Future<void> _mark(
  WidgetRef ref,
  String date,
  String itemKey,
  TimelineMark? mark, {
  String? reason,
  DateTime? snoozeUntil,
}) async {
  final db = ref.read(databaseProvider);
  await (mark == null
      ? db.clearTimeline(date, itemKey)
      : db.markTimeline(
          date,
          itemKey,
          mark,
          reason: reason,
          snoozeUntil: snoozeUntil,
        ));
  ref.invalidate(todayLogsProvider(date));
}

bool _restDay(TodaySession s) =>
    !s.parts.any((p) => p is WorkoutPart || p is RunPart || p is ActivityPart);

/// The row title; on a rest day the session row reads "Rest + 30-min yoga" (04 Edge cases).
String _title(TimelineItem item, TodayDay t) =>
    item.kind == TimelineKind.session &&
        _restDay(t.session) &&
        t.session.token.contains('YOGA')
    ? 'Rest + 30-min yoga'
    : item.title;

/// Swipe right / Next Up action: a meal is marked eaten, an empty slot adds
/// 300 ml water, anything else is ticked in `timeline_log`. Returns the undo.
Future<Future<void> Function()> _markDone(
  WidgetRef ref,
  Plan plan,
  TodayDay t,
  TimelineItem item,
) async {
  final db = ref.read(databaseProvider);
  final key = dateKey(t.day.date);
  final slot = item.mealSlot;
  if (item.kind == TimelineKind.meal && slot != null) {
    await saveMeal(ref, plan, t.day, slot, eaten: true);
    return () => saveMeal(ref, plan, t.day, slot, eaten: false);
  }
  if (item.kind == TimelineKind.water) {
    await db.addToDaily(key, db.dailyLog.waterL, 0.3);
  }
  await _mark(ref, key, item.key, TimelineMark.done);
  return () async {
    await _mark(ref, key, item.key, null);
    if (item.kind == TimelineKind.water) {
      await db.addToDaily(key, db.dailyLog.waterL, -0.3);
    }
  };
}

Future<void> _doneWithUndo(
  BuildContext context,
  WidgetRef ref,
  Plan plan,
  TodayDay t,
  TimelineItem item,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final undo = await _markDone(ref, plan, t, item);
  messenger.showSnackBar(
    SnackBar(
      content: Text('${_title(item, t)}: done'),
      action: SnackBarAction(label: 'Undo', onPressed: undo),
    ),
  );
}

/// The one thing to do now (04 Next Up). The engine picks it; this maps it to an action.
class _NextUp extends ConsumerWidget {
  const _NextUp(this.plan, this.t, this.next);
  final Plan plan;
  final TodayDay t;
  final NextUp next;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = next.item;
    if (next.kind == NextUpKind.none) return const SizedBox.shrink();
    if (next.kind == NextUpKind.stop && next.stop != null) {
      final s = next.stop!;
      return LegacyStopCard(
        detail: '${s.name}: stop if ${s.stopIf.join(', ')}',
        action: TextButton(
          onPressed: () => _stopSupplement(context, ref, s),
          child: const Text('Stop and call doctor'),
        ),
      );
    }
    final (label, action) = switch (next.kind) {
      NextUpKind.weighIn => ('Log', () => context.go('/more/log')),
      NextUpKind.session => ('Start', () => _openSession(context, ref, t)),
      NextUpKind.checkIn => ('Start', () => context.go('/more/checkin')),
      NextUpKind.shopping => ('Open', () => context.go('/food/shopping')),
      _ when item?.kind == TimelineKind.session => (
        'Start',
        () => _openSession(context, ref, t),
      ),
      _ when item != null => (
        item.kind == TimelineKind.meal ? 'Mark eaten' : 'Done',
        () => _doneWithUndo(context, ref, plan, t, item),
      ),
      _ => ('Open', () {}),
    };
    final minute = next.minute ?? item?.minute;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: LegacyNextUpCard(
        title: next.title.isNotEmpty
            ? next.title
            : item == null
            ? ''
            : _title(item, t),
        subtitle: item?.subtitle,
        time: minute == null ? null : _hm(minute),
        actionLabel: label,
        onAction: action,
      ),
    );
  }
}

/// One timeline row: tap → detail, swipe right → done, swipe left → Skip / Snooze.
class _TimelineRow extends ConsumerWidget {
  const _TimelineRow(this.plan, this.t, this.item);
  final Plan plan;
  final TodayDay t;
  final TimelineItem item;

  void _open(BuildContext context, WidgetRef ref) => switch (item.kind) {
    TimelineKind.meal || TimelineKind.water when item.mealSlot != null =>
      context.go('/food/meal/${item.mealSlot}'),
    TimelineKind.session => _openSession(context, ref, t),
    TimelineKind.weighIn => context.go('/more/log'),
    TimelineKind.mobility => _checklist(
      context,
      ref,
      t,
      item.key,
      plan.dailyMobility,
    ),
    _ => null,
  };

  Future<bool> _swipe(
    BuildContext context,
    WidgetRef ref,
    DismissDirection dir,
  ) async {
    final key = dateKey(t.day.date);
    if (dir == DismissDirection.startToEnd) {
      await _doneWithUndo(context, ref, plan, t, item);
      return false;
    }
    final choice = await showModalBottomSheet<(bool, String?)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _SkipSheet(),
    );
    if (choice == null) return false;
    final (skip, reason) = choice;
    await _mark(
      ref,
      key,
      item.key,
      skip ? TimelineMark.skipped : TimelineMark.snoozed,
      reason: reason,
      snoozeUntil: skip
          ? null
          : ref.read(clockProvider).now().add(const Duration(minutes: 30)),
    );
    return false; // the row stays; its status comes back from the stream
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accents = context.accents;
    final scheme = Theme.of(context).colorScheme;
    final key = dateKey(t.day.date);
    final taken = {
      for (final l in ref.watch(supplementLogsProvider(key)).value ?? const [])
        if (l.taken) l.supplementId,
    };
    final finished =
        item.status == TimelineStatus.done ||
        item.status == TimelineStatus.skipped;
    final (icon, color) = switch (item.status) {
      TimelineStatus.done => (Icons.check_circle, accents.success),
      TimelineStatus.skipped => (Icons.remove_circle_outline, scheme.outline),
      TimelineStatus.current => (Icons.radio_button_checked, scheme.primary),
      TimelineStatus.upcoming => (Icons.radio_button_unchecked, scheme.outline),
    };
    final notes = [
      ?item.subtitle,
      if (item.status == TimelineStatus.skipped)
        'Skipped${item.skipReason == null ? '' : ': ${item.skipReason}'}',
      if (item.snoozeUntil != null && !finished)
        'Snoozed until ${istTime(item.snoozeUntil!)}',
    ];
    return Dismissible(
      key: ValueKey('timeline-${item.key}'),
      confirmDismiss: (dir) => _swipe(context, ref, dir),
      background: Container(
        color: accents.success,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: const Icon(Icons.check, color: Colors.white),
      ),
      secondaryBackground: Container(
        color: accents.warning,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: const Icon(Icons.snooze, color: Colors.white),
      ),
      child: Opacity(
        opacity: finished ? 0.6 : 1,
        child: ListTile(
          selected: item.status == TimelineStatus.current,
          leading: Icon(icon, color: color),
          title: Text('${_hm(item.minute)}  ${_title(item, t)}'),
          subtitle: notes.isEmpty && item.supplements.isEmpty
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (notes.isNotEmpty) Text(notes.join(' · ')),
                    if (item.supplements.isNotEmpty)
                      Wrap(
                        spacing: 4,
                        children: [
                          for (final s in item.supplements)
                            FilterChip(
                              label: Text(s.name),
                              tooltip: '${s.name} — ${s.dose}',
                              selected: taken.contains(s.id),
                              onSelected: (v) => ref
                                  .read(databaseProvider)
                                  .putSupplement(
                                    key,
                                    s.id,
                                    taken: v,
                                    time: v
                                        ? istTime(ref.read(clockProvider).now())
                                        : null,
                                  ),
                            ),
                        ],
                      ),
                  ],
                ),
          trailing: item.kind == TimelineKind.session && !finished
              ? IconButton(
                  tooltip: 'Move session to now',
                  icon: const Icon(Icons.schedule_send),
                  onPressed: () => ref
                      .read(appSettingsProvider.notifier)
                      .put(
                        kSessionMoved,
                        '$key ${istTime(ref.read(clockProvider).now())}',
                      ),
                )
              : null,
          onTap: () => _open(context, ref),
        ),
      ),
    );
  }
}

/// Swipe-left choices: Skip with an optional reason, or Snooze 30 min.
/// Pops `(true, reason)` for Skip and `(false, null)` for Snooze.
class _SkipSheet extends StatefulWidget {
  const _SkipSheet();

  @override
  State<_SkipSheet> createState() => _SkipSheetState();
}

class _SkipSheetState extends State<_SkipSheet> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      16,
      16,
      16,
      16 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _reason,
          decoration: const InputDecoration(labelText: 'Reason (optional)'),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => Navigator.pop(context, (false, null)),
              child: const Text('Snooze 30 min'),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () => Navigator.pop(context, (
                true,
                _reason.text.trim().isEmpty ? null : _reason.text.trim(),
              )),
              child: const Text('Skip'),
            ),
          ],
        ),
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

/// A daily_log number with − / + buttons; each tap adds [step] in one statement.
class _Counter extends ConsumerWidget {
  const _Counter(
    this.date,
    this.icon,
    this.label,
    this.column,
    this.read,
    this.step,
  );
  final String date;
  final IconData icon;
  final String Function(num value) label;
  final GeneratedColumn<Object> Function(AppDatabase db) column;
  final num? Function(DailyLogData row) read;
  final num step;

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
