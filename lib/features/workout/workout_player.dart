import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../engine/equipment.dart';
import '../../engine/personal_best.dart';
import '../../engine/plan_clock.dart';
import '../../engine/progression.dart';
import '../../engine/schedule_resolver.dart';
import '../../engine/session_estimate.dart';
import '../../notifications/notifications.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';
import '../exercise/exercise_guide.dart';
import '../exercise/exercise_library_screen.dart';
import '../today/today_screen.dart' show ReadinessCard;
import 'hold_row.dart';
import 'plate_sheet.dart';
import 'workout_summary.dart';

/// Workout player (05): pre-session → warm-up → one exercise at a time → cool-down → summary.
class WorkoutPlayer extends StatelessWidget {
  const WorkoutPlayer({super.key, required this.token});
  final String token;

  @override
  Widget build(BuildContext context) =>
      PlanBuilder(builder: (context, plan) => _Player(plan, token));
}

/// One rest between sets, per planned set (a circuit's rest sits on the last exercise of a round).
Iterable<int> _restPerSet(WorkoutPart w) {
  final rounds = w.workout.rounds;
  if (rounds != null) {
    return [
      for (var r = 0; r < rounds; r++)
        for (final (i, _) in w.exercises.indexed)
          i == w.exercises.length - 1
              ? w.workout.restBetweenRoundsSec ?? 60
              : 0,
    ];
  }
  return [
    for (final p in w.exercises)
      for (var s = 0; s < p.sets; s++) p.exercise.restSec ?? 90,
  ];
}

/// The numbers in the active set's steppers; reset when [key] changes.
class _Form {
  _Form(this.key, this.weight, this.amount);
  final String key;
  double weight;
  int amount;
  double? rpe;
}

class _Player extends ConsumerStatefulWidget {
  const _Player(this.plan, this.token);
  final Plan plan;
  final String token;

  @override
  ConsumerState<_Player> createState() => _PlayerState();
}

class _PlayerState extends ConsumerState<_Player> with WidgetsBindingObserver {
  final _precached = <String>{};
  final _swaps = <String, String>{}; // planned exercise id → substitute id
  final _warmup = <int>{}, _cooldown = <int>{};
  final _forms = <String, _Form>{}; // planned exercise id → active set numbers
  final _extra =
      <String, int>{}; // planned exercise id → sets added by the user
  bool _started = false,
      _warmupDone = false,
      _skipArmed = false,
      _awake = false;
  PageController? _pager;
  Timer? _advance;
  // Rest is a wall-clock end time, so it is right after the app was in the background.
  final _restEnd = ValueNotifier<DateTime?>(null);
  String? _restNext;
  Timer? _restTick;
  bool _tenFired = false;
  // First name wins, as the old linear scan did.
  late final _names = <String, String>{
    for (final w in widget.plan.workouts.values.toList().reversed)
      for (final e in w.exercises.reversed) e.id: e.name,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _advance?.cancel();
    _restTick?.cancel();
    _restEnd.dispose();
    _pager?.dispose();
    if (_awake) _wake(false);
    super.dispose();
  }

  DateTime _now() => ref.read(clockProvider).now();

  // A failed wake lock or notification only costs a convenience, so it never blocks the player.
  void _wake(bool on) {
    _awake = on;
    WakelockPlus.toggle(enable: on)
        .catchError((Object e) => debugPrint('Wake lock: $e'));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final end = _restEnd.value;
    if (state == AppLifecycleState.paused && end != null) {
      scheduleRestEnd(end)
          .catchError((Object e) => debugPrint('Rest notification: $e'));
    } else if (state == AppLifecycleState.resumed) {
      cancelRestEnd().catchError((Object e) => debugPrint('$e'));
      _checkRest();
    }
  }

  void _startRest(int seconds, String? next) {
    _endRest(fire: false);
    if (seconds <= 0) return;
    _restEnd.value = _now().add(Duration(seconds: seconds));
    _restNext = next;
    _tenFired = seconds <= 10;
    _restTick = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => _checkRest(),
    );
  }

  void _checkRest() {
    final end = _restEnd.value;
    if (end == null) return;
    final left = end.difference(_now());
    if (left <= Duration.zero) {
      _endRest(fire: true);
    } else if (left <= const Duration(seconds: 10) && !_tenFired) {
      _tenFired = true;
      HapticFeedback.lightImpact();
    }
  }

  void _adjustRest(int seconds) {
    final end = _restEnd.value;
    if (end == null) return;
    final n = end.add(Duration(seconds: seconds));
    if (!n.isAfter(_now())) return _endRest(fire: false);
    _tenFired = n.difference(_now()) <= const Duration(seconds: 10);
    _restEnd.value = n;
  }

  /// Clears the rest; [fire] = it ran out, so alert (3 heavy haptics + sound if on).
  void _endRest({required bool fire}) {
    _restTick?.cancel();
    _restTick = null;
    if (_restEnd.value == null) return;
    _restEnd.value = null;
    cancelRestEnd().catchError((Object e) => debugPrint('$e'));
    if (fire) {
      AppHaptics.restEnd();
      // shortcut: plays the system alert; there is no silent-mode check, so it also sounds on vibrate. Add one if it annoys.
      if (ref.read(restSoundProvider)) SystemSound.play(SystemSoundType.alert);
    }
  }

  /// Warms the image cache with the photos of exercise [id].
  void _precache(String id) {
    if (!_precached.add(id)) return;
    final images = ref
        .read(contentProvider)
        .value
        ?.library
        .exercises[id]
        ?.images;
    if (images == null) {
      _precached.remove(id); // content not loaded yet: try again next time
      return;
    }
    final width = guideImageWidth(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final path in images) {
        precacheImage(
          ResizeImage(AssetImage(path), width: width),
          context,
          onError: (_, _) {},
        );
      }
    });
  }

  Future<void> _pickSwap(Exercise e) async {
    final pick = await showDialog<String>(
      context: context,
      builder: (c) => SimpleDialog(
        title: const Text('Swap to'),
        children: [
          for (final sub in [e.id, ...e.substitutes])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(c, sub),
              child: Text(_name(sub)),
            ),
        ],
      ),
    );
    if (pick != null) setState(() => _swaps[e.id] = pick);
  }

  String _name(String id) => _names[id] ?? id.replaceAll('_', ' ');

  /// Substitute id logged earlier in this session, else the one picked this visit.
  String _effectiveId(Exercise e, List<SetLogData> sets) =>
      _swaps[e.id] ??
      sets
          .where((s) => s.isSubstitute && e.substitutes.contains(s.exerciseId))
          .firstOrNull
          ?.exerciseId ??
      e.id;

  bool _belongs(Exercise e, SetLogData s) =>
      s.exerciseId == e.id || e.substitutes.contains(s.exerciseId);

  /// Logs one set, checks it for personal bests, then starts the rest and the auto-advance.
  Future<void> _save(
    PlannedExercise p,
    String id,
    int? sessionId,
    List<SetLogData> sets,
    PlanDay day, {
    required double weight,
    required int amount,
    double? rpe,
    required int restSec,
    String? next,
    bool advance = false,
  }) async {
    final db = ref.read(databaseProvider);
    final e = p.exercise;
    sessionId ??= await db.startSession(
      WorkoutSessionCompanion.insert(
        date: dateKey(day.date),
        workoutId: widget.token,
        phase: day.phase!.id,
        week: day.week,
        isDeload: Value(day.isDeload),
        isLightDay: Value(ref.read(lightDayProvider)),
        startedAt:
            DateTime.now(), // wall-clock audit stamp; the engine never reads it
      ),
    );
    final seconds = e.unit == 'sec';
    final setId = await db.addSet(
      SetLogCompanion.insert(
        sessionId: sessionId,
        exerciseId: id,
        setNo: sets.where((s) => _belongs(e, s)).length + 1,
        weightKg: Value(weight),
        reps: Value(seconds ? null : amount),
        seconds: Value(seconds ? amount : null),
        rpe: Value(rpe),
        isSubstitute: Value(id != e.id),
        loggedAt: Value(DateTime.now()), // wall-clock audit stamp
      ),
    );
    _startRest(restSec, next);
    if (!seconds) {
      // After the insert, so logging never waits on the history scan.
      final earlier = [
        for (final s in await db.exerciseHistory(
          id,
          seconds: false,
          excludeSessionId: sessionId,
          limit: 1 << 20,
        ))
          ...s,
        for (final s in sets.where((s) => s.exerciseId == id && s.reps != null))
          LoggedSet(s.weightKg ?? 0, s.reps!, s.rpe),
      ];
      final pbs = personalBests(LoggedSet(weight, amount, rpe), earlier);
      if (pbs.isNotEmpty) {
        await db.addPbs(setId, id, dateKey(day.date), pbs);
        AppHaptics.personalBest();
      }
    }
    if (advance && ref.read(autoAdvanceProvider)) {
      _advance?.cancel();
      // Cancelled by swiping the pager (see the NotificationListener).
      _advance = Timer(const Duration(milliseconds: 600), () {
        if (mounted) {
          _pager?.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  Future<void> _finish(int sessionId) async {
    _endRest(fire: false);
    await ref.read(databaseProvider).finishSession(sessionId, DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final day = planDay(plan, ref.watch(todayProvider));
    if (day.status != PlanStatus.active) {
      return const Scaffold(body: Center(child: Text('No workout today')));
    }
    final session = resolveSession(
      plan,
      day,
      lightDay: ref.watch(lightDayProvider),
    );
    final w = session.parts
        .whereType<WorkoutPart>()
        .where((p) => p.token == widget.token)
        .firstOrNull;
    if (w == null) {
      return const Scaffold(body: Center(child: Text('No such workout today')));
    }

    final row = ref.watch(openSessionProvider(widget.token)).value;
    final sets = row == null
        ? const <SetLogData>[]
        : ref.watch(sessionSetsProvider(row.id)).value ?? const [];
    final finished = row?.finishedAt != null;
    final restSeq = _restPerSet(w).toList();
    if (row == null && !_started) {
      return Scaffold(
        appBar: AppBar(title: Text(w.workout.name)),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton(
              onPressed: () => setState(() => _started = true),
              child: const Text('Start session'),
            ),
          ),
        ),
        body: _preSession(w, restSeq, session, day),
      );
    }

    final keepAwake = ref.watch(keepAwakeProvider) && !finished;
    if (keepAwake != _awake) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && keepAwake != _awake) _wake(keepAwake);
      });
    }

    final warmingUp = row == null && !_warmupDone;
    final Widget body;
    if (finished) {
      body = WorkoutSummary(
        session: row!,
        sets: sets,
        planned: restSeq.length,
        exercises: [for (final p in w.exercises) p.exercise],
        name: _name,
      );
    } else if (warmingUp) {
      body = ListView(
        padding: const EdgeInsets.all(12),
        children: [_warmupCard(plan)],
      );
    } else {
      body = Column(
        children: [
          if (ref.watch(lightDayProvider))
            const _Note(
              'Light day: warm-up, first exercise and mobility only.',
            ),
          if (day.isDeload)
            const _Note('Deload: half the sets, 90% of last weight.'),
          Expanded(child: _pager_(w, sets, row?.id, day)),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(w.workout.name),
        actions: [
          if (row != null && !finished)
            TextButton(
              onPressed: () => _finish(row.id),
              child: const Text('Finish'),
            ),
        ],
      ),
      bottomNavigationBar: ValueListenableBuilder(
        valueListenable: _restEnd,
        builder: (context, end, _) => end == null
            ? const SizedBox.shrink()
            : SafeArea(
                child: RestTimerBar(
                  end: end,
                  now: _now,
                  next: _restNext,
                  onAdjust: _adjustRest,
                  onSkip: () => _endRest(fire: false),
                ),
              ),
      ),
      body: body,
    );
  }

  Widget _warmupCard(Plan plan) => Card(
    child: Column(
      children: [
        const ListTile(title: Text('Warm-up')),
        for (final (i, item) in plan.warmup.indexed)
          CheckboxListTile(
            dense: true,
            title: Text(item),
            value: _warmup.contains(i),
            onChanged: (v) =>
                setState(() => v! ? _warmup.add(i) : _warmup.remove(i)),
          ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              TextButton(
                // Discouraged, not blocked: the first tap only arms it.
                onPressed: () => _skipArmed
                    ? setState(() => _warmupDone = true)
                    : setState(() => _skipArmed = true),
                child: Text(_skipArmed ? 'Tap again to skip' : 'Skip warm-up'),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => setState(() => _warmupDone = true),
                child: const Text('Warm-up done'),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  /// One page per exercise (a circuit is one page), then the cool-down.
  Widget _pager_(
    WorkoutPart w,
    List<SetLogData> sets,
    int? sessionId,
    PlanDay day,
  ) {
    final circuit = w.workout.rounds != null;
    final pages = circuit ? 1 : w.exercises.length;
    bool complete(PlannedExercise p) =>
        sets.where((s) => _belongs(p.exercise, s)).length >=
        (circuit ? w.workout.rounds! : p.sets + (_extra[p.exercise.id] ?? 0));
    final first = circuit
        ? (w.exercises.every(complete) ? 1 : 0)
        : w.exercises.indexWhere((p) => !complete(p));
    _pager ??= PageController(initialPage: first < 0 ? pages : first);
    final firstId = !circuit && first >= 0 && first + 1 < pages
        ? w.exercises[first + 1].exercise.id
        : null;
    if (firstId != null) _precache(firstId);
    return NotificationListener<ScrollStartNotification>(
      onNotification: (n) {
        if (n.depth == 0 && n.dragDetails != null) _advance?.cancel();
        return false;
      },
      child: PageView.builder(
        controller: _pager,
        itemCount: pages + 1,
        onPageChanged: (i) {
          if (!circuit && i + 1 < pages) {
            _precache(w.exercises[i + 1].exercise.id);
          }
        },
        itemBuilder: (context, i) => i == pages
            ? _cooldownPage(sessionId, sets, w)
            : circuit
            ? _circuitPage(w, sets, sessionId, day)
            : _exercisePage(w, i, sets, sessionId, day),
      ),
    );
  }

  Widget _cooldownPage(int? sessionId, List<SetLogData> sets, WorkoutPart w) =>
      ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Column(
              children: [
                const ListTile(title: Text('Cool-down')),
                for (final (i, item) in widget.plan.cooldown.indexed)
                  CheckboxListTile(
                    dense: true,
                    title: Text(item),
                    value: _cooldown.contains(i),
                    onChanged: (v) => setState(
                      () => v! ? _cooldown.add(i) : _cooldown.remove(i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (sessionId != null)
            FilledButton(
              onPressed: () => _finish(sessionId),
              child: const Text('Finish workout'),
            )
          else
            const _Note('Log a set to finish the workout.'),
        ],
      );

  /// 05 §1: what's coming, how long, readiness, exercise list (swipe left to swap).
  Widget _preSession(
    WorkoutPart w,
    List<int> restSeq,
    TodaySession session,
    PlanDay day,
  ) {
    final key = dateKey(ref.watch(todayProvider));
    final light = ref.watch(lightDayProvider);
    final logs = ref.watch(recentLogsProvider).value ?? const [];
    final today = logs.where((l) => l.date == key).firstOrNull;
    final library = ref.watch(contentProvider).value?.library.exercises;
    final mins = estimateSessionMinutes(restSeq);
    final badge = [if (day.isDeload) 'Deload', if (light) 'Light day'];
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text(w.workout.name, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        Row(
          children: [
            Text('About $mins min'),
            for (final b in badge) ...[
              const SizedBox(width: 8),
              Chip(label: Text(b)),
            ],
          ],
        ),
        if (session.phase3)
          const _Note('Phase 3 changes apply — see the Plan tab.'),
        if (day.isDeload)
          const _Note('Deload: half the sets, 90% of last weight.'),
        if (today?.sleepH == null || today?.wakingHr == null)
          ReadinessCard(key, light: light),
        if (light)
          _Note(
            today?.sleepH != null && today!.sleepH! < 6
                ? 'Light day: slept ${fmtKg(today.sleepH!)} h (under 6). '
                      'Warm-up, first exercise and mobility only.'
                : 'Light day: waking HR is 10+ above your 7-day average. '
                      'Warm-up, first exercise and mobility only.',
          ),
        const SizedBox(height: 8),
        for (final p in w.exercises)
          Dismissible(
            key: ValueKey(p.exercise.id),
            direction: p.exercise.substitutes.isEmpty
                ? DismissDirection.none
                : DismissDirection.endToStart,
            confirmDismiss: (_) async {
              await _pickSwap(p.exercise);
              return false; // the row stays; only its name changes
            },
            background: Container(
              color: Theme.of(context).colorScheme.secondaryContainer,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16),
              child: const Icon(Icons.swap_horiz),
            ),
            child: ListTile(
              leading: ExerciseThumb(
                exercise: library?[_swaps[p.exercise.id] ?? p.exercise.id],
              ),
              title: Text(_name(_swaps[p.exercise.id] ?? p.exercise.id)),
              subtitle: Text('${p.sets} × ${p.exercise.repsText}'),
              trailing: p.exercise.substitutes.isEmpty
                  ? null
                  : const Icon(Icons.chevron_left),
            ),
          ),
      ],
    );
  }

  /// What the active set needs from the history: effective id, suggestion, equipment.
  ({
    String id,
    bool seconds,
    List<List<LoggedSet>>? history,
    EquipmentSettings eq,
    Suggestion s,
    Equipment kind,
  })
  _data(
    WidgetRef ref,
    PlannedExercise p,
    List<SetLogData> sets,
    int? sessionId,
  ) {
    final e = p.exercise;
    final id = _effectiveId(e, sets);
    final seconds = e.unit == 'sec';
    final history = ref
        .watch(exerciseHistoryProvider(id, seconds, sessionId))
        .value;
    final eq = ref.watch(equipmentSettingsProvider);
    return (
      id: id,
      seconds: seconds,
      history: history,
      eq: eq,
      s: suggestNext(
        e,
        history ?? const [],
        equipment: eq,
        loadFactor: p.loadFactor,
      ),
      kind: equipmentOf[id] ?? Equipment.bodyweight,
    );
  }

  String _lastText(List<List<LoggedSet>>? history) =>
      history == null || history.isEmpty
      ? 'No history yet'
      : 'Last time: ${history.first.map((l) => '${fmtKg(l.weightKg)}×${l.amount}${l.rpe == null ? '' : '@${fmtKg(l.rpe!)}'}').join(', ')}';

  /// The suggestion with its reason (05 §3).
  String? _suggestionLine(Exercise e, Suggestion s) {
    final t = suggestionText(s);
    if (t == null) return null;
    final why = switch (s.action) {
      ProgressAction.increase when e.isAmrap => ' (last best + 1)',
      ProgressAction.increase => ' (all sets hit ${e.repMax})',
      _ => '',
    };
    return '▲ $t$why';
  }

  Widget _exercisePage(
    WorkoutPart w,
    int index,
    List<SetLogData> sets,
    int? sessionId,
    PlanDay day,
  ) => Consumer(
    builder: (context, ref, _) {
      final p = w.exercises[index];
      final e = p.exercise;
      final d = _data(ref, p, sets, sessionId);
      final mine = sets.where((l) => _belongs(e, l)).toList();
      final done = mine.length;
      final total = math.max(p.sets + (_extra[e.id] ?? 0), done);
      final lib = ref.watch(contentProvider).value?.library.exercises[d.id];
      final cues = [if (e.cue.isNotEmpty) e.cue, ...?lib?.cues];
      final pbs = sessionId == null
          ? const <PersonalBestData>[]
          : ref.watch(sessionPbsProvider(sessionId)).value ?? const [];
      final pbSets = {for (final b in pbs) b.setId};
      final sug = _suggestionLine(e, d.s);
      final isLast = index == w.exercises.length - 1;
      final nextName = isLast
          ? null
          : _name(w.exercises[index + 1].exercise.id);
      return ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(
            '${index + 1} / ${w.exercises.length}',
            style: tabular(Theme.of(context).textTheme.labelLarge),
          ),
          if (!ref.watch(guideSeenProvider).contains(d.id))
            _Note(
              'New exercise — see how',
              action: () => showExerciseGuide(context, d.id),
            ),
          Row(
            children: [
              ExerciseThumb(exercise: lib),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => showExerciseGuide(context, d.id),
                  child: Text(
                    _name(d.id),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Exercise guide',
                icon: const Icon(Icons.info_outline),
                onPressed: () => showExerciseGuide(context, d.id),
              ),
            ],
          ),
          Text(
            '${p.sets} × ${e.repsText}'
            '${e.rpe == null ? '' : ' · RPE ${e.rpe}'}'
            ' · ${e.restSec ?? 90} s rest',
          ),
          Text(_lastText(d.history)),
          if (sug != null)
            Text(
              sug,
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          const Divider(),
          for (var i = 1; i <= total; i++)
            if (i <= done)
              _doneRow(
                mine[i - 1],
                pbSets.contains(mine[i - 1].id),
                sessionId != null,
              )
            else if (i == done + 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: _activeRow(
                  p,
                  d,
                  setNo: i,
                  sets: sets,
                  sessionId: sessionId,
                  day: day,
                  last: d.history?.firstOrNull
                      ?.map((l) => '${fmtKg(l.weightKg)}×${l.amount}')
                      .join(', '),
                  restSec: isLast && i == total ? 0 : e.restSec ?? 90,
                  next: i < total ? 'Set ${i + 1} · ${_name(d.id)}' : nextName,
                  advance: i == total,
                ),
              )
            else
              ListTile(
                dense: true,
                title: Text('Set $i'),
                subtitle: const Text('—'),
              ),
          if (cues.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Cue: ${cues[done % cues.length]}',
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
            ),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add set'),
                onPressed: () =>
                    setState(() => _extra[e.id] = (_extra[e.id] ?? 0) + 1),
              ),
              if (e.substitutes.isNotEmpty)
                OutlinedButton.icon(
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('Swap exercise'),
                  onPressed: () => _pickSwap(e),
                ),
            ],
          ),
        ],
      );
    },
  );

  Widget _doneRow(SetLogData s, bool pb, bool canDelete) => ListTile(
    dense: true,
    leading: Icon(Icons.check_circle, color: context.accents.success),
    title: Text(
      [
        'Set ${s.setNo}',
        if (s.weightKg != null && s.weightKg! > 0) '${fmtKg(s.weightKg!)} kg ×',
        '${s.reps ?? s.seconds}${s.seconds != null ? ' s' : ''}',
        if (s.rpe != null) '@ ${fmtKg(s.rpe!)}',
        if (s.isSubstitute) '(swap)',
      ].join(' '),
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (pb)
          Chip(
            label: const Text('PB'),
            backgroundColor: context.accents.success.withValues(alpha: 0.2),
          ),
        IconButton(
          tooltip: 'Delete set',
          icon: const Icon(Icons.close),
          onPressed: () => ref.read(databaseProvider).deleteSet(s.id),
        ),
      ],
    ),
  );

  /// The set being logged: a [SetRow] pre-filled so one tap logs it, or a hold timer.
  Widget _activeRow(
    PlannedExercise p,
    ({
      String id,
      bool seconds,
      List<List<LoggedSet>>? history,
      EquipmentSettings eq,
      Suggestion s,
      Equipment kind,
    })
    d, {
    required int setNo,
    required List<SetLogData> sets,
    required int? sessionId,
    required PlanDay day,
    required String? last,
    required int restSec,
    required String? next,
    required bool advance,
  }) {
    final e = p.exercise;
    final target = d.s.target ?? e.repMax ?? e.repMin ?? (d.seconds ? 30 : 10);
    if (d.seconds) {
      return HoldRow(
        key: ValueKey('${d.id}:$setNo'),
        setNo: setNo,
        targetSec: target,
        perSide: e.perSide,
        onDone: (sec) => _save(
          p,
          d.id,
          sessionId,
          sets,
          day,
          weight: 0,
          amount: sec,
          restSec: restSec,
          next: next,
          advance: advance,
        ),
      );
    }
    // Prefill once per set: this session's last weight, else the suggestion.
    final lastHere = sets.where((l) => l.exerciseId == d.id).lastOrNull;
    final key = '${d.id}:$setNo:${d.history != null}:${sets.length}';
    var f = _forms[e.id];
    if (f == null || f.key != key) {
      f = _forms[e.id] = _Form(
        key,
        lastHere?.weightKg ?? d.s.weightKg ?? 0,
        target,
      );
    }
    final form = f;
    final barbell =
        d.kind == Equipment.barbellUpper || d.kind == Equipment.barbellLower;
    final plates = ref.read(plateSettingsProvider);
    // Steppers auto-repeat every 120 ms: rebuild only this row, not the whole player.
    return StatefulBuilder(
      builder: (context, setRow) => SetRow(
        setNo: setNo,
        target: e.repsText,
        last: last,
        weight: fmtKg(form.weight),
        reps: '${form.amount}',
        showWeight: d.kind != Equipment.bodyweight || form.weight > 0,
        onWeight: (dir) => setRow(
          () => form.weight = _stepWeight(d.kind, d.eq, form.weight, dir),
        ),
        onReps: (dir) =>
            setRow(() => form.amount = math.max(0, form.amount + dir)),
        onWeightTap: barbell
            ? () async {
                final use = await showPlateSheet(
                  context,
                  form.weight,
                  bar: plates.bar,
                  plates: plates.plates,
                );
                if (use != null && context.mounted) {
                  setRow(() => form.weight = use);
                }
              }
            : null,
        rpe: form.rpe,
        onRpe: (v) => setRow(() => form.rpe = v),
        done: false,
        onDone: () => _save(
          p,
          d.id,
          sessionId,
          sets,
          day,
          weight: form.weight,
          amount: form.amount,
          rpe: form.rpe,
          restSec: restSec,
          next: next,
          advance: advance,
        ),
      ),
    );
  }

  /// Phase 1 upper circuit (05 §3): the round's exercises ticked in order.
  Widget _circuitPage(
    WorkoutPart w,
    List<SetLogData> sets,
    int? sessionId,
    PlanDay day,
  ) {
    final rounds = w.workout.rounds!;
    final counts = [
      for (final p in w.exercises)
        sets.where((s) => _belongs(p.exercise, s)).length,
    ];
    final round = (counts.reduce(math.min) + 1).clamp(1, rounds);
    final active = counts.indexWhere((c) => c < round);
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text(
          active < 0 ? 'Circuit done' : 'Round $round of $rounds',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text('${w.workout.restBetweenRoundsSec ?? 60} s rest between rounds'),
        const Divider(),
        for (final (i, p) in w.exercises.indexed)
          if (active < 0 || counts[i] > round - 1 && i != active)
            ListTile(
              dense: true,
              leading: Icon(Icons.check_circle, color: context.accents.success),
              title: Text(_name(_effectiveId(p.exercise, sets))),
              subtitle: Text('Round ${active < 0 ? rounds : round} done'),
            )
          else if (i == active)
            Consumer(
              builder: (context, ref, _) {
                final d = _data(ref, p, sets, sessionId);
                final lastRound = i == w.exercises.length - 1;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => showExerciseGuide(context, d.id),
                        child: Text(
                          _name(d.id),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (p.exercise.cue.isNotEmpty)
                        Text(
                          p.exercise.cue,
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                      Text(_lastText(d.history)),
                      _activeRow(
                        p,
                        d,
                        setNo: round,
                        sets: sets,
                        sessionId: sessionId,
                        day: day,
                        last: null,
                        restSec: lastRound && round < rounds
                            ? w.workout.restBetweenRoundsSec ?? 60
                            : 0,
                        next: lastRound
                            ? 'Round ${round + 1}'
                            : _name(w.exercises[i + 1].exercise.id),
                        advance: lastRound && round == rounds,
                      ),
                    ],
                  ),
                );
              },
            )
          else
            ListTile(
              dense: true,
              title: Text(_name(_effectiveId(p.exercise, sets))),
              subtitle: const Text('—'),
            ),
      ],
    );
  }

  /// Dumbbells step through the owned sizes; everything else by 2.5 kg (cable: its step).
  double _stepWeight(
    Equipment kind,
    EquipmentSettings eq,
    double current,
    int dir,
  ) {
    if (kind == Equipment.dumbbell) {
      final sizes = eq.dumbbells;
      return dir > 0
          ? sizes.where((d) => d > current).firstOrNull ?? current
          : sizes.where((d) => d < current).lastOrNull ?? current;
    }
    final step = kind == Equipment.cable ? eq.cableStep : 2.5;
    return (current + dir * step).clamp(0, 1000).toDouble();
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.action});
  final String text;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: ListTile(
      title: Text(text),
      trailing: action == null ? null : const Icon(Icons.chevron_right),
      onTap: action,
    ),
  );
}
