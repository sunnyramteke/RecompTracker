import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'recipe_list_screen.dart';

/// Stub (US-63): Recipes segment of Food home; US-71 fills it.
class RecipesView extends ConsumerWidget {
  const RecipesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      const RecipeListScreen();
}
