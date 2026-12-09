import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../engine/running.dart';
import '../features/checkin/checkin_screen.dart';
import '../features/daily_log/daily_log_screen.dart';
import '../features/exercise/exercise_guide.dart';
import '../features/exercise/exercise_library_screen.dart';
import '../features/food/batch_cook_screen.dart';
import '../features/food/meal_detail_screen.dart';
import '../features/food/recipe_screen.dart';
import '../features/habits/craving_screen.dart';
import '../features/habits/habits_history_screen.dart';
import '../features/habits/smoking_screen.dart';
import '../features/meals/food_home_screen.dart';
import '../features/more/more_screen.dart';
import '../features/plan_browser/plan_browser_screen.dart';
import '../features/progress/chart_screen.dart';
import '../features/progress/past_summaries_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/run/run_log_screen.dart';
import '../features/run/run_screen.dart';
import '../features/settings/about_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shopping/have_at_home_screen.dart';
import '../features/today/today_screen.dart';
import '../features/train/session_summary_route.dart';
import '../features/train/train_screen.dart';
import '../features/workout/workout_player.dart';
import 'app.dart';
import 'nav_state.dart';
import 'routes.dart';

/// Layers: root navigator (full-screen flows, modals) > app navigator
/// (shell with the pill; tab roots and pushed screens) (00_INDEX §Navigation).
final _rootKey = GlobalKey<NavigatorState>();
final _appKey = GlobalKey<NavigatorState>();

/// Pushed screen above the tab roots; the pill stays visible.
GoRoute _pushed(
  String path,
  Widget Function(BuildContext, GoRouterState) builder, {
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  parentNavigatorKey: _appKey,
  builder: builder,
  routes: routes,
);

/// Full-screen flow: no pill.
GoRoute _full(
  String path,
  Widget Function(BuildContext, GoRouterState) builder,
) => GoRoute(path: path, parentNavigatorKey: _rootKey, builder: builder);

/// Redirect that selects a Food segment (the screens became segments).
GoRoute _segment(String path, FoodSegment seg) => GoRoute(
  path: path,
  redirect: (context, _) {
    selectFoodSegment(context, seg);
    return AppRoutes.food;
  },
);

final router = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: AppRoutes.today,
  routes: [
    ShellRoute(
      navigatorKey: _appKey,
      builder: (_, _, child) => AppShell(child: child),
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => _TabHost(shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.today,
                  builder: (_, _) => const TodayScreen(),
                  routes: [
                    _full(
                      'workout/:token',
                      (_, s) => WorkoutPlayer(token: s.pathParameters['token']!),
                    ),
                    _full(
                      'run',
                      (_, s) => RunScreen(
                        kind: RunKind.values.byName(
                          s.uri.queryParameters['kind']!,
                        ),
                        description: s.uri.queryParameters['set'] ?? '',
                        orSport: s.uri.queryParameters['sport'] == '1',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.train,
                  builder: (_, _) => const TrainScreen(),
                  routes: [
                    _pushed(
                      'exercises',
                      (_, _) => const ExerciseLibraryScreen(),
                      routes: [
                        _pushed(
                          ':id',
                          (_, s) =>
                              ExerciseGuideScreen(id: s.pathParameters['id']!),
                        ),
                      ],
                    ),
                    _pushed(
                      'workout/:id',
                      (_, s) => WorkoutScreen(id: s.pathParameters['id']!),
                    ),
                    _pushed('run', (_, _) => const RunLogScreen()),
                    _pushed(
                      'summary/:sessionId',
                      (_, s) => SessionSummaryRoute(
                        sessionId: int.parse(s.pathParameters['sessionId']!),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.food,
                  builder: (_, _) => const FoodHomeScreen(),
                  routes: [
                    _pushed(
                      'meal/:slot',
                      (_, s) => MealDetailScreen(s.pathParameters['slot']!),
                    ),
                    _pushed('batch', (_, _) => const BatchCookScreen()),
                    _pushed('shopping/have', (_, _) => const HaveAtHomeScreen()),
                    _full(
                      'recipe/:id',
                      (_, s) => RecipeScreen(s.pathParameters['id']!),
                    ),
                    _segment('recipes', FoodSegment.recipes),
                    _segment('shopping', FoodSegment.shopping),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.progress,
                  builder: (_, _) => const ProgressScreen(),
                  routes: [
                    _pushed(
                      'chart/:metric',
                      (_, s) => ChartScreen(metric: s.pathParameters['metric']!),
                    ),
                    _pushed('summaries', (_, _) => const PastSummariesScreen()),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.more,
                  builder: (_, _) => const MoreScreen(),
                  routes: [
                    _pushed(
                      'log',
                      (_, s) =>
                          DailyLogScreen(date: s.uri.queryParameters['date']),
                    ),
                    _pushed('checkin', (_, _) => const CheckInScreen()),
                    _pushed('history', (_, _) => const HabitsHistoryScreen()),
                    _pushed(
                      'plan',
                      (_, _) => const PlanBrowserScreen(),
                      routes: [
                        _pushed(
                          'workout/:id',
                          (_, s) => WorkoutScreen(id: s.pathParameters['id']!),
                        ),
                      ],
                    ),
                    _pushed('settings', (_, _) => const SettingsScreen()),
                    _pushed('about', (_, _) => const AboutScreen()),
                    _pushed(
                      'smoking',
                      (_, _) => const SmokingScreen(),
                      routes: [_full('craving', (_, _) => const CravingScreen())],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Reports the active tab so the pill (outside the tab shell) highlights the
/// tab a pushed screen was opened from.
class _TabHost extends ConsumerWidget {
  const _TabHost(this.shell);
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final i = shell.currentIndex;
    if (ref.read(selectedTabProvider) != i) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(selectedTabProvider.notifier).set(i),
      );
    }
    return shell;
  }
}
