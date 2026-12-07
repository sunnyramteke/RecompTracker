import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/theme/app_theme.dart';
import 'package:recomp_tracker/ui/theme/theme_mode.dart';

DateTime ist(String hhmm) => DateTime.parse('2026-12-07T$hhmm:00+05:30');

void main() {
  test('auto is dark from 20:00 to 06:00 IST, otherwise system', () {
    expect(themeModeFor('auto', ist('19:59')), ThemeMode.system);
    expect(themeModeFor('auto', ist('20:00')), ThemeMode.dark);
    expect(themeModeFor('auto', ist('05:59')), ThemeMode.dark);
    expect(themeModeFor('auto', ist('06:00')), ThemeMode.system);
  });

  test('explicit and unknown settings', () {
    expect(themeModeFor('light', ist('22:00')), ThemeMode.light);
    expect(themeModeFor('dark', ist('12:00')), ThemeMode.dark);
    expect(themeModeFor(null, ist('22:00')), ThemeMode.system);
  });

  test('both themes carry accents and the type scale', () {
    for (final b in Brightness.values) {
      final t = buildTheme(b);
      expect(
        t.extension<AppAccents>(),
        b == Brightness.dark ? AppAccents.dark : AppAccents.light,
      );
      expect(t.textTheme.displayMedium?.fontSize, 45);
      expect(
        t.textTheme.displayMedium?.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(t.textTheme.labelSmall?.fontSize, 11);
    }
  });
}
