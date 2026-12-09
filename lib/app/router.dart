import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../engine/running.dart';
import '../features/checkin/checkin_screen.dart';
import '../features/daily_log/daily_log_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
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
import '../features/splash/splash_screen.dart';
import '../features/today/today_screen.dart';
import '../features/train/session_summary_route.dart';
import '../features/train/train_screen.dart';
import '../features/workout/workout_player.dart';
import '../ui/theme/app_theme.dart';
import 'nav_state.dart';
import 'routes.dart';

/// Kinetic-style layers (00_INDEX §Navigation): the root navigator holds the
/// splash, the dashboard (tab roots + pill) and every pushed screen on top of
/// it, so a pushed screen covers the pill.
final _rootKey = GlobalKey<NavigatorState>();

/// Screen pushed over the dashboard: full screen, no pill.
GoRoute _pushed(
  String path,
  Widget Function(BuildContext, GoRouterState) builder, {
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  parentNavigatorKey: _rootKey,
  builder: builder,
  routes: routes,
);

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
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
    StatefulShellRoute.indexedStack(
      // 08 Splash: the dashboard arrives with a 150 ms cross-fade.
      pageBuilder: (_, state, shell) => CustomTransitionPage(
        key: state.pageKey,
        transitionDuration: AppMotion.fast,
        child: DashboardScreen(shell: shell),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.today,
              builder: (_, _) => const TodayScreen(),
              routes: [
                _pushed(
                  'workout/:token',
                  (_, s) => WorkoutPlayer(token: s.pathParameters['token']!),
                ),
                _pushed(
                  'run',
                  (_, s) => RunScreen(
                    kind: RunKind.values.byName(s.uri.queryParameters['kind']!),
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
                _pushed(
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
                  (_, s) => DailyLogScreen(date: s.uri.queryParameters['date']),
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
                  routes: [_pushed('craving', (_, _) => const CravingScreen())],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
