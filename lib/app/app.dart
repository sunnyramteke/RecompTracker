import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../plan/plan.dart';
import '../ui/ui.dart';
import 'providers.dart';
import 'router.dart';

export 'router.dart' show router;

const disclaimer =
    'This app follows a general plan and does not replace your doctor. '
    'For anything medical, ask your doctor.';

class RecompApp extends ConsumerWidget {
  const RecompApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Recomp Tracker',
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    themeMode: ref.watch(themeModeProvider),
    routerConfig: router,
  );
}

/// Shows a spinner while the plan loads and the validation errors if it is bad.
class PlanBuilder extends ConsumerWidget {
  const PlanBuilder({super.key, required this.builder});
  final Widget Function(BuildContext context, Plan plan) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(planProvider)
      .when(
        data: (plan) => builder(context, plan),
        loading: () => const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Loading'),
        ),
        error: (e, _) => EmptyState(
          icon: Icons.error_outline,
          message: 'Plan could not be loaded\n\n$e',
        ),
      );
}
