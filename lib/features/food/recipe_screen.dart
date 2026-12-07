import 'package:flutter/material.dart';

/// Recipe cooking view (02 B, US-38). Route /food/recipe/:id, full screen.
class RecipeScreen extends StatelessWidget {
  const RecipeScreen(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text(id)));
}
