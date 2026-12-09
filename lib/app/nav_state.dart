import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'routes.dart';

enum FoodSegment { meals, recipes, shopping }

class FoodSegmentNotifier extends Notifier<FoodSegment> {
  @override
  FoodSegment build() => FoodSegment.meals;
  void set(FoodSegment s) => state = s;
}

final foodSegmentProvider = NotifierProvider<FoodSegmentNotifier, FoodSegment>(
  FoodSegmentNotifier.new,
);

class SelectedTabNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void set(int i) => state = i;
}

/// Tab the pushed screen was opened from; the pill highlights it.
final selectedTabProvider = NotifierProvider<SelectedTabNotifier, int>(
  SelectedTabNotifier.new,
);

void selectFoodSegment(BuildContext context, FoodSegment s) =>
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(foodSegmentProvider.notifier).set(s);

/// The one cross-tab jump: Food tab with the Shopping segment selected.
void openShopping(BuildContext context, WidgetRef ref) {
  ref.read(foodSegmentProvider.notifier).set(FoodSegment.shopping);
  context.go(AppRoutes.food);
}
