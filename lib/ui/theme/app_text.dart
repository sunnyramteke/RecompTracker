import 'package:flutter/material.dart';

import 'app_colors.dart';

const _tabular = [FontFeature.tabularFigures()];

/// Tabular figures for any text whose digits change.
TextStyle? tabular(TextStyle? s) => s?.copyWith(fontFeatures: _tabular);

/// Manrope 700 is the only bundled weight (01 §Typography).
const kHeadingFont = 'Manrope';

/// Extra styles beyond [TextTheme]; `stepperValue` is `displayMedium`.
abstract final class AppText {
  static const statValue = TextStyle(
    fontFamily: kHeadingFont,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    fontFeatures: _tabular,
  );
  static const restTime = TextStyle(
    fontFamily: kHeadingFont,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    fontFeatures: _tabular,
  );

  /// Splash wordmark (08): Manrope 36, tight.
  static const wordmark = TextStyle(
    fontFamily: kHeadingFont,
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 1,
    letterSpacing: -0.5,
  );
  static TextStyle stepperValue(BuildContext c) =>
      Theme.of(c).textTheme.displayMedium!;
}

TextStyle _heading(double size, double height) => TextStyle(
  fontFamily: kHeadingFont,
  fontSize: size,
  fontWeight: FontWeight.w700,
  height: height,
  fontFeatures: _tabular,
);

TextTheme buildTextTheme(Brightness b, AppColors c) {
  final base = (b == Brightness.dark ? ThemeData.dark() : ThemeData.light())
      .textTheme
      .apply(bodyColor: c.ink, displayColor: c.ink);
  return base.copyWith(
    displayMedium: base.displayMedium?.merge(_heading(45, 1.0)),
    headlineSmall: base.headlineSmall?.merge(_heading(28, 1.15)),
    titleLarge: base.titleLarge?.merge(_heading(22, 1.2)),
    titleMedium: base.titleMedium?.merge(_heading(16, 1.3)),
    bodyLarge: base.bodyLarge?.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.5,
    ),
    bodyMedium: base.bodyMedium?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    labelLarge: base.labelLarge?.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),
    labelSmall: base.labelSmall?.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
    ),
  );
}
