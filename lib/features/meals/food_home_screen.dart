import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/nav_state.dart';
import '../../app/providers.dart';
import '../../ui/ui.dart';
import '../food/recipes_view.dart';
import '../shopping/shopping_view.dart';
import 'meals_view.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
];

/// Food tab root (05 Food home): title, segmented control, the chosen view.
class FoodHomeScreen extends ConsumerWidget {
  const FoodHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seg = ref.watch(foodSegmentProvider);
    final d = ref.watch(todayProvider);
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.screen,
              AppSpace.m,
              AppSpace.screen,
              AppSpace.s,
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(child: Text('Food', style: t.headlineSmall)),
                    Text(
                      '${_days[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}',
                      style: t.labelSmall?.copyWith(color: c.muted),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.m),
                SegmentedControl<FoodSegment>(
                  options: const [
                    (value: FoodSegment.meals, label: 'Meals'),
                    (value: FoodSegment.recipes, label: 'Recipes'),
                    (value: FoodSegment.shopping, label: 'Shopping'),
                  ],
                  value: seg,
                  onChanged: ref.read(foodSegmentProvider.notifier).set,
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: switch (seg) {
            FoodSegment.meals => const MealsView(),
            FoodSegment.recipes => const RecipesView(),
            FoodSegment.shopping => const ShoppingView(),
          },
        ),
      ],
    );
  }
}
