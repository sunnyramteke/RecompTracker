import 'package:flutter/material.dart';

import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/ui.dart';

Widget _gallery(TextEditingController ctl, {String seg = 'a'}) => SizedBox(
  width: 368,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionLabel('Today', trailing: '3 of 5'),
      SegmentedControl<String>(
        options: const [
          (value: 'a', label: 'Plan'),
          (value: 'b', label: 'Recipes'),
          (value: 'c', label: 'Shopping'),
        ],
        value: seg,
        onChanged: (_) {},
      ),
      const SizedBox(height: 8),
      SearchField(controller: ctl),
      ChipRow(
        options: const ['All', 'Veg', 'Quick'],
        selected: 'Veg',
        onSelected: (_) {},
        sheetChips: [(label: 'Tags', active: false, onTap: () {})],
      ),
      CheckRow(
        label: 'Paneer',
        checked: true,
        quantity: '200 g',
        onChanged: (_) {},
      ),
      CheckRow(
        label: 'Onion',
        checked: false,
        quantity: '2',
        onChanged: (_) {},
      ),
      ListCard(
        children: [
          ListRow(
            title: 'Breakfast',
            subtitle: 'Oats',
            trailing: '420 kcal',
            onTap: () {},
          ),
          const ListRow(title: 'Lunch'),
        ],
      ),
      const SizedBox(height: 8),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: MetricTile(
                key: const ValueKey('m1'),
                label: 'Weight',
                value: '82.4',
                unit: 'kg',
                change: '0.6 kg this week',
                up: false,
                tone: MetricTone.good,
                points: const [84, 83.5, 83, 82.4],
                onTap: () {},
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: MetricTile(
                key: ValueKey('m2'),
                label: 'Steps',
                value: '6,200',
              ),
            ),
          ],
        ),
      ),
    ],
  ),
);

Future<void> _pump(
  WidgetTester t,
  Widget w,
  Brightness b, {
  double scale = 1,
}) async {
  t.view.physicalSize = const Size(400, 1000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: buildTheme(b),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 1000),
          textScaler: TextScaler.linear(scale),
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: RepaintBoundary(key: const ValueKey('shot'), child: w),
          ),
        ),
      ),
    ),
  );
}

void main() {
  final ctl = TextEditingController(text: 'dal');
  for (final b in Brightness.values) {
    testWidgets('golden shared_tab ${b.name}', (t) async {
      await _pump(t, _gallery(ctl), b);
      await t.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('shot')),
        matchesGoldenFile('goldens/shared_tab_${b.name}.png'),
      );
    });
  }

  testWidgets('130% text: no overflow, equal tile heights', (t) async {
    await _pump(t, _gallery(ctl), Brightness.light, scale: 1.3);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(
      t.getSize(find.byKey(const ValueKey('m1'))).height,
      t.getSize(find.byKey(const ValueKey('m2'))).height,
    );
  });

  testWidgets('selected states are not colour-only', (t) async {
    final h = t.ensureSemantics();
    await _pump(t, _gallery(ctl), Brightness.light);
    expect(
      t.getSemantics(find.text('Plan')).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(find.text('✓ Veg'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget); // ticked CheckRow
    expect(
      t.widget<Text>(find.text('Paneer')).style?.decoration,
      TextDecoration.lineThrough,
    );
    h.dispose();
  });

  testWidgets('sparkline hidden at 0 and 1 points, shown at 2', (t) async {
    for (final (pts, shown) in [
      (<double>[], false),
      (<double>[1], false),
      (<double>[1, 2], true),
    ]) {
      await _pump(
        t,
        MetricTile(label: 'x', value: '1', points: pts),
        Brightness.light,
      );
      expect(
        find
            .byType(CustomPaint)
            .evaluate()
            .any(
              (e) =>
                  e.widget is CustomPaint &&
                  (e.widget as CustomPaint).painter != null,
            ),
        shown,
      );
    }
  });

  testWidgets('callbacks fire', (t) async {
    var seg = '', chk = false, tap = 0;
    final c = TextEditingController(text: 'x');
    await _pump(
      t,
      Column(
        children: [
          SegmentedControl<String>(
            options: const [(value: 'a', label: 'A'), (value: 'b', label: 'B')],
            value: 'a',
            onChanged: (v) => seg = v,
          ),
          CheckRow(label: 'Egg', checked: false, onChanged: (v) => chk = v),
          ListRow(title: 'Row', onTap: () => tap++),
          SearchField(controller: c),
        ],
      ),
      Brightness.light,
    );
    await t.tap(find.text('B'));
    await t.tap(find.text('Egg'));
    await t.tap(find.text('Row'));
    await t.tap(find.byTooltip('Clear search'));
    expect([seg, chk, tap, c.text], ['b', true, 1, '']);
  });
}
