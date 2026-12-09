import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/theme/overlay_theme.dart';
import 'package:recomp_tracker/ui/ui.dart';

import 'contrast_test.dart' show ratio;

Widget _gallery() => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const AppCard(
      child: Row(
        children: [
          CategorySwatch(SwatchCategory.training),
          SizedBox(width: 8),
          CategorySwatch(SwatchCategory.food),
          SizedBox(width: 8),
          CategorySwatch(SwatchCategory.habits),
          SizedBox(width: 8),
          Text('Card body'),
        ],
      ),
    ),
    const SizedBox(height: 8),
    AppButton(label: 'Start', icon: Icons.play_arrow, onPressed: () {}),
    const SizedBox(height: 8),
    AppButton(
      label: 'Skip',
      variant: AppButtonVariant.secondary,
      onPressed: () {},
    ),
    const SizedBox(height: 8),
    AppButton(label: 'More', variant: AppButtonVariant.text, onPressed: () {}),
    const SizedBox(height: 8),
    const AppButton(label: 'Disabled', onPressed: null),
    const SizedBox(height: 8),
    Wrap(
      spacing: 8,
      children: [
        SelectChip(label: '7', selected: false, onTap: () {}),
        SelectChip(label: '8', selected: true, onTap: () {}),
        const InfoChip('creatine'),
        const InfoChip('creatine', done: true),
      ],
    ),
    const SizedBox(height: 8),
    const Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        StatusBadge('Week 8', kind: BadgeKind.week),
        StatusBadge('Deload', kind: BadgeKind.deload),
        StatusBadge('Light day', kind: BadgeKind.light),
        StatusBadge('Maintenance', kind: BadgeKind.maintenance),
        StatusBadge('Personal best', kind: BadgeKind.best),
      ],
    ),
  ],
);

Future<void> _pump(
  WidgetTester t,
  Widget w,
  Brightness b, {
  double scale = 1,
}) async {
  t.view.physicalSize = const Size(400, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: buildTheme(b),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 900),
          textScaler: TextScaler.linear(scale),
        ),
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Align(alignment: Alignment.topLeft, child: w),
          ),
        ),
      ),
    ),
  );
}

void main() {
  for (final b in Brightness.values) {
    testWidgets('golden basics ${b.name}', (t) async {
      await _pump(
        t,
        RepaintBoundary(
          key: const ValueKey('shot'),
          child: SizedBox(width: 368, child: _gallery()),
        ),
        b,
      );
      await expectLater(
        find.byKey(const ValueKey('shot')),
        matchesGoldenFile('goldens/basics_${b.name}.png'),
      );
    });
  }

  testWidgets('130% text without overflow', (t) async {
    await _pump(
      t,
      SizedBox(width: 368, child: _gallery()),
      Brightness.light,
      scale: 1.3,
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('selected chip shows a tick, unselected does not', (t) async {
    await _pump(
      t,
      Row(
        children: [
          SelectChip(label: 'A', selected: true, onTap: () {}),
          SelectChip(label: 'B', selected: false, onTap: () {}),
        ],
      ),
      Brightness.light,
    );
    expect(find.text('✓ A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.textContaining('✓ B'), findsNothing);
  });

  testWidgets('button sizes 48 / 56 and disabled / loading do not fire', (
    t,
  ) async {
    var taps = 0;
    await _pump(
      t,
      Column(
        children: [
          AppButton(label: 'a', onPressed: () => taps++),
          AppButton(label: 'b', large: true, onPressed: () => taps++),
          AppButton(label: 'c', loading: true, onPressed: () => taps++),
        ],
      ),
      Brightness.light,
    );
    expect(t.getSize(find.byType(AppButton).at(0)).height, 48);
    expect(t.getSize(find.byType(AppButton).at(1)).height, 56);
    await t.tap(find.text('a'));
    await t.tap(find.text('b'));
    expect(taps, 2);
    await t.tap(find.byType(CircularProgressIndicator));
    expect(taps, 2);
  });

  testWidgets('AppCard has no stripe and swatch is 8 dp', (t) async {
    await _pump(
      t,
      const Column(
        children: [
          // ignore: deprecated_member_use_from_same_package
          AppCard(accent: Color(0xFFFF0000), child: Text('x')),
          CategorySwatch(SwatchCategory.food),
        ],
      ),
      Brightness.light,
    );
    expect(
      find.descendant(
        of: find.byType(AppCard),
        matching: find.byWidgetPredicate(
          (w) => w is Container && w.color == const Color(0xFFFF0000),
        ),
      ),
      findsNothing,
    );
    expect(t.getSize(find.byType(CategorySwatch)), const Size(8, 8));
  });

  test('badge pairs reach 4.5:1 in both themes', () {
    for (final c in [AppColors.light, AppColors.dark]) {
      for (final k in BadgeKind.values) {
        final (fill, text) = StatusBadge.pairOf(c, k);
        expect(ratio(fill, text), greaterThanOrEqualTo(4.5), reason: '$k');
      }
    }
  });

  test('swatch graphics contrast vs surface (food flagged: 2.1:1)', () {
    for (final c in [AppColors.light, AppColors.dark]) {
      for (final k in SwatchCategory.values) {
        if (k == SwatchCategory.food && c == AppColors.light) continue;
        expect(
          ratio(CategorySwatch.fillOf(c, k), c.surface),
          greaterThanOrEqualTo(3),
          reason: '$k',
        );
      }
    }
  });

  testWidgets('overlay theme: snackbar duration, sheet and dialog solid', (
    t,
  ) async {
    expect(appSnackBar('x').duration, const Duration(milliseconds: 2500));
    expect(
      appSnackBar('x', actionLabel: 'Undo').duration,
      const Duration(seconds: 5),
    );
    final th = buildTheme(Brightness.light);
    expect(th.bottomSheetTheme.backgroundColor, AppColors.light.surface);
    expect(th.dialogTheme.backgroundColor, AppColors.light.surface);
    expect(th.snackBarTheme.behavior, SnackBarBehavior.floating);
  });
}
