import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app.dart';
import '../../app/providers.dart';
import '../../content/content.dart';
import '../../engine/exercise_guide.dart';
import '../../engine/progression.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';

/// Guide as a tall bottom sheet on the root navigator, so the caller (the
/// workout player) keeps its state. Substitutes open inside the same sheet.
Future<void> showExerciseGuide(BuildContext context, String id) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _GuideSheet(id),
    );

class _GuideSheet extends StatefulWidget {
  const _GuideSheet(this.id);
  final String id;
  @override
  State<_GuideSheet> createState() => _GuideSheetState();
}

class _GuideSheetState extends State<_GuideSheet> {
  late String _id = widget.id;

  @override
  Widget build(BuildContext context) => ExerciseGuide(
    key: ValueKey(_id),
    id: _id,
    onOpen: (id) => setState(() => _id = id),
  );
}

/// Full-screen route `/train/exercises/:id`.
class ExerciseGuideScreen extends ConsumerWidget {
  const ExerciseGuideScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: GlassAppBar(
      title: switch (ref.watch(planProvider).value) {
        final plan? => exerciseDisplayName(exerciseNames(plan), id),
        null => null,
      },
    ),
    body: ExerciseGuide(
      id: id,
      title: false,
      onOpen: (sub) => context.push('/train/exercises/$sub'),
    ),
  );
}

/// Guide body: photos, muscles, cues, mistakes, instructions, substitutes,
/// history. Content comes from the library; sets/reps stay in the plan.
class ExerciseGuide extends ConsumerStatefulWidget {
  const ExerciseGuide({
    super.key,
    required this.id,
    required this.onOpen,
    this.title = true,
  });
  final String id;
  final ValueChanged<String> onOpen;
  final bool title;

  @override
  ConsumerState<ExerciseGuide> createState() => _ExerciseGuideState();
}

class _ExerciseGuideState extends ConsumerState<ExerciseGuide> {
  @override
  void initState() {
    super.initState();
    // After the build: a provider may not change while the tree builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(appSettingsProvider.notifier)
            .toggleId(kGuideSeen, widget.id, true);
      }
    });
  }

  @override
  Widget build(BuildContext context) => PlanBuilder(
    builder: (context, plan) => ref
        .watch(contentProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => EmptyState(
            icon: Icons.error_outline,
            message: 'Content could not be loaded\n\n$e',
          ),
          data: (c) => _body(context, plan, c),
        ),
  );

  Widget _body(BuildContext context, Plan plan, Content c) {
    final id = widget.id;
    final names = exerciseNames(plan);
    final name = exerciseDisplayName(names, id);
    final planEx = plan.workouts.values
        .expand((w) => w.exercises)
        .where((e) => e.id == id)
        .firstOrNull;
    final ex = c.library.exercises[id];
    final text = Theme.of(context).textTheme;
    final heading = widget.title ? Text(name, style: text.headlineSmall) : null;

    if (ex == null) {
      debugPrint('Content warning: exercise "$id" has no library entry');
      return ListView(
        padding: const EdgeInsets.all(AppSpace.screen),
        children: [
          ?heading,
          if (planEx != null && planEx.cue.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.m),
              child: Text(planEx.cue, style: text.bodyLarge),
            ),
          const SizedBox(
            height: 240,
            child: EmptyState(
              icon: Icons.fitness_center,
              message: 'No guide for this exercise yet',
            ),
          ),
        ],
      );
    }

    final subs = {
      for (final e in plan.workouts.values.expand((w) => w.exercises))
        if (e.id == id) ...e.substitutes,
    };
    final muscles = [...ex.primaryMuscles, ...ex.secondaryMuscles];
    final placeholder = ExercisePlaceholder(
      label: ex.primaryMuscles.isEmpty
          ? null
          : muscleLabel(ex.primaryMuscles.first),
    );

    return ListView(
      padding: const EdgeInsets.all(AppSpace.screen).copyWith(
        bottom: AppSpace.screen + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        ?heading,
        const SizedBox(height: AppSpace.s),
        ImageFlip(images: ex.images, placeholder: placeholder),
        if (ex.match == 'close')
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.xs),
            child: Text(
              'Photo shows a close variation',
              style: text.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: AppSpace.m),
        Wrap(
          spacing: AppSpace.s,
          children: [
            for (final m in muscles) Chip(label: Text(muscleLabel(m))),
            if (ex.level != null) Chip(label: Text(muscleLabel(ex.level!))),
          ],
        ),
        if (ex.cues.isNotEmpty) ...[
          const SizedBox(height: AppSpace.m),
          Text('DO', style: text.labelLarge),
          for (final (i, cue) in ex.cues.indexed)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(radius: 12, child: Text('${i + 1}')),
              title: Text(cue),
            ),
        ],
        if (ex.mistakes.isNotEmpty) ...[
          Text('AVOID', style: text.labelLarge),
          for (final m in ex.mistakes)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.close,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(m),
            ),
        ],
        if (ex.instructions.isNotEmpty)
          ExpansionTile(
            title: const Text('Full instructions'),
            tilePadding: EdgeInsets.zero,
            children: [
              for (final (i, s) in ex.instructions.indexed)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Text('${i + 1}.'),
                  title: Text(s),
                ),
            ],
          ),
        if (subs.isNotEmpty)
          ExpansionTile(
            title: const Text('Substitutes'),
            tilePadding: EdgeInsets.zero,
            initiallyExpanded: true,
            children: [
              for (final s in subs)
                ListTile(
                  title: Text(exerciseDisplayName(names, s)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => widget.onOpen(s),
                ),
            ],
          ),
        _History(id: id, seconds: planEx?.unit == 'sec'),
      ],
    );
  }
}

class _History extends ConsumerWidget {
  const _History({required this.id, required this.seconds});
  final String id;
  final bool seconds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions =
        ref.watch(exerciseHistoryProvider(id, seconds, null)).value ??
        const <List<LoggedSet>>[];
    String fmt(double v) => v == v.roundToDouble() ? '${v.round()}' : '$v';
    final best = bestE1rm(sessions);
    return ExpansionTile(
      title: const Text('Your history'),
      tilePadding: EdgeInsets.zero,
      initiallyExpanded: true,
      children: [
        if (sessions.isEmpty)
          const ListTile(dense: true, title: Text('No sets logged yet')),
        for (final s in sessions)
          ListTile(
            dense: true,
            title: Text(() {
              final t = topSet(s);
              return 'Top set: ${t.weightKg > 0 ? '${fmt(t.weightKg)} kg × ' : ''}'
                  '${t.amount}${seconds ? ' s' : ''}';
            }()),
          ),
        if (best != null)
          ListTile(
            dense: true,
            title: Text(
              'Best estimated 1RM: ${fmt(double.parse(best.toStringAsFixed(1)))} kg',
            ),
          ),
      ],
    );
  }
}
