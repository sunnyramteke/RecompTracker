import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/theme/app_colors.dart';

double _lin(double v) =>
    v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
double _lum(Color c) =>
    0.2126 * _lin(c.r) + 0.7152 * _lin(c.g) + 0.0722 * _lin(c.b);
double ratio(Color a, Color b) {
  final x = _lum(a), y = _lum(b);
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

/// [fg] over [bg] when fg is translucent.
Color over(Color fg, Color bg) => Color.alphaBlend(fg, bg);

void main() {
  for (final (name, t) in [
    ('light', AppColors.light),
    ('dark', AppColors.dark),
  ]) {
    final glass = over(t.glassTint, t.bg);
    final text = <String, (Color, Color)>{
      'ink/bg': (t.ink, t.bg),
      'ink/surface': (t.ink, t.surface),
      'ink/surface2': (t.ink, t.surface2),
      'muted/bg': (t.muted, t.bg),
      'muted/surface': (t.muted, t.surface),
      'muted/surface2': (t.muted, t.surface2),
      'onBrand/brand': (t.onBrand, t.brand),
      'brand/surface': (t.brand, t.surface),
      'brand/bg': (t.brand, t.bg),
      'foodText/surface': (t.foodText, t.surface),
      'habits/surface': (t.habits, t.surface),
      'success/surface': (t.success, t.surface),
      'danger/surface': (t.danger, t.surface),
      'onSuccess/success': (t.onSuccess, t.success),
      'onDanger/danger': (t.onDanger, t.danger),
      'ink/glass': (t.ink, glass),
      'muted/glass': (t.muted, glass),
      'brand/glass': (t.brand, glass),
      'week': (t.onBadgeWeek, t.badgeWeek),
      'deload': (t.onBadgeDeload, t.badgeDeload),
      'light day': (t.onBadgeLight, t.badgeLight),
      'maintenance': (t.onBadgeMaintenance, t.badgeMaintenance),
      'best': (t.onBadgeBest, t.badgeBest),
    };
    final graphics = <String, (Color, Color)>{
      'training/surface': (t.training, t.surface),
      'food/surface': (t.food, t.surface),
      'habits/surface': (t.habits, t.surface),
      'brand/surface': (t.brand, t.surface),
      'success/surface': (t.success, t.surface),
      'warning/surface': (t.warning, t.surface),
      // foodTint swatch is 2.1:1 on white in light (spec hex); the swatch sits beside text, not alone.
    };
    test('$name text pairs >= 4.5:1', () {
      text.forEach(
        (k, p) =>
            expect(ratio(p.$1, p.$2), greaterThanOrEqualTo(4.5), reason: k),
      );
    });
    test('$name graphics pairs >= 3:1', () {
      graphics.forEach(
        (k, p) =>
            expect(ratio(p.$1, p.$2), greaterThanOrEqualTo(3.0), reason: k),
      );
    });
  }

  test('Red Orange is never a text or badge colour (4.34:1 with white)', () {
    expect(
      ratio(AppColors.light.training, const Color(0xFFFFFFFF)),
      lessThan(4.5),
    );
  });
}
