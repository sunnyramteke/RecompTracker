import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';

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

/// Train → Exercises (04): search ignores filters; chips This week / phase / All + multi-select sheets.
class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({super.key});
  @override
  ConsumerState<ExerciseLibraryScreen> createState() => _LibraryState();
}

class _LibraryState extends ConsumerState<ExerciseLibraryScreen> {
  final _search = TextEditingController();
  String _scope = 'This week';
  Set<String> _muscles = {}, _equipment = {};
  Set<String> _weekIds = {}; // exercises in this plan week's sessions

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<LibraryItem> _items(Plan plan, Content c) {
    final names = exerciseNames(plan);
    final today = ref.watch(todayProvider);
    final day = planDay(plan, today);
    final phase = day.phase?.id;
    final light = ref.watch(lightDayProvider);
    Set<String> idsFor(DateTime d, {bool lightDay = false}) => {
      for (final p in resolveSession(
        plan,
        planDay(plan, d),
        lightDay: lightDay,
      ).parts.whereType<WorkoutPart>())
        ...p.exercises.map((e) => e.exercise.id),
    };
    final monday = today.subtract(Duration(days: today.weekday - 1));
    _weekIds = {};
    if (day.status == PlanStatus.active) {
      for (var i = 0; i < 7; i++) {
        final d = monday.add(Duration(days: i));
        _weekIds.addAll(idsFor(d, lightDay: d == today && light));
      }
    }
    final todayIds = day.status == PlanStatus.active
        ? idsFor(today, lightDay: light)
        : <String>{};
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
    appBar: const GlassAppBar(title: 'Exercises'),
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

  Future<void> _pick(
    String title,
    List<String> options,
    Set<String> current,
    ValueChanged<Set<String>> set,
    String Function(String) label,
  ) async {
    final chosen = {...current};
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheet) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpace.l),
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final o in options)
                CheckboxListTile(
                  value: chosen.contains(o),
                  title: Text(label(o)),
                  onChanged: (v) =>
                      setSheet(() => v! ? chosen.add(o) : chosen.remove(o)),
                ),
            ],
          ),
        ),
      ),
    );
    setState(() => set(chosen));
  }

  Widget _body(BuildContext context, Plan plan, Content c) {
    final all = _items(plan, c);
    final q = _search.text.trim();
    // Search ignores the chips (04): a query matches the whole library.
    final base = q.isNotEmpty
        ? all
        : [
            for (final i in all)
              if ((_scope == 'All' ||
                      (_scope == 'This week'
                          ? _weekIds.contains(i.id)
                          : i.inPhase)) &&
                  (_muscles.isEmpty || _muscles.contains(i.muscle)) &&
                  (_equipment.isEmpty || _equipment.contains(i.equipment)))
                i,
          ];
    final shown = searchLibrary(base, query: q);
    final muscles = ({for (final i in all) i.muscle}..remove('')).toList()
      ..sort();
    final equipment = {for (final i in all) i.equipment}.toList()..sort();
    final muted = AppColors.of(context).muted;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.screen,
            AppSpace.s,
            AppSpace.screen,
            AppSpace.s,
          ),
          child: SearchField(
            controller: _search,
            hint: 'Search exercises',
            onChanged: (_) => setState(() {}),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
          child: ChipRow(
            options: const ['This week', 'In this phase', 'All'],
            selected: _scope,
            onSelected: (v) => setState(() => _scope = v ?? _scope),
            sheetChips: [
              (
                label: 'Muscle',
                active: _muscles.isNotEmpty,
                onTap: () => _pick(
                  'Muscle',
                  muscles,
                  _muscles,
                  (s) => _muscles = s,
                  muscleLabel,
                ),
              ),
              (
                label: 'Equipment',
                active: _equipment.isNotEmpty,
                onTap: () => _pick(
                  'Equipment',
                  equipment,
                  _equipment,
                  (s) => _equipment = s,
                  (e) => e,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s),
        Expanded(
          child: shown.isEmpty
              ? const EmptyState(
                  icon: Icons.search_off,
                  message: 'No exercises match',
                )
              : GridView.builder(
                  padding: EdgeInsets.fromLTRB(
                    AppSpace.screen,
                    AppSpace.s,
                    AppSpace.screen,
                    MediaQuery.paddingOf(context).bottom,
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpace.s,
                    crossAxisSpacing: AppSpace.s,
                    mainAxisExtent:
                        98 + 70 * MediaQuery.textScalerOf(context).scale(1),
                  ),
                  itemCount: shown.length,
                  itemBuilder: (context, i) {
                    final it = shown[i];
                    final t = Theme.of(context).textTheme;
                    return Material(
                      color: AppColors.of(context).surface,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => context.push(AppRoutes.exercise(it.id)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LayoutBuilder(
                              builder: (context, box) => ExerciseThumb(
                                exercise: c.library.exercises[it.id],
                                size: box.maxWidth,
                                height: 88,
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
                                    style: t.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    muscleLabel(it.muscle),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.labelSmall?.copyWith(color: muted),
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
