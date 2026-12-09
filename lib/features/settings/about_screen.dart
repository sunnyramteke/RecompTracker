import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app.dart';
import '../../ui/ui.dart';

/// More → About and licences (07 Lists).
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    Widget para(String s) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.m),
      child: Text(s, style: t.bodyMedium?.copyWith(color: c.ink)),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: PlanBuilder(
        builder: (context, plan) => ListView(
          padding: const EdgeInsets.all(AppSpace.screen),
          children: [
            para('Plan version ${plan.meta.version}'),
            const SectionLabel('Content credits'),
            para(
              'Exercise photos and instructions: Free Exercise DB '
              '(github.com/yuhonas/free-exercise-db), released into the public '
              'domain under the Unlicense.',
            ),
            const SectionLabel('Colours'),
            para(
              'Colours from Sanzo Wada, A Dictionary of Color Combinations, 1933.',
            ),
            const SectionLabel('Fonts'),
            para('Manrope, SIL Open Font License 1.1.'),
            ListCard(
              children: [
                ListRow(
                  title: 'Licences',
                  onTap: () => showLicensePage(context: context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
