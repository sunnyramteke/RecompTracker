import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text.dart';
import 'font_licences.dart';
import 'overlay_theme.dart';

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

ThemeData buildTheme(Brightness b) {
  registerFontLicences();
  final c = b == Brightness.dark ? AppColors.dark : AppColors.light;
  final scheme = c.toScheme(b);
  final ov = buildOverlayThemes(b, c);
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: c.bg,
  );
  return base.copyWith(
    textTheme: buildTextTheme(b, c),
    extensions: [c],
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) =>
          const Icon(Icons.arrow_back_ios_new_rounded),
    ),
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
    bottomSheetTheme: ov.sheet,
    snackBarTheme: ov.snackBar,
    dialogTheme: ov.dialog,
  );
}
