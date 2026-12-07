import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../engine/equipment.dart';
import '../../engine/plan_clock.dart';
import '../../engine/progression.dart';
import '../../engine/schedule_resolver.dart';
import '../../ui/image_flip.dart';
import '../../plan/plan.dart';
import '../exercise/exercise_guide.dart';

/// Workout player (SPEC §7): warm-up → sets → cool-down, with rest timer.
class WorkoutPlayer extends StatelessWidget {
  const WorkoutPlayer({super.key, required this.token});
  final String token;

  @override
  Widget build(BuildContext context) =>
      PlanBuilder(builder: (context, plan) => _Player(plan, token));
}

class _Step {
  const _Step(
    this.planned,
    this.setNo,
    this.total,
    this.restSec, {
    this.circuit = false,
  });
  final PlannedExercise planned;
  final int setNo, total, restSec;
  final bool circuit;
}

class _Player extends ConsumerStatefulWidget {
  const _Player(this.plan, this.token);
  final Plan plan;
  final String token;

  @override
  ConsumerState<_Player> createState() => _PlayerState();
}

class _PlayerState extends ConsumerState<_Player> {
  final _precached = <String>{};
  final _swaps = <String, String>{}; // planned exercise id → substitute id
  final _warmup = <int>{}, _cooldown = <int>{};
  String? _formKey;
  double _weight = 0;
  int _amount = 0;
  double? _rpe;
  Timer? _timer;
  // Rest ticks rebuild only the bottom bar, not the whole player.
  final _rest = ValueNotifier(0);
  // First name wins, as the old linear scan did.
  late final _names = <String, String>{
    for (final w in widget.plan.workouts.values.toList().reversed)
      for (final e in w.exercises.reversed) e.id: e.name,
  };

  @override
  void dispose() {
    _timer?.cancel();
    _rest.dispose();
    super.dispose();
  }

  void _startRest(int seconds) {
    _timer?.cancel();
    _rest.value = seconds;
    if (seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      _rest.value--;
      if (_rest.value <= 0) {
        t.cancel();
        HapticFeedback.vibrate();
      }
    });
  }

  List<_Step> _steps(WorkoutPart w) {
    final rounds = w.workout.rounds;
    if (rounds != null) {
      return [
        for (var r = 1; r <= rounds; r++)
          for (final (i, p) in w.exercises.indexed)
            _Step(
              p,
              r,
              rounds,
              i == w.exercises.length - 1
                  ? w.workout.restBetweenRoundsSec ?? 60
                  : 0,
              circuit: true,
            ),
      ];
    }
    return [
      for (final p in w.exercises)
        for (var s = 1; s <= p.sets; s++)
          _Step(p, s, p.sets, p.exercise.restSec ?? 90),
    ];
  }

  /// Warms the image cache with the photos of the exercise after the current one.
  void _precacheAfter(List<_Step> steps, _Step? current) {
    if (current == null) return;
    final from = steps.indexOf(current);
    final nextEx = steps
        .skip(from)
        .map((s) => s.planned.exercise.id)
        .where((id) => id != current.planned.exercise.id)
        .firstOrNull;
    if (nextEx == null || !_precached.add(nextEx)) return;
    final images = ref
        .read(contentProvider)
        .value
        ?.library
        .exercises[nextEx]
        ?.images;
    if (images == null) {
      _precached.remove(nextEx); // content not loaded yet: try again next build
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

  Future<void> _save(
    _Step step,
    String effectiveId,
    int? sessionId,
    List<SetLogData> sets,
    PlanDay day,
  ) async {
    final db = ref.read(databaseProvider);
    final e = step.planned.exercise;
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
    final done = sets.where((s) => _belongs(e, s)).length;
    await db.addSet(
      SetLogCompanion.insert(
        sessionId: sessionId,
        exerciseId: effectiveId,
        setNo: done + 1,
        weightKg: Value(_weight),
        reps: Value(seconds ? null : _amount),
        seconds: Value(seconds ? _amount : null),
        rpe: Value(_rpe),
        isSubstitute: Value(effectiveId != e.id),
      ),
    );
    _startRest(step.restSec);
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final day = planDay(plan, ref.watch(todayProvider));
    if (day.status != PlanStatus.active)
      return const Scaffold(body: Center(child: Text('No workout today')));
    final session = resolveSession(
      plan,
      day,
      lightDay: ref.watch(lightDayProvider),
    );
    final w = session.parts
        .whereType<WorkoutPart>()
        .where((p) => p.token == widget.token)
        .firstOrNull;
    if (w == null)
      return const Scaffold(body: Center(child: Text('No such workout today')));

    final row = ref.watch(openSessionProvider(widget.token)).value;
    final sets = row == null
        ? const <SetLogData>[]
        : ref.watch(sessionSetsProvider(row.id)).value ?? const [];
    final finished = row?.finishedAt != null;
    final steps = _steps(w);
    final next = steps.where((s) {
      final logged = sets.where((l) => _belongs(s.planned.exercise, l)).length;
      return logged < s.setNo;
    }).firstOrNull;
    final text = Theme.of(context).textTheme;
    _precacheAfter(steps, next);

    return Scaffold(
      appBar: AppBar(title: Text(w.workout.name)),
      bottomNavigationBar: ValueListenableBuilder(
        valueListenable: _rest,
        builder: (context, rest, _) => rest > 0
            ? BottomAppBar(
                child: Row(
                  children: [
                    const Icon(Icons.timer),
                    const SizedBox(width: 8),
                    Text(
                      'Rest ${rest ~/ 60}:${(rest % 60).toString().padLeft(2, '0')}',
                      style: text.titleMedium,
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _startRest(rest + 15),
                      child: const Text('+15 s'),
                    ),
                    TextButton(
                      onPressed: () => _startRest(0),
                      child: const Text('Skip'),
                    ),
                  ],
                ),
              )
            : const SizedBox.shrink(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (session.phase3)
            const _Note('Phase 3 changes apply — see the Plan tab.'),
          if (ref.watch(lightDayProvider))
            const _Note(
              'Light day: warm-up, first exercise and mobility only.',
            ),
          if (day.isDeload)
            const _Note('Deload: half the sets, 90% of last weight.'),
          Card(
            child: ExpansionTile(
              title: const Text('Warm-up'),
              children: [
                for (final (i, item) in plan.warmup.indexed)
                  CheckboxListTile(
                    dense: true,
                    title: Text(item),
                    value: _warmup.contains(i),
                    onChanged: (v) =>
                        setState(() => v! ? _warmup.add(i) : _warmup.remove(i)),
                  ),
              ],
            ),
          ),
          if (finished)
            const _Note('Workout finished.')
          else if (next != null)
            _current(next, sets, row?.id, session, day),
          if (sets.isNotEmpty)
            Card(
              margin: const EdgeInsets.only(top: 12),
              child: Column(
                children: [
                  for (final s in sets)
                    ListTile(
                      dense: true,
                      title: Text('${_name(s.exerciseId)} · set ${s.setNo}'),
                      subtitle: Text(
                        [
                          if (s.weightKg != null && s.weightKg! > 0)
                            '${s.weightKg} kg ×',
                          '${s.reps ?? s.seconds}${s.seconds != null ? ' s' : ''}',
                          if (s.rpe != null) '@ ${s.rpe}',
                          if (s.isSubstitute) '(swap)',
                        ].join(' '),
                      ),
                      trailing: finished
                          ? null
                          : IconButton(
                              tooltip: 'Delete set',
                              icon: const Icon(Icons.close),
                              onPressed: () =>
                                  ref.read(databaseProvider).deleteSet(s.id),
                            ),
                    ),
                ],
              ),
            ),
          if (next == null && !finished || finished)
            Card(
              margin: const EdgeInsets.only(top: 12),
              child: ExpansionTile(
                title: const Text('Cool-down'),
                initiallyExpanded: !finished,
                children: [
                  for (final (i, item) in plan.cooldown.indexed)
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
          if (finished)
            FilledButton(
              onPressed: () => context.go('/today'),
              child: const Text('Back to Today'),
            )
          else if (row != null)
            FilledButton(
              onPressed: () async {
                await ref
                    .read(databaseProvider)
                    .finishSession(row.id, DateTime.now());
                if (context.mounted) context.go('/today');
              },
              child: const Text('Finish workout'),
            ),
        ],
      ),
    );
  }

  Widget _current(
    _Step step,
    List<SetLogData> sets,
    int? sessionId,
    TodaySession session,
    PlanDay day,
  ) {
    final e = step.planned.exercise;
    final id = _effectiveId(e, sets);
    final seconds = e.unit == 'sec';
    final history = ref
        .watch(exerciseHistoryProvider(id, seconds, sessionId))
        .value;
    final eq = ref.watch(equipmentSettingsProvider);
    final s = suggestNext(
      e,
      history ?? const [],
      equipment: eq,
      loadFactor: step.planned.loadFactor,
    );

    // Prefill once per step: this session's last weight, else the suggestion.
    final key = '$id:${step.setNo}:${history != null}:${sets.length}';
    if (_formKey != key) {
      _formKey = key;
      final lastHere = sets.where((l) => l.exerciseId == id).lastOrNull;
      _weight = lastHere?.weightKg ?? s.weightKg ?? 0;
      _amount = s.target ?? e.repMax ?? e.repMin ?? 10;
      _rpe = null;
    }

    final kind = equipmentOf[id] ?? Equipment.bodyweight;
    final lastText = history == null || history.isEmpty
        ? 'No history yet'
        : 'Last: ${history.first.map((l) => '${_fmt(l.weightKg)}×${l.amount}${l.rpe == null ? '' : '@${_fmt(l.rpe!)}'}').join(', ')}';
    final sugText = switch (s.action) {
      ProgressAction.start => null,
      ProgressAction.increase =>
        'Increase to ${_fmt(s.weightKg!)} kg${s.target == null ? '' : ', target ${s.target}'}',
      ProgressAction.hold => 'Hold ${_fmt(s.weightKg!)} kg',
      ProgressAction.stall =>
        'Stalled for 3 sessions: try ${_fmt(s.weightKg!)} kg (−10%)',
      ProgressAction.deload => 'Deload: ${_fmt(s.weightKg!)} kg (90%)',
    };

    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!ref.watch(guideSeenProvider).contains(id))
              _Note(
                'New exercise — see how',
                action: () => showExerciseGuide(context, id),
              ),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => showExerciseGuide(context, id),
                    child: Text(
                      _name(id),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Exercise guide',
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => showExerciseGuide(context, id),
                ),
                if (e.substitutes.isNotEmpty)
                  IconButton(
                    tooltip: 'Swap exercise',
                    icon: const Icon(Icons.swap_horiz),
                    onPressed: () async {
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
                    },
                  ),
              ],
            ),
            Text(
              '${step.circuit ? 'Round' : 'Set'} '
              '${step.setNo} of ${step.total} · ${e.repsText}'
              '${e.rpe == null ? '' : ' · RPE ${e.rpe}'}',
            ),
            if (e.cue.isNotEmpty)
              Text(e.cue, style: const TextStyle(fontStyle: FontStyle.italic)),
            const SizedBox(height: 4),
            Text(lastText),
            if (sugText != null)
              Text(
                sugText,
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
            const SizedBox(height: 8),
            if (kind != Equipment.bodyweight || _weight > 0)
              _Stepper(
                label: 'kg',
                value: _fmt(_weight),
                onMinus: () =>
                    setState(() => _weight = _stepWeight(kind, eq, -1)),
                onPlus: () =>
                    setState(() => _weight = _stepWeight(kind, eq, 1)),
              ),
            _Stepper(
              label: seconds ? 'seconds' : 'reps',
              value: '$_amount',
              onMinus: () =>
                  setState(() => _amount = _amount > 0 ? _amount - 1 : 0),
              onPlus: () => setState(() => _amount++),
            ),
            _Stepper(
              label: 'RPE',
              value: _rpe == null ? '–' : _fmt(_rpe!),
              onMinus: () => setState(
                () => _rpe = _rpe == null ? 8 : (_rpe! - 0.5).clamp(1, 10),
              ),
              onPlus: () => setState(
                () => _rpe = _rpe == null ? 8 : (_rpe! + 0.5).clamp(1, 10),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Save set'),
              onPressed: () => _save(step, id, sessionId, sets, day),
            ),
          ],
        ),
      ),
    );
  }

  /// Dumbbells step through the owned sizes; everything else by 2.5 kg (cable: its step).
  double _stepWeight(Equipment kind, EquipmentSettings eq, int dir) {
    if (kind == Equipment.dumbbell) {
      final sizes = eq.dumbbells;
      return dir > 0
          ? sizes.where((d) => d > _weight).firstOrNull ?? _weight
          : sizes.where((d) => d < _weight).lastOrNull ?? _weight;
    }
    final step = kind == Equipment.cable ? eq.cableStep : 2.5;
    return (_weight + dir * step).clamp(0, 1000).toDouble();
  }
}

String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : '$v';

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });
  final String label, value;
  final VoidCallback onMinus, onPlus;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 72, child: Text(label)),
      IconButton.outlined(
        tooltip: 'Less $label',
        onPressed: onMinus,
        icon: const Icon(Icons.remove),
      ),
      SizedBox(
        width: 72,
        child: Text(
          value,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      IconButton.outlined(
        tooltip: 'More $label',
        onPressed: onPlus,
        icon: const Icon(Icons.add),
      ),
    ],
  );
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
