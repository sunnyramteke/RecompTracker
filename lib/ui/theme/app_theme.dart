import 'package:flutter/material.dart';

/// SPEC 08 Spacing: scale 4, 8, 12, 16, 24, 32.
abstract final class AppSpace {
  static const double xs = 4, s = 8, m = 12, l = 16, xl = 24, xxl = 32;
  static const double screen = 16, cardGap = 12;
}

/// SPEC 08 Shape: cards 16, buttons 12, chips 8, bottom sheets 24 (top).
abstract final class AppRadius {
  static const double card = 16, button = 12, chip = 8, sheet = 24;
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

/// Colours that Material's [ColorScheme] has no slot for (SPEC 08 Theme).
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
    training: Color(0xFF3D5AFE),
    food: Color(0xFFF57C00),
    habits: Color(0xFF7B1FA2),
    success: Color(0xFF2E7D32),
    warning: Color(0xFFED6C02),
    danger: Color(0xFFC62828),
  );

  static const dark = AppAccents(
    training: Color(0xFF8C9EFF),
    food: Color(0xFFFFB74D),
    habits: Color(0xFFCE93D8),
    success: Color(0xFF81C784),
    warning: Color(0xFFFFB74D),
    danger: Color(0xFFEF9A9A),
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

const seedColor = Color(0xFF2E7D6B);

const _tabular = [FontFeature.tabularFigures()];

/// Tabular figures for any text whose digits change (SPEC 08 Typography).
TextStyle? tabular(TextStyle? s) => s?.copyWith(fontFeatures: _tabular);

TextTheme _textTheme(TextTheme base) => base.copyWith(
  displayMedium: base.displayMedium?.copyWith(
    fontSize: 45,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  ),
  headlineSmall: base.headlineSmall?.copyWith(
    fontSize: 24,
    fontWeight: FontWeight.w600,
  ),
  titleMedium: base.titleMedium?.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  ),
  bodyLarge: base.bodyLarge?.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  ),
  labelLarge: base.labelLarge?.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500,
  ),
  labelSmall: base.labelSmall?.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w500,
  ),
);

ThemeData buildTheme(Brightness b) {
  final scheme = ColorScheme.fromSeed(seedColor: seedColor, brightness: b);
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  return base.copyWith(
    textTheme: _textTheme(base.textTheme),
    extensions: [b == Brightness.dark ? AppAccents.dark : AppAccents.light],
    cardTheme: CardThemeData(
      color: scheme.surfaceContainer,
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
