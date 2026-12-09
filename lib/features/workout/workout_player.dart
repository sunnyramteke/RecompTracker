import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../app/routes.dart';
import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/stop_card_queries.dart';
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
import '../settings/display_settings.dart';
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
      _stopLatched =
          false, // a stop card showed: logging stays off this session
      _stopDismissed = false,
      _awake = false;
  DateTime? _clockStart;
  Timer? _skipTimer;
  final _page = ValueNotifier<int>(0);
  int _restTotal = 0;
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
    _skipTimer?.cancel();
    _page.dispose();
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
    _restTotal = seconds;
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
    AppHaptics.setDone();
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
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              duration: const Duration(milliseconds: 2500),
              content: Text(
                'Personal best · ${_name(id)} ${fmtKg(weight)} kg × $amount',
              ),
            ),
          );
        }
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

  Future<void> _finish(int sessionId, SessionEndReason reason) async {
    _endRest(fire: false);
    await ref
        .read(databaseProvider)
        .finishSession(sessionId, DateTime.now(), reason: reason);
  }

  void _close() => context.canPop() ? context.pop() : context.go('/today');

  /// ✕: before the first set it just closes; after, ask (03 General).
  Future<void> _leave(int? sessionId) async {
    if (sessionId == null) return _close();
    final resume = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Leave session?'),
        content: const Text('Your sets are saved and you can resume.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Keep training'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Resume later'),
          ),
        ],
      ),
    );
    if (resume == true && mounted) _close();
  }

  /// Two taps within 4 s (03 Warm-up and cooldown); the label resets after 4 s.
  void _skip(VoidCallback skip) {
    if (_skipArmed) {
      _skipTimer?.cancel();
      setState(() => _skipArmed = false);
      return skip();
    }
    setState(() => _skipArmed = true);
    _skipTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _skipArmed = false);
    });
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
        appBar: _bar(w, 'Before you start', null, close: _close),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.screen),
            child: AppButton(
              label: 'Start session',
              large: true,
              onPressed: () => setState(() {
                _started = true;
                _clockStart = _now();
              }),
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

    final stop = finished ? null : ref.watch(playerStopProvider);
    if (stop != null && !_stopLatched) {
      _stopLatched = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _endRest(fire: false);
      });
    }
    final paused = _stopLatched && !finished;

    final warmingUp = row == null && !_warmupDone;
    final Widget body;
    String status;
    if (finished) {
      status = '';
      body = WorkoutSummary(
        session: row!,
        sets: sets,
        planned: restSeq.length,
        exercises: [for (final p in w.exercises) p.exercise],
        name: _name,
      );
    } else if (warmingUp) {
      status = 'Warm-up';
      body = _checklist(
        title: 'Warm-up',
        about: 'About 10 min',
        items: plan.warmup,
        ticked: _warmup,
        primary: 'Start exercises',
        onPrimary: () => setState(() => _warmupDone = true),
        skip: 'Skip warm-up',
        onSkip: () => setState(() => _warmupDone = true),
      );
    } else {
      status = 'sets';
      body = Column(
        children: [
          if (ref.watch(lightDayProvider))
            const _Note(
              'Light day: warm-up, first exercise and mobility only.',
            ),
          if (day.isDeload)
            const _Note('Deload: half the sets, 90% of last weight.'),
          Expanded(child: _pager_(w, sets, row?.id, day, restSeq.length)),
        ],
      );
    }

    String sub(int secs) =>
        '${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}';
    final pages = w.workout.rounds != null ? 1 : w.exercises.length;
    return PopScope(
      canPop: row == null || finished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(row?.id);
      },
      child: Scaffold(
        appBar: finished
            ? _bar(w, '', null, title: 'Session done', sub: w.workout.name)
            : _bar(
                w,
                status,
                (secs) => switch (status) {
                  'Warm-up' => 'Warm-up · ${sub(secs)}',
                  _ when _page.value >= pages => 'Cooldown · ${sub(secs)}',
                  _ =>
                    '${sub(secs)} · ${sets.length} of ${restSeq.length} sets',
                },
                close: () => _leave(row?.id),
                start: row?.startedAt,
                dots: _dots(w, sets),
              ),
        bottomNavigationBar: ValueListenableBuilder(
          valueListenable: _restEnd,
          builder: (context, end, _) => end == null
              ? const SizedBox.shrink()
              : SafeArea(
                  child: PlayerRestTimerBar(
                    end: end,
                    now: _now,
                    totalSec: _restTotal,
                    next: _restNext,
                    onAdjust: _adjustRest,
                    onSkip: () => _endRest(fire: false),
                  ),
                ),
        ),
        body: paused
            ? Column(
                children: [
                  if (stop != null && !_stopDismissed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.screen,
                        AppSpace.s,
                        AppSpace.screen,
                        0,
                      ),
                      child: StopCard(
                        reason: stop.reason,
                        doctorPhone: ref.watch(doctorPhoneProvider),
                        onAddNumber: () => context.push(AppRoutes.settings),
                        onSpoken: () {
                          ref
                              .read(databaseProvider)
                              .dismissStopCard(
                                stop.trigger,
                                dateKey(day.date),
                                at: _now(),
                              );
                          setState(() => _stopDismissed = true);
                        },
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpace.screen),
                    child: AppButton(
                      label:
                          'End session and save ${sets.length} '
                          '${sets.length == 1 ? 'set' : 'sets'}',
                      large: true,
                      variant: AppButtonVariant.secondary,
                      onPressed: row == null
                          ? _close
                          : () => _finish(row.id, SessionEndReason.stopped),
                    ),
                  ),
                  Expanded(child: body),
                ],
              )
            : body,
      ),
    );
  }

  /// Top bar: ✕ · title over a ticking status line · progress dots (03 General).
  /// [line] maps elapsed seconds to the status text; null = fixed [fixed] text.
  PreferredSizeWidget _bar(
    WorkoutPart w,
    String fixed,
    String Function(int secs)? line, {
    VoidCallback? close,
    String? title,
    String? sub,
    DateTime? start,
    Widget? dots,
  }) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    Widget status() => line == null
        ? Text(sub ?? fixed, style: t.labelSmall?.copyWith(color: c.muted))
        : StreamBuilder<int>(
            stream: Stream.periodic(const Duration(seconds: 1), (i) => i),
            builder: (context, _) {
              final from = _clockStart ?? start ?? _now();
              final secs = math.max(0, _now().difference(from).inSeconds);
              return ValueListenableBuilder(
                valueListenable: _page,
                builder: (_, _, _) => Text(
                  line(secs),
                  style: tabular(t.labelSmall?.copyWith(color: c.muted)),
                ),
              );
            },
          );
    return AppBar(
      toolbarHeight: 64,
      automaticallyImplyLeading: false,
      leading: close == null
          ? null
          : IconButton(
              tooltip: 'Close',
              icon: const Icon(Icons.close),
              onPressed: close,
            ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title ?? w.workout.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
          status(),
        ],
      ),
      actions: [
        if (dots != null)
          Padding(
            padding: const EdgeInsets.only(right: AppSpace.l),
            child: dots,
          ),
      ],
    );
  }

  bool _complete(WorkoutPart w, PlannedExercise p, List<SetLogData> sets) =>
      sets.where((s) => _belongs(p.exercise, s)).length >=
      (w.workout.rounds ?? p.sets + (_extra[p.exercise.id] ?? 0));

  /// 6 dp dots: done = success, current = 16 dp brand bar, others hairline.
  Widget _dots(WorkoutPart w, List<SetLogData> sets) {
    final c = AppColors.of(context);
    final n = w.workout.rounds != null ? 1 : w.exercises.length;
    return ValueListenableBuilder(
      valueListenable: _page,
      builder: (_, page, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < n; i++)
            Container(
              width: i == page ? 16 : 6,
              height: 6,
              margin: const EdgeInsets.only(left: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: i == page
                    ? c.brand
                    : _complete(w, w.exercises[i], sets)
                    ? c.success
                    : c.hairline,
              ),
            ),
        ],
      ),
    );
  }

  /// Warm-up / cool-down (03): checklist card, primary button, two-tap skip.
  Widget _checklist({
    required String title,
    required String about,
    required List<String> items,
    required Set<int> ticked,
    required String primary,
    required VoidCallback onPrimary,
    required String skip,
    required VoidCallback onSkip,
  }) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpace.screen),
      children: [
        Text(title, style: t.headlineSmall),
        const SizedBox(height: AppSpace.xs),
        Text(
          '$about · ${ticked.length} of ${items.length} done',
          style: tabular(t.bodyMedium?.copyWith(color: c.muted)),
        ),
        const SizedBox(height: AppSpace.m),
        TimelineCard(
          children: [
            for (final (i, item) in items.indexed)
              InkWell(
                onTap: () => setState(
                  () => ticked.contains(i) ? ticked.remove(i) : ticked.add(i),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          ticked.contains(i)
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked,
                          color: ticked.contains(i) ? c.success : c.muted,
                          semanticLabel: ticked.contains(i)
                              ? 'Done'
                              : 'Not done',
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpace.s,
                          ),
                          child: Opacity(
                            opacity: ticked.contains(i) ? 0.62 : 1,
                            child: Text(item, style: t.bodyMedium),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.m),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.l),
        AppButton(label: primary, large: true, onPressed: onPrimary),
        Center(
          child: AppButton(
            label: _skipArmed
                ? 'Tap again to ${skip[0].toLowerCase()}${skip.substring(1)}'
                : skip,
            variant: AppButtonVariant.text,
            onPressed: () => _skip(onSkip),
          ),
        ),
      ],
    );
  }

  /// One page per exercise (a circuit is one page), then the cool-down.
  Widget _pager_(
    WorkoutPart w,
    List<SetLogData> sets,
    int? sessionId,
    PlanDay day,
    int planned,
  ) {
    final circuit = w.workout.rounds != null;
    final pages = circuit ? 1 : w.exercises.length;
    final first = circuit
        ? (w.exercises.every((p) => _complete(w, p, sets)) ? 1 : 0)
        : w.exercises.indexWhere((p) => !_complete(w, p, sets));
    if (_pager == null) {
      final start = first < 0 ? pages : first;
      _pager = PageController(initialPage: start);
      _page.value = start;
    }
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
          _page.value = i;
          _skipArmed = false;
          if (!circuit && i + 1 < pages) {
            _precache(w.exercises[i + 1].exercise.id);
          }
        },
        itemBuilder: (context, i) => i == pages
            ? _cooldownPage(sessionId, sets, planned)
            : circuit
            ? _circuitPage(w, sets, sessionId, day)
            : _exercisePage(w, i, sets, sessionId, day),
      ),
    );
  }

  Widget _cooldownPage(int? sessionId, List<SetLogData> sets, int planned) {
    final reason = sets.length >= planned
        ? SessionEndReason.completed
        : SessionEndReason.endedEarly;
    void finish() => sessionId == null ? _close() : _finish(sessionId, reason);
    return _checklist(
      title: 'Cooldown',
      about: '5–8 min',
      items: widget.plan.cooldown,
      ticked: _cooldown,
      primary: 'Finish session',
      onPrimary: finish,
      skip: 'Skip cooldown',
      onSkip: finish,
    );
  }

  /// 03 Pre-session: what's coming, how long, readiness, exercise list (swipe left to swap).
  Widget _preSession(
    WorkoutPart w,
    List<int> restSeq,
    TodaySession session,
    PlanDay day,
  ) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final key = dateKey(ref.watch(todayProvider));
    final light = ref.watch(lightDayProvider);
    final hrOff = ref.watch(betaBlockerProvider);
    final logs = ref.watch(recentLogsProvider).value ?? const [];
    final today = logs.where((l) => l.date == key).firstOrNull;
    final library = ref.watch(contentProvider).value?.library.exercises;
    final mins = estimateSessionMinutes(restSeq);
    final logged = today?.sleepH != null && (hrOff || today?.wakingHr != null);
    return ListView(
      padding: const EdgeInsets.all(AppSpace.screen),
      children: [
        Text(w.workout.name, style: t.headlineSmall),
        const SizedBox(height: AppSpace.s),
        Wrap(
          spacing: AppSpace.s,
          runSpacing: AppSpace.s,
          children: [
            StatusBadge('Week ${day.week} · ${day.phase!.name}'),
            if (day.isDeload)
              const StatusBadge('Deload', kind: BadgeKind.deload),
            if (light) const StatusBadge('Light day', kind: BadgeKind.light),
          ],
        ),
        const SizedBox(height: AppSpace.s),
        Text(
          'About $mins min · ${w.exercises.length} exercises · '
          '${restSeq.length} sets',
          style: tabular(t.bodyMedium?.copyWith(color: c.muted)),
        ),
        if (session.phase3)
          const _Note('Phase 3 changes apply — see the Plan tab.'),
        if (day.isDeload)
          const _Note('Deload: half the sets, 90% of last weight.'),
        const SizedBox(height: AppSpace.m),
        if (logged)
          _Surface(
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: c.success),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Readiness logged', style: t.bodyMedium),
                      Text(
                        [
                          'Sleep ${fmtKg(today!.sleepH!)} h',
                          if (!hrOff) 'waking HR ${today.wakingHr}',
                          light
                              ? 'light day: ${today.sleepH! < 6 ? 'slept under 6 h' : 'waking HR 10+ above average'}'
                              : 'normal day',
                        ].join(' · '),
                        style: t.labelSmall?.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          _Readiness(key, showHr: !hrOff),
        const SizedBox(height: AppSpace.l),
        Text(
          'EXERCISES · SWIPE LEFT TO SUBSTITUTE',
          style: t.labelSmall?.copyWith(color: c.muted),
        ),
        const SizedBox(height: AppSpace.s),
        TimelineCard(
          children: [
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
                  color: c.surface2,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: AppSpace.l),
                  child: Icon(Icons.swap_horiz, color: c.ink),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.m,
                      vertical: AppSpace.s,
                    ),
                    child: Row(
                      children: [
                        ExerciseThumb(
                          size: 44,
                          exercise:
                              library?[_swaps[p.exercise.id] ?? p.exercise.id],
                        ),
                        const SizedBox(width: AppSpace.m),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _name(_swaps[p.exercise.id] ?? p.exercise.id),
                                style: t.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '${p.sets} × ${p.exercise.repsText}'
                                '${p.exercise.rpe == null ? '' : ' · RPE ${p.exercise.rpe}'}'
                                ' · ${p.exercise.restSec ?? 90} s',
                                style: tabular(
                                  t.labelSmall?.copyWith(color: c.muted),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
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
      final c = AppColors.of(context);
      final t = Theme.of(context).textTheme;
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
      final paused = _stopLatched;
      final restBar = ValueListenableBuilder(
        valueListenable: _restEnd,
        builder: (_, end, _) => SizedBox(
          // Content clears the rest bar (03 General: bar height + 56).
          height: 56 + (end == null ? 0 : PlayerRestTimerBar.height),
        ),
      );
      return ListView(
        padding: const EdgeInsets.all(AppSpace.screen),
        children: [
          if (!ref.watch(guideSeenProvider).contains(d.id))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s),
              child: _Note(
                'New exercise — see how',
                action: () => showExerciseGuide(context, d.id),
              ),
            ),
          _Surface(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExerciseThumb(exercise: lib, size: 72),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${index + 1} / ${w.exercises.length}',
                        style: tabular(t.labelSmall?.copyWith(color: c.muted)),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(_name(d.id), style: t.titleLarge),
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
                        ' · ${e.restSec ?? 90} s',
                        style: tabular(t.bodyMedium),
                      ),
                      Text(
                        _lastText(d.history),
                        style: t.bodyMedium?.copyWith(color: c.muted),
                      ),
                      if (sug != null)
                        Text(
                          sug,
                          style: t.labelLarge?.copyWith(color: c.success),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s10),
          for (var i = 1; i <= total; i++) ...[
            if (i <= done)
              _doneRow(
                mine[i - 1],
                pbSets.contains(mine[i - 1].id),
                sessionId != null,
              )
            else if (i == done + 1 && !paused)
              _activeRow(
                p,
                d,
                setNo: i,
                setCount: total,
                sets: sets,
                sessionId: sessionId,
                day: day,
                last: d.history?.firstOrNull
                    ?.map((l) => '${fmtKg(l.weightKg)} × ${l.amount}')
                    .join(', '),
                restSec: isLast && i == total ? 0 : e.restSec ?? 90,
                next: i < total
                    ? 'Rest · next Set ${i + 1}'
                    : nextName == null
                    ? 'Cooldown next'
                    : 'Next: $nextName',
                advance: i == total,
              )
            else
              SetRowSlim(
                setNo: i,
                value: i == done + 1 ? 'Paused' : '—',
                state: SetRowState.pending,
              ),
            const SizedBox(height: AppSpace.s10),
          ],
          if (done >= total)
            _Surface(
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: c.success),
                  const SizedBox(width: AppSpace.s),
                  Expanded(
                    child: Text('${_name(d.id)} done', style: t.bodyLarge),
                  ),
                ],
              ),
            ),
          if (cues.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s),
              child: _Surface(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lightbulb_outline, color: c.brand),
                    const SizedBox(width: AppSpace.s),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CUE',
                            style: t.labelSmall?.copyWith(color: c.muted),
                          ),
                          Text(cues[done % cues.length], style: t.bodyLarge),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpace.m),
          Wrap(
            spacing: AppSpace.s,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppButton(
                label: '+ Add set',
                variant: AppButtonVariant.secondary,
                onPressed: () =>
                    setState(() => _extra[e.id] = (_extra[e.id] ?? 0) + 1),
              ),
              AppButton(
                label: 'Swap exercise',
                variant: AppButtonVariant.text,
                onPressed: e.substitutes.isEmpty
                    ? () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'No substitutes listed for this exercise',
                          ),
                        ),
                      )
                    : () => _pickSwap(e),
              ),
            ],
          ),
          Row(
            children: [
              AppButton(
                label: '‹ Previous',
                variant: AppButtonVariant.text,
                onPressed: index == 0
                    ? null
                    : () => _pager?.previousPage(
                        duration: AppMotion.medium,
                        curve: Curves.easeOut,
                      ),
              ),
              const Spacer(),
              AppButton(
                label: isLast ? 'Cooldown ›' : 'Next ›',
                variant: AppButtonVariant.text,
                onPressed: () => _pager?.nextPage(
                  duration: AppMotion.medium,
                  curve: Curves.easeOut,
                ),
              ),
            ],
          ),
          restBar,
        ],
      );
    },
  );

  /// A logged set: tap for the delete sheet (Phase 2 edit sheet, restyled).
  Widget _doneRow(SetLogData s, bool pb, bool canDelete) => InkWell(
    borderRadius: BorderRadius.circular(AppRadius.card),
    onTap: () => showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.of(context).surface,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.l),
          child: AppButton(
            label: 'Delete set ${s.setNo}',
            variant: AppButtonVariant.secondary,
            large: true,
            onPressed: () {
              ref.read(databaseProvider).deleteSet(s.id);
              Navigator.pop(c);
            },
          ),
        ),
      ),
    ),
    child: SetRowSlim(
      setNo: s.setNo,
      state: pb ? SetRowState.personalBest : SetRowState.done,
      value: [
        if (s.weightKg != null && s.weightKg! > 0) '${fmtKg(s.weightKg!)} kg ×',
        '${s.reps ?? s.seconds}${s.seconds != null ? ' s' : ''}',
        if (s.rpe != null) '· RPE ${fmtKg(s.rpe!)}',
        if (s.isSubstitute) '(swap)',
      ].join(' '),
    ),
  );

  /// The set being logged: an [ActiveSetCard] pre-filled so one tap logs it, or a hold timer.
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
    required int setCount,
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
        setCount: setCount,
        targetSec: target,
        perSide: e.perSide,
        onStart: () => _endRest(fire: false),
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
    // Steppers repeat every 150 ms: rebuild only this card, not the whole player.
    return StatefulBuilder(
      builder: (context, setRow) => ActiveSetCard(
        setNo: setNo,
        setCount: setCount,
        perSide: e.perSide,
        last: last,
        weight: d.kind != Equipment.bodyweight || form.weight > 0
            ? form.weight
            : null,
        onWeight: (v) => setRow(() => form.weight = v),
        weightSteps: d.kind == Equipment.dumbbell ? d.eq.dumbbells : null,
        weightStep: d.kind == Equipment.cable ? d.eq.cableStep : 2.5,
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
        reps: form.amount.toDouble(),
        onReps: (v) => setRow(() => form.amount = v.round()),
        showRpe: e.rpe != null,
        rpe: form.rpe?.round(),
        onRpe: (v) => setRow(() => form.rpe = v?.toDouble()),
        onLog: () => _save(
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

  /// Phase 1 upper circuit: the round's exercises as a checklist, rest between rounds.
  Widget _circuitPage(
    WorkoutPart w,
    List<SetLogData> sets,
    int? sessionId,
    PlanDay day,
  ) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final rounds = w.workout.rounds!;
    final counts = [
      for (final p in w.exercises)
        sets.where((s) => _belongs(p.exercise, s)).length,
    ];
    final round = (counts.reduce(math.min) + 1).clamp(1, rounds);
    final active = counts.indexWhere((c) => c < round);
    final paused = _stopLatched;
    return ListView(
      padding: const EdgeInsets.all(AppSpace.screen),
      children: [
        Text(
          active < 0 ? 'Circuit done' : 'Round $round of $rounds',
          style: t.titleLarge,
        ),
        Text(
          '${w.workout.restBetweenRoundsSec ?? 60} s rest between rounds',
          style: t.bodyMedium?.copyWith(color: c.muted),
        ),
        const SizedBox(height: AppSpace.m),
        TimelineCard(
          children: [
            for (final (i, p) in w.exercises.indexed)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Row(
                  children: [
                    SizedBox(
                      width: 48,
                      child: Icon(
                        active < 0 || (counts[i] > round - 1 && i != active)
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked,
                        color:
                            active < 0 || (counts[i] > round - 1 && i != active)
                            ? c.success
                            : i == active
                            ? c.brand
                            : c.muted,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        _name(_effectiveId(p.exercise, sets)),
                        style: t.bodyMedium?.copyWith(
                          fontWeight: i == active ? FontWeight.w700 : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.m),
        if (active >= 0 && !paused)
          Consumer(
            builder: (context, ref, _) {
              final p = w.exercises[active];
              final d = _data(ref, p, sets, sessionId);
              final lastRound = active == w.exercises.length - 1;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => showExerciseGuide(context, d.id),
                    child: Text(_name(d.id), style: t.titleLarge),
                  ),
                  if (p.exercise.cue.isNotEmpty)
                    Text(
                      p.exercise.cue,
                      style: t.bodyMedium?.copyWith(color: c.muted),
                    ),
                  Text(
                    _lastText(d.history),
                    style: t.bodyMedium?.copyWith(color: c.muted),
                  ),
                  const SizedBox(height: AppSpace.s10),
                  _activeRow(
                    p,
                    d,
                    setNo: round,
                    setCount: rounds,
                    sets: sets,
                    sessionId: sessionId,
                    day: day,
                    last: null,
                    restSec: lastRound && round < rounds
                        ? w.workout.restBetweenRoundsSec ?? 60
                        : 0,
                    next: lastRound
                        ? 'Next: round ${round + 1}'
                        : 'Next: ${_name(w.exercises[active + 1].exercise.id)}',
                    advance: lastRound && round == rounds,
                  ),
                ],
              );
            },
          ),
        ValueListenableBuilder(
          valueListenable: _restEnd,
          builder: (_, end, _) => SizedBox(
            height: 56 + (end == null ? 0 : PlayerRestTimerBar.height),
          ),
        ),
      ],
    );
  }
}

/// Stop condition active during a session (a supplement `stopIf` or the chest-pain flag).
/// [trigger] is the `stop_card_dismissal` key; [reason] the StopCard text.
typedef PlayerStop = ({String trigger, String reason});

/// The active, not-yet-dismissed stop card, or null.
/// shortcut: nothing records a stop condition yet (see today_snapshot Decision 2),
/// so this is null until US-57 / a stop-flag source overrides it.
final playerStopProvider = Provider<PlayerStop?>((_) => null);

class _Surface extends StatelessWidget {
  const _Surface({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.of(context).surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    child: child,
  );
}

/// Readiness inputs when not logged yet (03 Pre-session); no HR field when [showHr] is false.
class _Readiness extends ConsumerStatefulWidget {
  const _Readiness(this.date, {required this.showHr});
  final String date;
  final bool showHr;

  @override
  ConsumerState<_Readiness> createState() => _ReadinessState();
}

class _ReadinessState extends ConsumerState<_Readiness> {
  final _sleep = TextEditingController(), _hr = TextEditingController();

  @override
  void dispose() {
    _sleep.dispose();
    _hr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Surface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _sleep,
                decoration: const InputDecoration(labelText: 'Sleep (h)'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
            if (widget.showHr) ...[
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: TextField(
                  controller: _hr,
                  decoration: const InputDecoration(labelText: 'Waking HR'),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpace.s),
        Align(
          alignment: Alignment.centerRight,
          child: AppButton(
            label: 'Save',
            variant: AppButtonVariant.secondary,
            onPressed: () => ref
                .read(databaseProvider)
                .upsertDaily(
                  widget.date,
                  DailyLogCompanion(
                    sleepH: Value(double.tryParse(_sleep.text)),
                    wakingHr: widget.showHr
                        ? Value(int.tryParse(_hr.text))
                        : const Value.absent(),
                  ),
                ),
          ),
        ),
      ],
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.action});
  final String text;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s),
      child: Material(
        color: c.surface2,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: action,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      text,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  if (action != null) const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
