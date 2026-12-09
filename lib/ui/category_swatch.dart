import 'package:flutter/material.dart';

import 'theme/app_colors.dart';

enum SwatchCategory { training, food, habits }

/// 01 Category swatch: 8 x 8 dp square, radius 2, left of an item title.
/// [color] overrides the fill (e.g. `onBrand` inside a brand-filled card).
class CategorySwatch extends StatelessWidget {
  const CategorySwatch(this.category, {super.key, this.color});
  final SwatchCategory category;
  final Color? color;

  /// Swatch fill per category (food uses its tint).
  static Color fillOf(AppColors c, SwatchCategory k) => switch (k) {
    SwatchCategory.training => c.training,
    SwatchCategory.food => c.foodTint,
    SwatchCategory.habits => c.habits,
  };

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color ?? fillOf(AppColors.of(context), category),
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}
