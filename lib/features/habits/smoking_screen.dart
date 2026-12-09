import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app.dart';
import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../engine/plan_clock.dart';
import '../../engine/smoking.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';
import '../today/smoking_card.dart' show QuitlineButton;
import 'smoking_log.dart';

/// Every cigarette from the given 'yyyy-MM-dd' up to today.
final _cigarettesProvider = StreamProvider.autoDispose
    .family<List<CigaretteLogData>, String>(
      (ref, from) => ref
          .watch(databaseProvider)
          .watchCigarettesBetween(from, dateKey(ref.watch(todayProvider))),
    );

final _cravingsProvider = StreamProvider.autoDispose
    .family<List<CravingLogData>, String>(
      (ref, from) => ref
          .watch(databaseProvider)
          .watchCravingsBetween(from, dateKey(ref.watch(todayProvider))),
    );

/// (label, text, afterMinutes) from `assets/content/quit_milestones.json`.
final _milestonesProvider = FutureProvider<List<(String, String, int)>>((
  ref,
) async {
  final json = jsonDecode(
    await rootBundle.loadString('assets/content/quit_milestones.json'),
  );
  return [
    for (final m in json['milestones'] as List)
      (m['label'] as String, m['text'] as String, m['afterMinutes'] as int),
  ];
});

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// More → Smoking (07 Smoking, US-46).
class SmokingScreen extends StatelessWidget {
  const SmokingScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Smoking')),
    body: PlanBuilder(builder: (context, plan) => _Body(plan)),
  );
}

class _Body extends ConsumerStatefulWidget {
  const _Body(this.plan);
  final Plan plan;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  int? _askTrigger;

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final today = ref.watch(todayProvider);
    final todayKey = dateKey(today);
    final week = planDay(plan, today).week;
    final start = plan.startDate;
    final weekStart = start.add(Duration(days: 7 * (week - 1)));
    final logs =
        ref.watch(_cigarettesProvider(dateKey(start))).value ?? const [];
    final cravings =
        ref.watch(_cravingsProvider(dateKey(weekStart))).value ?? const [];
    final price = cigarettePrice(ref.watch(appSettingsProvider));
    final text = Theme.of(context).textTheme;
    final accent = AppColors.of(context).habits;

    final perDay = <DateTime, int>{};
    for (final c in logs) {
      perDay.update(parseDate(c.date), (n) => n + 1, ifAbsent: () => 1);
    }
    final count = perDay[today] ?? 0;
    final target = cigaretteTarget(plan, week);
    final lastAt = logs.lastOrNull?.at;
    final free = smokeFreeDays(
      today,
      logs.isEmpty ? null : parseDate(logs.last.date),
      start,
    );
    final best = bestSmokeFreeDays(perDay, start, today);
    num saved(DateTime from) => moneySaved(
      perDay,
      from,
      today,
      baseline: plan.smoking.baselinePerDay,
      price: price,
    );
    final thisWeek = [
      for (final c in logs)
        if (!parseDate(c.date).isBefore(weekStart)) c.trigger,
    ];
    final insight = triggerInsight(thisWeek);
    final quit = parseDate(plan.smoking.quitDate);
    final toQuit = quit.difference(today).inDays;
    final sinceLast = ref
        .read(clockProvider)
        .now()
        .difference(lastAt ?? start)
        .inMinutes;
    final db = ref.read(databaseProvider);

    return ListView(
      padding: const EdgeInsets.all(AppSpace.screen).copyWith(
        bottom: AppSpace.screen + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (smokeFreeMode(plan, week)) ...[
                Text('$free', style: text.displayMedium),
                Text('smoke-free day${free == 1 ? '' : 's'}'),
              ] else ...[
                Text(
                  'Week $week target: $target a day',
                  style: text.titleMedium,
                ),
                const SizedBox(height: AppSpace.s),
                Row(
                  children: [
                    Expanded(
                      child: CigaretteDots(count: count, target: target),
                    ),
                    Text('$count of $target'),
                  ],
                ),
              ],
              if (isSlip(plan, today, count)) ...[
                const SizedBox(height: AppSpace.s),
                const Text(slipText),
              ],
              const SizedBox(height: AppSpace.m),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
                icon: const Icon(Icons.add),
                label: const Text('Log a cigarette'),
                onPressed: () async {
                  final id = await db.logCigarette(
                    todayKey,
                    ref.read(clockProvider).now(),
                  );
                  if (mounted) setState(() => _askTrigger = id);
                },
              ),
              if (_askTrigger case final id?)
                TriggerPrompt(
                  id: id,
                  onDone: () => setState(() => _askTrigger = null),
                ),
              const SizedBox(height: AppSpace.s),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
                icon: const Icon(Icons.air),
                label: const Text('I have a craving'),
                onPressed: () => context.push('/more/smoking/craving'),
              ),
              if (count > 0)
                TextButton(
                  onPressed: () => db.undoCigarette(todayKey),
                  child: const Text('Undo last'),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.cardGap),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quit date: ${weekdayShort[quit.weekday - 1]} ${quit.day} '
                '${_months[quit.month - 1]} ${quit.year}'
                '${toQuit > 0 ? ' · $toQuit days' : ''}',
              ),
              Text(
                'Money saved: ₹${saved(start).round()} · '
                'this week ₹${saved(weekStart.isBefore(start) ? start : weekStart).round()}',
              ),
              Text('Smoke-free days: $free · best $best'),
              Text(
                'Cravings resisted this week: '
                '${cravings.where((c) => c.resisted).length}',
              ),
              if (insight != null) ...[
                const SizedBox(height: AppSpace.s),
                Text(insight),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.cardGap),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("WHAT'S IMPROVING", style: text.labelLarge),
              for (final (label, body, after)
                  in ref.watch(_milestonesProvider).value ??
                      const <(String, String, int)>[])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: Icon(
                    sinceLast >= after
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: accent,
                  ),
                  title: Text('$label: $body'),
                ),
              Text(
                'Times are since your last cigarette. Source: WHO, '
                '"Tobacco: Health benefits of smoking cessation".',
                style: text.bodySmall,
              ),
              const SizedBox(height: AppSpace.s),
              QuitlineButton(plan),
            ],
          ),
        ),
      ],
    );
  }
}
