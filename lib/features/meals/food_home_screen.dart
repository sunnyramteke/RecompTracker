import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/nav_state.dart';
import '../food/recipes_view.dart';
import '../shopping/shopping_view.dart';
import 'meals_screen.dart';

/// Stub (US-63): Food tab root; US-70 replaces the body with the 05 layout.
class FoodHomeScreen extends ConsumerWidget {
  const FoodHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seg = ref.watch(foodSegmentProvider);
    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: SegmentedButton<FoodSegment>(
            segments: [
              for (final s in FoodSegment.values)
                ButtonSegment(value: s, label: Text(s.name)),
            ],
            selected: {seg},
            onSelectionChanged: (v) =>
                ref.read(foodSegmentProvider.notifier).set(v.first),
          ),
        ),
        Expanded(
          child: switch (seg) {
            FoodSegment.meals => const MealsScreen(),
            FoodSegment.recipes => const RecipesView(),
            FoodSegment.shopping => const ShoppingView(),
          },
        ),
      ],
    );
  }
}
