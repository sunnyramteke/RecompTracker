import 'package:flutter/material.dart' hide Stepper;
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/ui.dart';

final _end = DateTime.utc(2026, 12, 7, 6, 0, 90);
final _now = DateTime.utc(2026, 12, 7, 6);

final _cases = <String, Widget Function()>{
  'app_card': () =>
      const AppCard(accent: Color(0xFF3D5AFE), child: Text('Card body')),
  'next_up_card': () => LegacyNextUpCard(
    title: 'Full Body A',
    subtitle: '45 min',
    time: '06:30',
    actionLabel: 'Start workout',
    onAction: () {},
  ),
  'ring_stat': () =>
      const RingStat(progress: 0.6, value: '96 g', label: 'Protein'),
  'stepper': () =>
      Stepper(value: '62.5', label: 'weight', onMinus: () {}, onPlus: () {}),
  'set_row': () => SetRow(
    setNo: 1,
    target: '3×8–10',
    last: '60×8',
    weight: '62.5',
    reps: '10',
    onWeight: (_) {},
    onReps: (_) {},
    rpe: 8,
    onRpe: (_) {},
    done: true,
    onDone: () {},
  ),
  'rest_timer_bar': () => RestTimerBar(
    end: _end,
    now: () => _now,
    next: 'Goblet squat',
    onAdjust: (_) {},
    onSkip: () {},
  ),
  'badge_chip': () => const Wrap(
    spacing: 8,
    children: [BadgeChip('Week 8'), BadgeChip('Deload')],
  ),
  'step_list': () => const StepList(steps: ['Chop onions', 'Fry until golden']),
  'empty_state': () => EmptyState(
    icon: Icons.inbox,
    message: 'Nothing here yet',
    actionLabel: 'Add',
    onAction: () {},
  ),
  'stop_card': () => const LegacyStopCard(detail: 'Chest pain while training.'),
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
    for (final MapEntry(:key, :value) in _cases.entries) {
      testWidgets('golden $key ${b.name}', (t) async {
        await _pump(
          t,
          RepaintBoundary(key: const ValueKey('shot'), child: value()),
          b,
        );
        await expectLater(
          find.byKey(const ValueKey('shot')),
          matchesGoldenFile('goldens/${key}_${b.name}.png'),
        );
        await t.pumpWidget(const SizedBox()); // stop periodic timers
      });
    }
  }

  testWidgets('every component survives 130% text without overflow', (t) async {
    for (final w in _cases.values) {
      await _pump(
        t,
        SizedBox(width: 368, child: w()),
        Brightness.light,
        scale: 1.3,
      );
      expect(t.takeException(), isNull);
    }
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Stepper: tap steps once, long-press repeats', (t) async {
    var n = 0;
    await _pump(
      t,
      Stepper(value: '$n', onMinus: () {}, onPlus: () => n++),
      Brightness.light,
    );
    await t.tap(find.byIcon(Icons.add));
    expect(n, 1);
    final g = await t.startGesture(t.getCenter(find.byIcon(Icons.add)));
    await t.pump(
      const Duration(milliseconds: 500) + const Duration(milliseconds: 500),
    );
    await g.up();
    expect(n, greaterThan(3));
    final after = n;
    await t.pump(const Duration(seconds: 1));
    expect(n, after); // released: no more repeats
  });

  testWidgets('RingStat skips its animation when animations are disabled', (
    t,
  ) async {
    Future<void> pumpRing(double p, {required bool disable}) => t.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: disable),
          child: Scaffold(
            body: RingStat(progress: p, value: '', label: 'x'),
          ),
        ),
      ),
    );
    double shown() => t
        .widget<CircularProgressIndicator>(
          find.byType(CircularProgressIndicator),
        )
        .value!;

    await pumpRing(0, disable: true);
    await pumpRing(1, disable: true);
    await t.pump(const Duration(milliseconds: 16));
    expect(shown(), 1);

    await t.pumpWidget(
      const SizedBox(),
    ); // fresh tree: no carry-over from the disabled run
    await pumpRing(0, disable: false);
    await pumpRing(1, disable: false);
    await t.pump(); // first frame starts the ticker
    await t.pump(const Duration(milliseconds: 100));
    expect(shown(), inExclusiveRange(0, 1)); // mid-animation
    await t.pumpAndSettle();
    expect(shown(), 1);
  });

  testWidgets('RestTimerBar shows time left from the injected clock', (
    t,
  ) async {
    await _pump(
      t,
      RestTimerBar(end: _end, now: () => _now, onAdjust: (_) {}, onSkip: () {}),
      Brightness.light,
    );
    expect(find.text('Rest 1:30'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('StepList ticks reset when rebuilt from scratch', (t) async {
    await _pump(t, const StepList(steps: ['a', 'b']), Brightness.light);
    await t.tap(find.text('1. a'));
    await t.pump();
    expect(
      t.widget<CheckboxListTile>(find.byType(CheckboxListTile).first).value,
      true,
    );
    await t.pumpWidget(const SizedBox());
    await _pump(t, const StepList(steps: ['a', 'b']), Brightness.light);
    expect(
      t.widget<CheckboxListTile>(find.byType(CheckboxListTile).first).value,
      false,
    );
  });
}
