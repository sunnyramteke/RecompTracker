import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text.dart';
import 'font_licences.dart';

export 'app_text.dart' show tabular; // kept for unmigrated callers

/// 01 Shape and spacing: scale 4, 6, 8, 10, 12, 16, 24, 32.
abstract final class AppSpace {
  static const double xs = 4, s = 8, m = 12, l = 16, xl = 24, xxl = 32;
  static const double s6 = 6, s10 = 10;
  static const double screen = 16, cardGap = 12;
}

/// 01 Shape: hero 20, card 16, button 12, chip 8, sheet 24 (top), pill 24.
abstract final class AppRadius {
  static const double card = 16, button = 12, chip = 8, sheet = 24;
  static const double hero = 20, pill = 24;
}

/// SPEC 08 Motion.
abstract final class AppMotion {
  static const fast = Duration(milliseconds: 150); // ticks, chips
  static const medium = Duration(milliseconds: 250); // cards
  static const slow = Duration(milliseconds: 400); // rings, charts
  static const curve = Curves.easeOutCubic;

  /// [d] unless the system asks for no animations.
  static Duration of(BuildContext context, Duration d) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;
}

/// Deprecated shim (US-62 removes): same shape as before, values from [AppColors].
@immutable
class AppAccents extends ThemeExtension<AppAccents> {
  const AppAccents({
    required this.training,
    required this.food,
    required this.habits,
    required this.success,
    required this.warning,
    required this.danger,
  });

  final Color training, food, habits, success, warning, danger;

  static const light = AppAccents(
    training: Color(0xFFDD4027),
    food: Color(0xFFBB7125),
    habits: Color(0xFF4F4086),
    success: Color(0xFF1A7444),
    warning: Color(0xFFBC892B),
    danger: Color(0xFF802626),
  );

  static const dark = AppAccents(
    training: Color(0xFFDD4027),
    food: Color(0xFFEEA78C),
    habits: Color(0xFFB5B1D8),
    success: Color(0xFF96D1AA),
    warning: Color(0xFFFDBF68),
    danger: Color(0xFFF58E84),
  );

  @override
  AppAccents copyWith({
    Color? training,
    Color? food,
    Color? habits,
    Color? success,
    Color? warning,
    Color? danger,
  }) => AppAccents(
    training: training ?? this.training,
    food: food ?? this.food,
    habits: habits ?? this.habits,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
  );

  @override
  AppAccents lerp(AppAccents? other, double t) => other == null
      ? this
      : AppAccents(
          training: Color.lerp(training, other.training, t)!,
          food: Color.lerp(food, other.food, t)!,
          habits: Color.lerp(habits, other.habits, t)!,
          success: Color.lerp(success, other.success, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          danger: Color.lerp(danger, other.danger, t)!,
        );
}

extension AppThemeX on BuildContext {
  AppAccents get accents => Theme.of(this).extension<AppAccents>()!;
}

ThemeData buildTheme(Brightness b) {
  registerFontLicences();
  final c = b == Brightness.dark ? AppColors.dark : AppColors.light;
  final scheme = c.toScheme(b);
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: c.bg,
  );
  return base.copyWith(
    textTheme: buildTextTheme(b, c),
    extensions: [c, b == Brightness.dark ? AppAccents.dark : AppAccents.light],
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
    ),
  );
}
