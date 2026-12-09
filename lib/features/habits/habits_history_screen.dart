import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../ui/ui.dart';

/// More → Habits history (07 Lists): one row per habit chart.
class HabitsHistoryScreen extends ConsumerWidget {
  const HabitsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Habits history')),
    body: ListView(
      padding: const EdgeInsets.all(AppSpace.screen),
      children: [
        ListCard(
          children: [
            for (final (label, metric) in const [
              ('Smoking', 'cigarettes'),
              ('Sleep', 'sleep'),
              ('Steps', 'steps'),
              ('Water', 'water'),
            ])
              ListRow(
                title: label,
                onTap: () => context.push(AppRoutes.chart(metric)),
              ),
          ],
        ),
      ],
    ),
  );
}
