import 'package:flutter/widgets.dart';

import '../ui/pill_nav_bar.dart';

/// Space a scrollable body needs below it so the last item clears the pill.
double kNavClearance(BuildContext context) => pillClearance(context);

/// Every route path in the app (US-63). Features never write path literals.
abstract final class AppRoutes {
  /// Start-up screen (08); leaves with go(today), so back never returns to it.
  static const splash = '/splash';

  static const today = '/today';
  static const train = '/train';
  static const food = '/food';
  static const progress = '/progress';
  static const more = '/more';

  /// Tab roots in PillNavBar order.
  static const tabs = [today, train, food, progress, more];

  static String todayWorkout(String token) => '/today/workout/$token';
  static String todayRun(Map<String, String> query) =>
      Uri(path: '/today/run', queryParameters: query).toString();

  static const exercises = '/train/exercises';
  static String exercise(String id) => '/train/exercises/$id';
  static String trainWorkout(String id) => '/train/workout/$id';
  static const trainRun = '/train/run';
  static String trainSummary(int sessionId) => '/train/summary/$sessionId';

  static String foodMeal(String slot) => '/food/meal/$slot';
  static const foodBatch = '/food/batch';
  static const foodHave = '/food/shopping/have';
  static String foodRecipe(String id) => '/food/recipe/$id';
  static const foodRecipes = '/food/recipes'; // redirect: Recipes segment
  static const foodShopping = '/food/shopping'; // redirect: Shopping segment

  /// [metric]: weight waist lifts cigarettes steps sleep water.
  static String chart(String metric) => '/progress/chart/$metric';
  static const summaries = '/progress/summaries';

  static String log([String? date]) =>
      date == null ? '/more/log' : '/more/log?date=$date';
  static const checkin = '/more/checkin';
  static const history = '/more/history';
  static const plan = '/more/plan';
  static String planWorkout(String id) => '/more/plan/workout/$id';
  static const settings = '/more/settings';
  static const about = '/more/about';
  static const smoking = '/more/smoking';
  static const craving = '/more/smoking/craving';
}
