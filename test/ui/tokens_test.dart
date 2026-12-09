import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/theme/app_colors.dart';
import 'package:recomp_tracker/ui/theme/app_theme.dart';

Color c(int rgb, [double a = 1]) => Color(rgb).withValues(alpha: a);

void main() {
  test('light tokens match 01 §Tokens', () {
    const t = AppColors.light;
    expect(t.bg, c(0xFDF1E6).withValues(alpha: 1));
    expect(
      [
        t.bg,
        t.surface,
        t.surface2,
        t.ink,
        t.muted,
        t.brand,
        t.onBrand,
      ].map((x) => x.toARGB32()),
      [
        0xFFFDF1E6,
        0xFFFFFFFF,
        0xFFFCEBDA,
        0xFF111314,
        0xFF547076,
        0xFF1C4286,
        0xFFFFFFFF,
      ],
    );
    expect(
      [
        t.training,
        t.food,
        t.foodTint,
        t.foodText,
        t.habits,
        t.success,
        t.onSuccess,
        t.warning,
        t.danger,
        t.onDanger,
        t.track,
        t.hairline,
      ].map((x) => x.toARGB32()),
      [
        0xFFDD4027,
        0xFFBB7125,
        0xFFF3A257,
        0xFF7C4226,
        0xFF4F4086,
        0xFF1A7444,
        0xFFFFFFFF,
        0xFFBC892B,
        0xFF802626,
        0xFFFFFFFF,
        0xFFF0E6DC,
        0xFFE3D3C3,
      ],
    );
    expect(t.glassTint.toARGB32() & 0xFFFFFF, 0xFFFFFF);
    expect(t.glassTint.a, closeTo(0.85, 0.005));
    expect(t.glassEdge.a, closeTo(0.70, 0.005));
  });

  test('dark tokens match 01 §Tokens', () {
    const t = AppColors.dark;
    expect(
      [
        t.bg,
        t.surface,
        t.surface2,
        t.ink,
        t.muted,
        t.brand,
        t.onBrand,
      ].map((x) => x.toARGB32()),
      [
        0xFF081428,
        0xFF0C1C38,
        0xFF10264E,
        0xFFFADABC,
        0xFF97ACC8,
        0xFFF3A257,
        0xFF111314,
      ],
    );
    expect(
      [
        t.training,
        t.food,
        t.foodTint,
        t.foodText,
        t.habits,
        t.success,
        t.onSuccess,
        t.warning,
        t.danger,
        t.onDanger,
        t.track,
      ].map((x) => x.toARGB32()),
      [
        0xFFDD4027,
        0xFFEEA78C,
        0xFFEEA78C,
        0xFFEEA78C,
        0xFFB5B1D8,
        0xFF96D1AA,
        0xFF111314,
        0xFFFDBF68,
        0xFFF58E84,
        0xFF111314,
        0xFF1B2C4A,
      ],
    );
    // 15% alpha is 0x26 (38/255 = 0.149), within one step of 0.15.
    expect(t.hairline.toARGB32() & 0xFFFFFF, 0xFADABC);
    expect(t.hairline.a, closeTo(0.15, 0.005));
    expect(t.glassEdge.a, closeTo(0.15, 0.005));
    expect(t.glassTint.toARGB32() & 0xFFFFFF, 0x0C1C38);
    expect(t.glassTint.a, closeTo(0.85, 0.005));
  });

  test('badge colours match 01 §Badges', () {
    const l = AppColors.light, d = AppColors.dark;
    int v(Color x) => x.toARGB32();
    expect(
      [v(l.badgeWeek), v(l.onBadgeWeek), v(d.badgeWeek), v(d.onBadgeWeek)],
      [0xFF1C4286, 0xFFFFFFFF, 0xFFF3A257, 0xFF111314],
    );
    expect(
      [v(l.badgeDeload), v(l.onBadgeDeload), v(d.badgeDeload)],
      [0xFFBC892B, 0xFF111314, 0xFFFDBF68],
    );
    expect(
      [v(l.badgeLight), v(l.onBadgeLight), v(d.badgeLight)],
      [0xFFA84222, 0xFFFFFFFF, 0xFFF48067],
    );
    expect(
      [v(l.badgeMaintenance), v(l.onBadgeMaintenance), v(d.badgeMaintenance)],
      [0xFFBB7125, 0xFF111314, 0xFFEEA78C],
    );
    expect(
      [v(l.badgeBest), v(l.onBadgeBest), v(d.badgeBest)],
      [0xFF1A7444, 0xFFFFFFFF, 0xFF96D1AA],
    );
  });

  test('AppAccents shim equals AppColors', () {
    for (final (a, k) in [
      (AppAccents.light, AppColors.light),
      (AppAccents.dark, AppColors.dark),
    ]) {
      expect(
        [a.training, a.food, a.habits, a.success, a.warning, a.danger],
        [k.training, k.food, k.habits, k.success, k.warning, k.danger],
      );
    }
  });

  test('lerp and copyWith keep every field', () {
    expect(AppColors.light.lerp(AppColors.dark, 0).bg, AppColors.light.bg);
    expect(
      AppColors.light.lerp(AppColors.dark, 1).badgeBest,
      AppColors.dark.badgeBest,
    );
    expect(
      AppColors.light.copyWith(brand: const Color(0xFF000000)).brand,
      const Color(0xFF000000),
    );
  });
}
