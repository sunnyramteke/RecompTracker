import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/checkin/checkin_screen.dart';
import '../features/daily_log/daily_log_screen.dart';
import '../features/exercise/exercise_guide.dart';
import '../features/exercise/exercise_library_screen.dart';
import '../features/food/batch_cook_screen.dart';
import '../features/food/meal_detail_screen.dart';
import '../features/food/recipe_list_screen.dart';
import '../features/food/recipe_screen.dart';
import '../features/habits/craving_screen.dart';
import '../features/shopping/have_at_home_screen.dart';
import '../features/shopping/shopping_screen.dart';
import '../features/habits/smoking_screen.dart';
import '../features/meals/meals_screen.dart';
import '../features/more/more_screen.dart';
import '../features/plan_browser/plan_browser_screen.dart';
import '../engine/running.dart';
import '../features/progress/progress_screen.dart';
import '../features/run/run_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/today/today_screen.dart';
import '../features/train/train_screen.dart';
import '../features/workout/workout_player.dart';
import '../notifications/notifications.dart';
import '../plan/plan.dart';
import '../ui/ui.dart';
import 'db_providers.dart';
import 'providers.dart';

const disclaimer =
    'This app follows a general plan and does not replace your doctor.';

final _rootKey = GlobalKey<NavigatorState>();

final router = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/today',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/today',
              builder: (_, _) => const TodayScreen(),
              routes: [
                // Full screen: no bottom bar; back returns to the same tab.
                GoRoute(
                  path: 'workout/:token',
                  parentNavigatorKey: _rootKey,
                  builder: (_, state) =>
                      WorkoutPlayer(token: state.pathParameters['token']!),
                ),
                GoRoute(
                  path: 'run',
                  parentNavigatorKey: _rootKey,
                  builder: (_, state) => RunScreen(
                    kind: RunKind.values.byName(
                      state.uri.queryParameters['kind']!,
                    ),
                    description: state.uri.queryParameters['set'] ?? '',
                    orSport: state.uri.queryParameters['sport'] == '1',
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/train',
              builder: (_, _) => const TrainScreen(),
              routes: [
                GoRoute(
                  path: 'exercises',
                  builder: (_, _) => const ExerciseLibraryScreen(),
                  routes: [
                    GoRoute(
                      path: ':id',
                      builder: (_, state) =>
                          ExerciseGuideScreen(id: state.pathParameters['id']!),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'workout/:id',
                  builder: (_, state) =>
                      WorkoutScreen(id: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/food',
              builder: (_, _) => const MealsScreen(),
              routes: [
                GoRoute(
                  path: 'meal/:slot',
                  builder: (_, state) =>
                      MealDetailScreen(state.pathParameters['slot']!),
                ),
                GoRoute(
                  path: 'recipe/:id',
                  parentNavigatorKey: _rootKey, // cooking view: full screen
                  builder: (_, state) =>
                      RecipeScreen(state.pathParameters['id']!),
                ),
                GoRoute(
                  path: 'recipes',
                  builder: (_, _) => const RecipeListScreen(),
                ),
                GoRoute(
                  path: 'batch',
                  builder: (_, _) => const BatchCookScreen(),
                ),
                GoRoute(
                  path: 'shopping',
                  builder: (_, _) => const ShoppingScreen(),
                  routes: [
                    GoRoute(
                      path: 'have',
                      builder: (_, _) => const HaveAtHomeScreen(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/progress',
              builder: (_, _) => const ProgressScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/more',
              builder: (_, _) => const MoreScreen(),
              routes: [
                GoRoute(
                  path: 'log',
                  builder: (_, state) =>
                      DailyLogScreen(date: state.uri.queryParameters['date']),
                ),
                GoRoute(
                  path: 'smoking',
                  builder: (_, _) => const SmokingScreen(),
                  routes: [
                    GoRoute(
                      path: 'craving',
                      parentNavigatorKey: _rootKey, // full screen
                      builder: (_, _) => const CravingScreen(),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'checkin',
                  builder: (_, _) => const CheckInScreen(),
                ),
                GoRoute(
                  path: 'plan',
                  builder: (_, _) => const PlanBrowserScreen(),
                  routes: [
                    GoRoute(
                      path: 'workout/:id',
                      builder: (_, state) =>
                          WorkoutScreen(id: state.pathParameters['id']!),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'settings',
                  builder: (_, _) => const SettingsScreen(),
                ),
              ],
            ),
          ],
        ),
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

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.read(contentProvider); // load + validate bundled content at start-up
    _closeStale();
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
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(todayProvider);
      ref.invalidate(nowProvider); // Next Up re-evaluates on resume
      _closeStale();
    }
  }

  /// A session idle for 4 h is closed with the sets logged so far (05).
  void _closeStale() => ref
      .read(databaseProvider)
      .closeStaleSessions(ref.read(clockProvider).now())
      .catchError((Object e) {
        debugPrint('Close stale sessions: $e');
        return 0;
      });

  Future<void> _showDisclaimerOnce() async {
    if (ref.read(appSettingsProvider)[kDisclaimer] == '1' || !mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Before you start'),
        content: const Text(disclaimer),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('I understand'),
          ),
        ],
      ),
    );
    ref.read(appSettingsProvider.notifier).put(kDisclaimer, '1');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(reminderSchedulerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        debugPrint('Reminders not scheduled: $error');
      }
    });
    final pad = MediaQuery.of(context).padding;
    // Content gets the pill clearance as bottom padding so the last item clears it.
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(padding: pad.copyWith(bottom: 84 + pad.bottom)),
              child: widget.shell,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: PillNavBar(
              selectedIndex: widget.shell.currentIndex,
              onSelected: (i) => widget.shell.goBranch(
                i,
                initialLocation: i == widget.shell.currentIndex,
              ),
            ),
          ),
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
