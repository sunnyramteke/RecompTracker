import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/theme/app_colors.dart';

Map<String, int> _read(String path) => {
  for (final m in RegExp(
    r'name="(\w+)">#([0-9A-Fa-f]{8})<',
  ).allMatches(File(path).readAsStringSync()))
    m[1]!: int.parse(m[2]!, radix: 16),
};

void main() {
  const res = 'android/app/src/main/res';
  for (final (dir, c) in [
    ('values', AppColors.light),
    ('values-night', AppColors.dark),
  ]) {
    test('widget_colors.xml in $dir matches AppColors', () {
      final Map<String, Color> want = {
        'widget_surface': c.surface,
        'widget_ink': c.ink,
        'widget_muted': c.muted,
        'widget_brand': c.brand,
        'widget_on_brand': c.onBrand,
        'widget_track': c.track,
        'widget_food': c.food,
        'widget_habits': c.habits,
        'widget_training': c.training,
      };
      final got = _read('$res/$dir/widget_colors.xml');
      expect(got.keys.toSet(), want.keys.toSet());
      want.forEach((k, v) => expect(got[k], v.toARGB32(), reason: k));
    });
  }
}
