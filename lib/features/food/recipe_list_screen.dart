import 'package:flutter/material.dart';

/// Recipe list (02 C, US-39). Route /food/recipes.
class RecipeListScreen extends StatelessWidget {
  const RecipeListScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('Recipes')));
}
