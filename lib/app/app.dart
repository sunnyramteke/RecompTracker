import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/checkin/checkin_screen.dart';
import '../features/daily_log/daily_log_screen.dart';
import '../features/meals/meals_screen.dart';
import '../features/plan_browser/plan_browser_screen.dart';
import '../engine/running.dart';
import '../features/progress/progress_screen.dart';
import '../features/run/run_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/today/today_screen.dart';
import '../features/workout/workout_player.dart';
import '../notifications/notifications.dart';
import '../plan/plan.dart';
import '../ui/theme/app_theme.dart';
import 'providers.dart';

const disclaimer = 'This app follows a general plan and does not replace your doctor.';

final router = GoRouter(
  initialLocation: '/today',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/today',
            builder: (_, _) => const TodayScreen(),
            routes: [
              GoRoute(
                path: 'workout/:token',
                builder: (_, state) => WorkoutPlayer(token: state.pathParameters['token']!),
              ),
              GoRoute(path: 'log', builder: (_, _) => const DailyLogScreen()),
              GoRoute(path: 'meals', builder: (_, _) => const MealsScreen()),
              GoRoute(path: 'checkin', builder: (_, _) => const CheckInScreen()),
              GoRoute(
                path: 'run',
                builder: (_, state) => RunScreen(
                  kind: RunKind.values.byName(state.uri.queryParameters['kind']!),
                  description: state.uri.queryParameters['set'] ?? '',
                  orSport: state.uri.queryParameters['sport'] == '1',
                ),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/progress', builder: (_, _) => const ProgressScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/plan',
            builder: (_, _) => const PlanBrowserScreen(),
            routes: [
              GoRoute(
                path: 'workout/:id',
                builder: (_, state) => WorkoutScreen(id: state.pathParameters['id']!),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
        ]),
      ],
    ),
  ],
);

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

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showDisclaimerOnce());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Rolls the date over (and with it the reminders) when the app returns.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.invalidate(todayProvider);
  }

  Future<void> _showDisclaimerOnce() async {
    if (ref.read(appSettingsProvider)[kDisclaimer] == '1' || !mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Before you start'),
        content: const Text(disclaimer),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('I understand')),
        ],
      ),
    );
    ref.read(appSettingsProvider.notifier).put(kDisclaimer, '1');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(reminderSchedulerProvider, (_, next) {
      if (next case AsyncError(:final error)) debugPrint('Reminders not scheduled: $error');
    });
    return Scaffold(
        body: widget.shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: widget.shell.currentIndex,
          onDestinationSelected: (i) => widget.shell.goBranch(i, initialLocation: i == widget.shell.currentIndex),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.today), label: 'Today'),
            NavigationDestination(icon: Icon(Icons.show_chart), label: 'Progress'),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'Plan'),
            NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
          ],
        ),
      );
  }
}

/// Shows a spinner while the plan loads and the validation errors if it is bad.
class PlanBuilder extends ConsumerWidget {
  const PlanBuilder({super.key, required this.builder});
  final Widget Function(BuildContext context, Plan plan) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(planProvider).when(
        data: (plan) => builder(context, plan),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => SafeArea(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('Plan could not be loaded', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            SelectableText('$e'),
          ]),
        ),
      );
}
