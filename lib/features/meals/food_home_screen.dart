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

/// Food tab root (05 Food home): glass app bar with title and segmented
/// control over the chosen view.
class FoodHomeScreen extends ConsumerStatefulWidget {
  const FoodHomeScreen({super.key});

  @override
  ConsumerState<FoodHomeScreen> createState() => _FoodHomeState();
}

class _FoodHomeState extends ConsumerState<FoodHomeScreen> {
  // One per segment, so a controller never has two lists attached mid-switch.
  final _scroll = {for (final s in FoodSegment.values) s: ScrollController()};

  @override
  void dispose() {
    for (final c in _scroll.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seg = ref.watch(foodSegmentProvider);
    final d = ref.watch(todayProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        controller: _scroll[seg]!,
        title: 'Food',
        meta: Text('${_days[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48 + AppSpace.s),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.screen,
              0,
              AppSpace.screen,
              AppSpace.s,
            ),
            child: SegmentedControl<FoodSegment>(
              options: const [
                (value: FoodSegment.meals, label: 'Meals'),
                (value: FoodSegment.recipes, label: 'Recipes'),
                (value: FoodSegment.shopping, label: 'Shopping'),
              ],
              value: seg,
              onChanged: ref.read(foodSegmentProvider.notifier).set,
            ),
          ),
        ),
      ),
      // The views' ListViews take no controller; hand them this segment's.
      body: PrimaryScrollController(
        controller: _scroll[seg]!,
        automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
        child: switch (seg) {
          FoodSegment.meals => const MealsView(),
          FoodSegment.recipes => const RecipesView(),
          FoodSegment.shopping => const ShoppingView(),
        },
      ),
    );
  }
}

