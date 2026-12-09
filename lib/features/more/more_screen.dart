import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app.dart';
import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../engine/plan_clock.dart';
import '../../engine/smoking.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';
import '../habits/smoking_card.dart';
import '../habits/smoking_log.dart';

final _cigarettesProvider = StreamProvider.autoDispose<List<CigaretteLogData>>(
  (ref) => ref
      .watch(databaseProvider)
      .watchCigarettesBetween('0000-00-00', dateKey(ref.watch(todayProvider))),
);

final _cravingsProvider = StreamProvider.autoDispose<List<CravingLogData>>(
  (ref) => ref
      .watch(databaseProvider)
      .watchCravingsBetween('0000-00-00', dateKey(ref.watch(todayProvider))),
);

/// More tab root (07): smoking card, info tiles, two list cards.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('More')),
    body: PlanBuilder(builder: (context, plan) => MoreBody(plan)),
  );
}

class MoreBody extends ConsumerWidget {
  const MoreBody(this.plan, {super.key});
  final Plan plan;

  /// "Mon 15 Feb 2027".
  static String _long(DateTime d) =>
      '${weekdayShort[d.weekday - 1]} ${shortDate(d)} ${d.year}';

  /// Subtitle for the Check-in row: first / next check-in day, or "Due today".
  static String checkInLine(
    Plan plan,
    DateTime today,
    bool doneToday,
    bool any,
  ) {
    if (planDay(plan, today).isCheckInDay && !doneToday) return 'Due today';
    var d = today.isBefore(plan.startDate) ? plan.startDate : today;
    while (!planDay(plan, d).isCheckInDay) {
      d = d.add(const Duration(days: 1));
    }
    final n = d.difference(today).inDays;
    return '${any ? 'Next' : 'First one'} ${weekdayShort[d.weekday - 1]} '
        '${shortDate(d)} · in $n day${n == 1 ? '' : 's'}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final logs = ref.watch(_cigarettesProvider).value ?? const [];
    final cravings = ref.watch(_cravingsProvider).value ?? const [];
    final dailies = ref.watch(recentLogsProvider).value ?? const [];
    final checkins = ref.watch(checkinsProvider).value ?? const [];
    final price = cigarettePrice(ref.watch(appSettingsProvider));
    final perDay = <DateTime, int>{};
    for (final l in logs) {
      perDay.update(parseDate(l.date), (n) => n + 1, ifAbsent: () => 1);
    }
    final model = buildSmokingCard(
      plan,
      today,
      perDay: perDay,
      resistedDates: [
        for (final r in cravings)
          if (r.resisted) parseDate(r.date),
      ],
      price: price,
    );
    final todayKey = dateKey(today);
    final sleep = dailies.where((l) => l.date == todayKey).firstOrNull;
    final sleepNight = sleepLastNight(sleep?.bedtime, sleep?.wakeTime);
    final quitPassed = model.smokeFreeSince != null;

    Widget tile(
      String label,
      String value,
      String caption, {
      String? unit,
      VoidCallback? onTap,
    }) => MetricTile(
      label: label,
      value: value,
      unit: unit,
      change: caption,
      onTap: onTap,
    );

    final tiles = [
      tile(
        'Quit date',
        quitPassed ? '${model.smokeFreeDays}' : '${model.daysToQuit}',
        quitPassed
            ? 'Smoke-free since ${shortDate(model.quitDate)}'
            : _long(model.quitDate),
        unit: 'days',
      ),
      tile(
        'Money saved',
        formatInr(model.moneySavedInr),
        'Since ${shortDate(plan.startDate)}',
      ),
      tile(
        'Sleep last night',
        sleepNight == null ? '–' : sleepNight.hours.toStringAsFixed(1),
        sleepNight?.range ?? 'Not logged',
        unit: sleepNight == null ? null : 'h',
        onTap: () => context.push(AppRoutes.history),
      ),
      tile('Cravings resisted', '${model.resistedThisWeek}', 'This week'),
    ];

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.screen,
        AppSpace.s,
        AppSpace.screen,
        kNavClearance(context),
      ),
      children: [
        SmokingCard(
          model: model,
          onLog: () => logCigaretteFlow(
            context,
            ref,
            date: todayKey,
            countBefore: model.today,
          ),
          onCraving: () => context.push(AppRoutes.craving),
          onDetails: () => context.push(AppRoutes.smoking),
        ),
        const SizedBox(height: AppSpace.cardGap),
        // IntrinsicHeight rows keep paired tiles equal at any text scale.
        for (var r = 0; r < 2; r++) ...[
          if (r > 0) const SizedBox(height: AppSpace.cardGap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tiles[r * 2]),
                const SizedBox(width: AppSpace.cardGap),
                Expanded(child: tiles[r * 2 + 1]),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpace.l),
        ListCard(
          children: [
            ListRow(
              title: 'Daily log',
              subtitle: 'Weight, HR, sleep, steps, water',
              onTap: () => context.push(AppRoutes.log()),
            ),
            ListRow(
              title: 'Check-in',
              subtitle: checkInLine(
                plan,
                today,
                checkins.any((k) => k.date == todayKey),
                checkins.isNotEmpty,
              ),
              onTap: () => context.push(AppRoutes.checkin),
            ),
            ListRow(
              title: 'Habits history',
              subtitle: 'Smoking, sleep, steps, water',
              onTap: () => context.push(AppRoutes.history),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.cardGap),
        ListCard(
          children: [
            ListRow(
              title: 'Plan browser',
              onTap: () => context.push(AppRoutes.plan),
            ),
            ListRow(
              title: 'Settings',
              subtitle: "Glass effects, doctor's number, units, reminders",
              onTap: () => context.push(AppRoutes.settings),
            ),
            ListRow(
              title: 'About and licences',
              subtitle: 'Wada palette, Free Exercise DB, Manrope',
              onTap: () => context.push(AppRoutes.about),
            ),
          ],
        ),
      ],
    );
  }
}
