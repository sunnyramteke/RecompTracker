import 'package:flutter/material.dart' hide Stepper;
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/ui.dart';

final _end = DateTime.utc(2026, 12, 7, 6, 0, 90);
final _now = DateTime.utc(2026, 12, 7, 6);

final _cases = <String, Widget Function()>{
  'app_card': () => const AppCard(child: Text('Card body')),
  'next_up_card': () => LegacyNextUpCard(
    title: 'Full Body A',
    subtitle: '45 min',
    time: '06:30',
    actionLabel: 'Start workout',
    onAction: () {},
  ),
  'stepper': () =>
      Stepper(value: '62.5', label: 'weight', onMinus: () {}, onPlus: () {}),
  'rest_timer_bar': () => RestTimerBar(
    end: _end,
    now: () => _now,
    next: 'Goblet squat',
    onAdjust: (_) {},
    onSkip: () {},
  ),
  'step_list': () => const StepList(steps: ['Chop onions', 'Fry until golden']),
  'empty_state': () => EmptyState(
    icon: Icons.inbox,
    message: 'Nothing here yet',
    actionLabel: 'Add',
    onAction: () {},
  ),
  'exercise_placeholder': () => const SizedBox(
    height: 120,
    child: ExercisePlaceholder(label: 'Goblet squat'),
  ),
  'image_flip': () => const SizedBox(
    height: 120,
    child: ImageFlip(images: [], placeholder: ExercisePlaceholder()),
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
