import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/day_progress_bar.dart';
import 'package:recomp_tracker/ui/next_up_card.dart';
import 'package:recomp_tracker/ui/stat_tile.dart';
import 'package:recomp_tracker/ui/stop_card.dart';
import 'package:recomp_tracker/ui/theme/app_theme.dart';

Widget _tile(double v, {double target = 125}) => StatTile(
  label: 'Protein',
  value: v,
  target: target,
  unit: 'g',
  unitWords: 'grams',
  color: const Color(0xFFBB7125),
  format: formatGrams,
  onTap: () {},
);

Widget _stop({
  String? phone,
  Future<bool> Function(Uri)? launch,
  VoidCallback? spoken,
  VoidCallback? add,
}) => StopCard(
  reason:
      "You logged chest pain during today's session. Stop training for today.",
  doctorPhone: phone,
  onAddNumber: add ?? () {},
  onSpoken: spoken ?? () {},
  launch: launch ?? (_) async => true,
);

final _cases = <String, Widget Function()>{
  'p3_stat_tiles': () => SizedBox(
    width: 368,
    child: Row(
      children: [
        Expanded(child: _tile(84)),
        const SizedBox(width: 8),
        Expanded(child: _tile(125)),
      ],
    ),
  ),
  'p3_next_up': () => SizedBox(
    width: 368,
    child: Column(
      children: [
        NextUpCard(
          title: 'Lunch (tiffin)',
          subtitle: 'Dal · rice · salad',
          time: '13:00',
          when: 'in 40 min',
          categoryColor: const Color(0xFFBB7125),
          secondaryLabel: 'View recipe',
          primaryLabel: 'Mark eaten',
          onSecondary: () {},
          onPrimary: () {},
        ),
        const SizedBox(height: 8),
        const DayProgressBar(done: 4, total: 11),
        const SizedBox(height: 8),
        const NextUpCard.allDone(),
      ],
    ),
  ),
  'p3_stop_card': () => SizedBox(width: 368, child: _stop(phone: '+911234')),
};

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
    for (final e in _cases.entries) {
      testWidgets('golden ${e.key} ${b.name}', (t) async {
        await _pump(
          t,
          RepaintBoundary(key: const ValueKey('shot'), child: e.value()),
          b,
        );
        await t.pumpAndSettle();
        await expectLater(
          find.byKey(const ValueKey('shot')),
          matchesGoldenFile('goldens/${e.key}_${b.name}.png'),
        );
      });
    }
  }

  testWidgets('130% text: no overflow, tiles keep equal height', (t) async {
    for (final w in _cases.values) {
      await _pump(t, w(), Brightness.light, scale: 1.3);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }
    await _pump(
      t,
      SizedBox(
        width: 368,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _tile(84)),
              const SizedBox(width: 8),
              Expanded(child: _tile(125)),
            ],
          ),
        ),
      ),
      Brightness.light,
      scale: 1.3,
    );
    expect(t.takeException(), isNull);
    expect(
      t.getSize(find.byType(StatTile).first).height,
      t.getSize(find.byType(StatTile).last).height,
    );
  });

  testWidgets('StatTile met state at target-1 vs target', (t) async {
    await _pump(t, _tile(124), Brightness.light);
    expect(find.text('Target met'), findsNothing);
    expect(find.text('1 to go'), findsOneWidget);
    expect(find.text('✓'), findsNothing);
    await _pump(t, _tile(125), Brightness.light);
    await t.pumpAndSettle();
    expect(find.text('Target met'), findsOneWidget);
    expect(find.text('✓'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Protein, 125 of 125 grams, target met')),
      findsOneWidget,
    );
  });

  test('formats', () {
    expect(formatSteps(3200), '3.2k');
    expect(formatSteps(3000), '3k');
    expect(formatSteps(950), '950');
    expect(formatLitres(1.25), '1.25');
    expect(formatLitres(3), '3');
    expect(formatLitres(1.5), '1.5');
  });

  test('nextUpWhen', () {
    final n = DateTime(2026, 12, 9, 12);
    expect(nextUpWhen(n, n), 'now');
    expect(nextUpWhen(n.add(const Duration(minutes: 90)), n), 'in 90 min');
    expect(nextUpWhen(n.add(const Duration(minutes: 91)), n), 'next');
  });

  testWidgets('NextUpCard buttons and all-done', (t) async {
    var p = 0, s = 0;
    await _pump(
      t,
      NextUpCard(
        title: 'Weigh-in',
        subtitle: 'x',
        time: '06:00',
        when: 'now',
        categoryColor: Colors.red,
        secondaryLabel: 'Skip',
        primaryLabel: 'Log',
        onSecondary: () => s++,
        onPrimary: () => p++,
      ),
      Brightness.light,
    );
    await t.tap(find.text('Log'));
    await t.tap(find.text('Skip'));
    expect((p, s), (1, 1));
    expect(find.text('06:00 · NOW'), findsOneWidget);
    await _pump(t, const NextUpCard.allDone(), Brightness.light);
    expect(find.text('All done for today'), findsOneWidget);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('DayProgressBar label', (t) async {
    await _pump(t, const DayProgressBar(done: 3, total: 9), Brightness.light);
    expect(find.text('3 of 9 done'), findsOneWidget);
  });

  testWidgets('StopCard with number launches tel:', (t) async {
    Uri? got;
    var spoken = 0;
    await _pump(
      t,
      _stop(
        phone: '+911234',
        launch: (u) async {
          got = u;
          return true;
        },
        spoken: () => spoken++,
      ),
      Brightness.light,
    );
    expect(find.text('Stop and call your doctor'), findsOneWidget);
    await t.tap(find.text('Call doctor'));
    expect(got, Uri(scheme: 'tel', path: '+911234'));
    await t.tap(find.text("I've spoken to them"));
    expect(spoken, 1);
  });

  testWidgets('StopCard without number opens settings callback', (t) async {
    var added = 0;
    Uri? got;
    await _pump(
      t,
      _stop(
        add: () => added++,
        launch: (u) async {
          got = u;
          return true;
        },
      ),
      Brightness.light,
    );
    expect(find.text('Call doctor'), findsNothing);
    await t.tap(find.text("Add doctor's number"));
    expect(added, 1);
    expect(got, isNull);
  });
}
