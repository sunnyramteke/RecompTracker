import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show FontLoader;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/theme/app_colors.dart';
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
      expect(
        t.extension<AppColors>(),
        b == Brightness.dark ? AppColors.dark : AppColors.light,
      );
      expect(t.scaffoldBackgroundColor, t.extension<AppColors>()!.bg);
      expect(t.textTheme.titleLarge?.fontFamily, 'Manrope');
      expect(t.textTheme.titleLarge?.fontWeight, FontWeight.w700);
      expect(t.textTheme.bodyMedium?.fontSize, 15);
      expect(t.textTheme.displayMedium?.fontSize, 45);
      expect(
        t.textTheme.displayMedium?.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(t.textTheme.labelSmall?.fontSize, 11);
    }
  });

  testWidgets('tabular figures: "11:11" is as wide as "08:88"', (tester) async {
    final font = FontLoader('Manrope')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File('assets/fonts/Manrope-Bold.ttf').readAsBytesSync(),
          ),
        ),
      );
    await font.load();
    final style = buildTheme(Brightness.light).textTheme.headlineSmall!;
    Future<Size> size(String s) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: Text(s, key: ValueKey(s), style: style),
          ),
        ),
      );
      return tester.getSize(find.byKey(ValueKey(s)));
    }

    expect((await size('11:11')).width, (await size('08:88')).width);
  });
}
