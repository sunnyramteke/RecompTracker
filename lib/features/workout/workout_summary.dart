import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../engine/personal_best.dart';
import '../../engine/progression.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';

String fmtKg(double v) => v == v.roundToDouble() ? '${v.round()}' : '$v';

/// "Increase to 16 kg, target 11" and so on, for the header and "Next time".
String? suggestionText(Suggestion s) => switch (s.action) {
  ProgressAction.start => null,
  ProgressAction.increase =>
    'Increase to ${fmtKg(s.weightKg!)} kg${s.target == null ? '' : ', target ${s.target}'}',
  ProgressAction.hold => 'Hold ${fmtKg(s.weightKg!)} kg',
  ProgressAction.stall =>
    'Stalled for 3 sessions: try ${fmtKg(s.weightKg!)} kg (−10%)',
  ProgressAction.deload => 'Deload: ${fmtKg(s.weightKg!)} kg (90%)',
};

/// Summary after Finish (05 §6): duration, sets, volume, PBs, next time, note, energy.
class WorkoutSummary extends ConsumerStatefulWidget {
  const WorkoutSummary({
    super.key,
    required this.session,
    required this.sets,
    required this.planned,
    required this.exercises,
    required this.name,
  });
  final WorkoutSessionData session;
  final List<SetLogData> sets;
  final int planned; // sets the plan asked for
  final List<Exercise> exercises; // plan exercises, for "Next time"
  final String Function(String id) name;

  @override
  ConsumerState<WorkoutSummary> createState() => _WorkoutSummaryState();
}

class _WorkoutSummaryState extends ConsumerState<WorkoutSummary> {
  late final _note = TextEditingController(text: widget.session.notes);
  late int? _energy = widget.session.energy;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final sets = widget.sets;
    final mins = s.finishedAt == null
        ? 0
        : (s.finishedAt!.difference(s.startedAt).inSeconds / 60).round();
    final volume = sets.fold<double>(
      0,
      (t, x) => t + (x.weightKg ?? 0) * (x.reps ?? 0),
    );
    final pbs = ref.watch(sessionPbsProvider(s.id)).value ?? const [];
    final byId = {for (final x in sets) x.id: x};
    final text = Theme.of(context).textTheme;
    final eq = ref.watch(equipmentSettingsProvider);
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text('Workout done', style: text.headlineSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            Chip(label: Text('$mins min')),
            Chip(label: Text('${sets.length}/${widget.planned} sets')),
            Chip(label: Text('${fmtKg(volume)} kg volume')),
          ],
        ),
        if (pbs.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Personal bests', style: text.titleMedium),
          for (final p in pbs)
            ListTile(
              dense: true,
              leading: Icon(Icons.emoji_events, color: context.accents.success),
              title: Text(widget.name(p.exerciseId)),
              subtitle: Text(
                p.kind == PbKind.e1rm.name
                    ? 'Estimated 1RM ${fmtKg((p.value * 10).round() / 10)} kg'
                    : '${p.value.round()} reps at ${fmtKg(byId[p.setId]?.weightKg ?? 0)} kg',
              ),
            ),
        ],
        const SizedBox(height: 12),
        Text('Next time', style: text.titleMedium),
        for (final e in widget.exercises)
          Consumer(
            builder: (context, ref, _) {
              final id =
                  sets
                      .where(
                        (x) =>
                            x.exerciseId == e.id ||
                            e.substitutes.contains(x.exerciseId),
                      )
                      .firstOrNull
                      ?.exerciseId ??
                  e.id;
              final history = ref
                  .watch(exerciseHistoryProvider(id, e.unit == 'sec', null))
                  .value;
              final sug = history == null || history.isEmpty
                  ? null
                  : suggestionText(suggestNext(e, history, equipment: eq));
              return ListTile(
                dense: true,
                title: Text(widget.name(id)),
                subtitle: Text(sug ?? 'No history yet'),
              );
            },
          ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          decoration: const InputDecoration(labelText: 'How did it feel?'),
          textCapitalization: TextCapitalization.sentences,
          maxLines: null,
        ),
        const SizedBox(height: 12),
        Text('Energy', style: text.titleMedium),
        Wrap(
          spacing: 8,
          children: [
            for (var i = 1; i <= 5; i++)
              ChoiceChip(
                label: Text('$i'),
                selected: _energy == i,
                onSelected: (on) => setState(() => _energy = on ? i : null),
              ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () async {
            await ref
                .read(databaseProvider)
                .setSessionReview(
                  s.id,
                  notes: _note.text.trim(),
                  energy: _energy,
                );
            if (context.mounted) context.go('/today');
          },
          child: const Text('Done'),
        ),
      ],
    );
  }
}
