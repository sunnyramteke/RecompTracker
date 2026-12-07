import 'package:flutter/material.dart';

/// Meal detail (02 A, US-38). Route /food/meal/:slot.
class MealDetailScreen extends StatelessWidget {
  const MealDetailScreen(this.slot, {super.key});
  final String slot;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text(slot)));
}
