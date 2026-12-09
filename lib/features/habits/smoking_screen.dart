import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app.dart';
import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../engine/plan_clock.dart';
import '../../engine/smoking.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';

/// Every cigarette from the given 'yyyy-MM-dd' up to today.
final _cigarettesProvider = StreamProvider.autoDispose
    .family<List<CigaretteLogData>, String>(
      (ref, from) => ref
          .watch(databaseProvider)
          .watchCigarettesBetween(from, dateKey(ref.watch(todayProvider))),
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

/// More → Smoking details (07 Smoking details). Logging lives on the More card.
class SmokingScreen extends StatelessWidget {
  const SmokingScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Smoking')),
    body: PlanBuilder(builder: (context, plan) => _Body(plan)),
  );
}

class _Body extends ConsumerWidget {
  const _Body(this.plan);
  final Plan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final week = planDay(plan, today).week;
    final start = plan.startDate;
    final weekStart = start.add(Duration(days: 7 * (week - 1)));
    final logs =
        ref.watch(_cigarettesProvider(dateKey(start))).value ?? const [];
    final insight = triggerInsight([
      for (final c in logs)
        if (!parseDate(c.date).isBefore(weekStart)) c.trigger,
    ]);
    final sinceLast = ref
        .read(clockProvider)
        .now()
        .difference(logs.lastOrNull?.at ?? start)
        .inMinutes;
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpace.screen).copyWith(
        bottom: AppSpace.screen + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        if (insight != null) ...[
          AppCard(child: Text(insight, style: t.bodyLarge)),
          const SizedBox(height: AppSpace.cardGap),
        ],
        const SectionLabel("What's improving"),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (label, body, after)
                  in ref.watch(_milestonesProvider).value ??
                      const <(String, String, int)>[])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tick vs ring: state is never colour alone.
                      sinceLast >= after
                          ? Icon(Icons.check_circle, color: c.success)
                          : Icon(
                              Icons.radio_button_unchecked,
                              color: c.muted,
                            ),
                      const SizedBox(width: AppSpace.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label, style: t.bodyLarge),
                            Text(
                              body,
                              style: t.bodyMedium?.copyWith(color: c.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpace.s),
              Text(
                'Times are since your last cigarette. Source: WHO, '
                '"Tobacco: Health benefits of smoking cessation".',
                style: t.bodySmall?.copyWith(color: c.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.cardGap),
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Quitline ${plan.smoking.quitline}',
                  style: t.titleMedium,
                ),
              ),
              AppButton(
                label: 'Call',
                icon: Icons.call,
                variant: AppButtonVariant.secondary,
                onPressed: () => launchUrl(
                  Uri(
                    scheme: 'tel',
                    path: plan.smoking.quitline.replaceAll('-', ''),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
