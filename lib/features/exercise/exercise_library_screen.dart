import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../content/content.dart';
import '../../engine/exercise_guide.dart';
import '../../engine/plan_clock.dart';
import '../../engine/schedule_resolver.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';

/// Thumbnail decoded at display size (`cacheWidth`), placeholder when absent.
class ExerciseThumb extends StatelessWidget {
  const ExerciseThumb({
    super.key,
    required this.exercise,
    this.size = 56,
    this.height,
  });
  final LibraryExercise? exercise;
  final double size;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final placeholder = const ExercisePlaceholder();
    final images = exercise?.images ?? const [];
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.chip),
      child: SizedBox(
        width: size,
        height: height ?? size,
        child: images.isEmpty
            ? placeholder
            : Image.asset(
                images.first,
                fit: BoxFit.cover,
                cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                    .round(),
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}

/// Train → Exercises: search, filter chips, grid.
class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({super.key});
  @override
  ConsumerState<ExerciseLibraryScreen> createState() => _LibraryState();
}

class _LibraryState extends ConsumerState<ExerciseLibraryScreen> {
  String _query = '';
  String? _muscle, _equipment;
  bool _phase = false;

  List<LibraryItem> _items(Plan plan, Content c) {
    final names = exerciseNames(plan);
    final day = planDay(plan, ref.watch(todayProvider));
    final phase = day.phase?.id;
    final todayIds = <String>{};
    if (day.status == PlanStatus.active) {
      final s = resolveSession(
        plan,
        day,
        lightDay: ref.watch(lightDayProvider),
      );
      for (final p in s.parts.whereType<WorkoutPart>()) {
        todayIds.addAll(p.exercises.map((e) => e.exercise.id));
      }
    }
    final phaseIds = {
      for (final w in plan.workouts.values)
        if (w.phase == phase) ...w.exercises.map((e) => e.id),
    };
    return [
      for (final e in c.library.exercises.values)
        LibraryItem(
          id: e.id,
          name: exerciseDisplayName(names, e.id),
          muscle: e.primaryMuscles.firstOrNull ?? '',
          equipment: equipmentLabel(e.id),
          today: todayIds.contains(e.id),
          inPhase: phaseIds.contains(e.id),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Exercises')),
    body: PlanBuilder(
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
    ),
  );

  Widget _body(BuildContext context, Plan plan, Content c) {
    final all = _items(plan, c);
    final shown = searchLibrary(
      all,
      query: _query,
      muscle: _muscle,
      equipment: _equipment,
      onlyPhase: _phase,
    );
    final muscles = ({for (final i in all) i.muscle}..remove('')).toList()
      ..sort();
    final equipment = ({for (final i in all) i.equipment}).toList()..sort();

    Widget chips(List<Widget> children) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
      child: Row(
        children: [
          for (final w in children)
            Padding(
              padding: const EdgeInsets.only(right: AppSpace.s),
              child: w,
            ),
        ],
      ),
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpace.screen).copyWith(
            bottom: AppSpace.screen + MediaQuery.paddingOf(context).bottom,
          ),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search exercises',
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        chips([
          FilterChip(
            label: const Text('In this phase'),
            selected: _phase,
            onSelected: (v) => setState(() => _phase = v),
          ),
          for (final e in equipment)
            FilterChip(
              label: Text(e),
              selected: _equipment == e,
              onSelected: (v) => setState(() => _equipment = v ? e : null),
            ),
        ]),
        const SizedBox(height: AppSpace.xs),
        chips([
          for (final m in muscles)
            FilterChip(
              label: Text(muscleLabel(m)),
              selected: _muscle == m,
              onSelected: (v) => setState(() => _muscle = v ? m : null),
            ),
        ]),
        Expanded(
          child: shown.isEmpty
              ? const EmptyState(
                  icon: Icons.search_off,
                  message: 'No exercises match',
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(AppSpace.screen),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: AppSpace.cardGap,
                    crossAxisSpacing: AppSpace.cardGap,
                    mainAxisExtent: 200,
                  ),
                  itemCount: shown.length,
                  itemBuilder: (context, i) {
                    final it = shown[i];
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => context.push('/train/exercises/${it.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, box) => ExerciseThumb(
                                  exercise: c.library.exercises[it.id],
                                  size: box.maxWidth,
                                  height: box.maxHeight,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(AppSpace.s),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    it.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    muscleLabel(it.muscle),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
