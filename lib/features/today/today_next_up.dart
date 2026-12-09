import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/nav_state.dart';
import '../../app/routes.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/stop_card_queries.dart';
import '../../engine/day_timeline.dart';
import '../../engine/next_up.dart';
import '../../engine/schedule_resolver.dart';
import '../../engine/session_estimate.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';
import '../settings/display_settings.dart';
import 'today_actions.dart';
import 'today_providers.dart';
import 'today_snapshot.dart';

/// "now" / "in N min" / "next" for a row at [minute] (02 Acceptance).
String whenLabel(int minute, DateTime now) =>
    nextUpWhen(now.add(Duration(minutes: minute - minuteOf(now))), now);

SwatchCategory categoryOf(TimelineKind k) => switch (k) {
  TimelineKind.meal || TimelineKind.water => SwatchCategory.food,
  TimelineKind.session ||
  TimelineKind.walk ||
  TimelineKind.mobility => SwatchCategory.training,
  TimelineKind.weighIn || TimelineKind.windDown => SwatchCategory.habits,
};

/// "N exercises · about M min" for the session item; null for non-workout days.
String? sessionSubtitle(TodayDay t) {
  final w = t.session.parts.whereType<WorkoutPart>().firstOrNull;
  if (w == null) return null;
  final rests = [
    for (final e in w.exercises)
      for (var i = 0; i < e.sets; i++) e.exercise.restSec ?? 90,
  ];
  return '${w.exercises.length} exercises · about ${estimateSessionMinutes(rests)} min';
}

/// The one thing to do now: stop card, else the engine's Next Up (02 §Next Up).
class TodayNextUp extends ConsumerWidget {
  const TodayNextUp(this.plan, this.t, this.next, {super.key});
  final Plan plan;
  final TodayDay t;
  final NextUp next;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = dateKey(t.day.date);
    final stop = ref.watch(activeStopProvider).value;
    if (stop != null) {
      return StopCard(
        reason: stop.reason,
        doctorPhone: ref.watch(doctorPhoneProvider),
        onAddNumber: () => context.push(AppRoutes.settings),
        onSpoken: () async {
          await ref
              .read(databaseProvider)
              .dismissStopCard(
                stop.trigger,
                key,
                at: ref.read(clockProvider).now(),
              );
          ref.invalidate(activeStopProvider);
        },
      );
    }
    final item = next.item;
    final now = ref.watch(nowProvider);
    if (next.kind == NextUpKind.none || item == null && next.title.isEmpty) {
      return const NextUpCard.allDone();
    }
    final colors = AppColors.of(context);
    final minute = next.minute ?? item?.minute;
    final when = minute == null
        ? null
        : whenLabel(item == null ? minute : displayMinute(item), now);
    final time = minute == null
        ? null
        : hm(item == null ? minute : displayMinute(item));
    void later(String setting) =>
        ref.read(appSettingsProvider.notifier).put(setting, key);

    var title = item == null ? next.title : itemTitle(item, t);
    var subtitle = item == null ? '' : itemSubtitle(item) ?? '';
    String secondary = 'Snooze';
    String primary = 'Done';
    VoidCallback onSecondary = () async {
      if (item == null) return;
      final r = await snoozeItem(ref, t, item);
      if (r != null && context.mounted) {
        undoSnackBar(context, '$title moved to ${hm(r.$2)}', r.$1);
      }
    };
    VoidCallback onPrimary = () async {
      if (item == null) return;
      final undo = await markDone(ref, plan, t, item);
      if (context.mounted) showMarkedDoneSnackBar(context, title, undo);
    };
    SwatchCategory cat = item == null
        ? SwatchCategory.habits
        : categoryOf(item.kind);

    switch (next.kind) {
      case NextUpKind.weighIn:
        subtitle = 'Weight, waking HR and sleep · one Save';
        secondary = 'Skip';
        primary = 'Log';
        onSecondary = () => skipItem(ref, t, item!);
        onPrimary = () => context.push(AppRoutes.log());
      case NextUpKind.checkIn:
        title = '2-week check-in';
        subtitle = 'About 5 min';
        secondary = 'Later';
        primary = 'Start';
        cat = SwatchCategory.habits;
        onSecondary = () => later(kCheckInLater);
        onPrimary = () => context.push(AppRoutes.checkin);
      case NextUpKind.shopping:
        title = 'Fresh top-up';
        subtitle = 'Fresh items due this week';
        secondary = 'Later';
        primary = 'Open list';
        cat = SwatchCategory.food;
        onSecondary = () => later(kShoppingLater);
        onPrimary = () => openShopping(context, ref);
      case _ when item?.kind == TimelineKind.session:
        subtitle = [
          ?sessionSubtitle(t),
          if (t.day.isDeload) 'Deload',
          if (t.light) 'Light day',
        ].join(' · ');
        secondary = 'Details';
        primary = 'Start';
        onSecondary = () => _details(context, t);
        onPrimary = () => openSession(context, ref, t);
      case _ when item?.kind == TimelineKind.meal:
        secondary = 'View recipe';
        primary = 'Mark eaten';
        onSecondary = () => context.push(AppRoutes.foodMeal(item!.mealSlot!));
      default:
    }
    return NextUpCard(
      title: title,
      subtitle: subtitle,
      time: time,
      when: when,
      categoryColor: CategorySwatch.fillOf(colors, cat),
      secondaryLabel: secondary,
      primaryLabel: primary,
      onSecondary: onSecondary,
      onPrimary: onPrimary,
    );
  }
}

/// Session parts in a sheet (02: "Details" -> pre-session sheet, built in US-58).
void _details(BuildContext context, TodayDay t) => showModalBottomSheet<void>(
  context: context,
  builder: (_) => SafeArea(
    child: ListView(
      shrinkWrap: true,
      children: [
        for (final p in t.session.parts)
          ListTile(
            title: Text(switch (p) {
              WorkoutPart(:final workout, :final exercises) =>
                '${workout.name} · ${exercises.length} exercises',
              WalkPart(:final minutes) => '$minutes-min brisk walk',
              ChecklistPart(:final title) => title,
              RunPart(:final run) => run.description,
              ActivityPart(:final label) => label,
              UnknownPart(:final token) => token,
            }),
          ),
      ],
    ),
  ),
);
