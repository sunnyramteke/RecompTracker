import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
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

/// "2,350" with Indian digit grouping.
String fmtVolume(double kg) =>
    NumberFormat.decimalPattern('en_IN').format(kg.round());

/// Σ kg × reps over weighted sets (03 Summary).
double sessionVolume(List<SetLogData> sets) =>
    sets.fold<double>(0, (t, x) => t + (x.weightKg ?? 0) * (x.reps ?? 0));

class _WorkoutSummaryState extends ConsumerState<WorkoutSummary> {
  late final _note = TextEditingController(text: widget.session.notes);
  late int? _energy = widget.session.energy;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Widget _stat(BuildContext context, String label, String value) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpace.m),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: t.labelSmall?.copyWith(color: c.muted)),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: tabular(t.titleLarge)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final sets = widget.sets;
    final c = AppColors.of(context);
    final mins = s.finishedAt == null
        ? 0
        : (s.finishedAt!.difference(s.startedAt).inSeconds / 60).round();
    final pbs = ref.watch(sessionPbsProvider(s.id)).value ?? const [];
    final byId = {for (final x in sets) x.id: x};
    final text = Theme.of(context).textTheme;
    final eq = ref.watch(equipmentSettingsProvider);
    Widget head(String t) => Padding(
      padding: const EdgeInsets.only(top: AppSpace.l, bottom: AppSpace.s),
      child: Text(t, style: text.labelSmall?.copyWith(color: c.muted)),
    );
    return ListView(
      padding: const EdgeInsets.all(AppSpace.screen),
      children: [
        Text('Nice work', style: text.headlineSmall),
        const SizedBox(height: AppSpace.m),
        Row(
          children: [
            _stat(context, 'Time', '$mins min'),
            const SizedBox(width: AppSpace.s),
            _stat(context, 'Sets', '${sets.length}/${widget.planned}'),
            const SizedBox(width: AppSpace.s),
            _stat(context, 'Volume', '${fmtVolume(sessionVolume(sets))} kg'),
          ],
        ),
        if (pbs.isNotEmpty) ...[
          head('PERSONAL BESTS'),
          for (final p in pbs)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpace.s,
                children: [
                  const StatusBadge('Personal best', kind: BadgeKind.best),
                  Text(
                    '${widget.name(p.exerciseId)} · '
                    '${fmtKg(byId[p.setId]?.weightKg ?? 0)} kg × ${byId[p.setId]?.reps ?? 0}',
                    style: tabular(text.bodyMedium),
                  ),
                ],
              ),
            ),
        ],
        head('NEXT TIME'),
        for (final e in widget.exercises)
          if (e.unit != 'sec')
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
                    .watch(exerciseHistoryProvider(id, false, null))
                    .value;
                final sug = history == null || history.isEmpty
                    ? null
                    : suggestNext(e, history, equipment: eq);
                final w = sug?.weightKg ?? 0;
                if (sug != null && w <= 0) return const SizedBox.shrink();
                final raised = sug?.action == ProgressAction.increase;
                return ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 40),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(widget.name(id), style: text.bodyMedium),
                      ),
                      Text(
                        sug == null
                            ? 'No history yet'
                            : '${raised ? '▲ ' : ''}${fmtKg(w)} kg',
                        style: tabular(
                          text.bodyMedium?.copyWith(
                            color: raised ? c.success : c.muted,
                            fontWeight: raised ? FontWeight.w500 : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        head('HOW DID IT FEEL? (OPTIONAL)'),
        TextField(
          controller: _note,
          maxLength: 500,
          minLines: 3,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.button),
              borderSide: BorderSide(color: c.hairline),
            ),
          ),
        ),
        head('ENERGY'),
        Row(
          children: [
            for (var i = 1; i <= 5; i++) ...[
              if (i > 1) const SizedBox(width: AppSpace.s),
              Expanded(
                child: SelectChip(
                  label: '$i',
                  selected: _energy == i,
                  onTap: () =>
                      setState(() => _energy = _energy == i ? null : i),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpace.l),
        AppButton(
          label: 'Done',
          large: true,
          onPressed: () async {
            final db = ref.read(databaseProvider);
            await db.setSessionReview(
              s.id,
              notes: _note.text.trim(),
              energy: _energy,
            );
            // Closing from the summary means completed unless a stop / early end set it.
            if (s.endReason == null) {
              await db.setSessionEndReason(s.id, SessionEndReason.completed);
            }
            if (context.mounted) context.go('/today');
          },
        ),
      ],
    );
  }
}
