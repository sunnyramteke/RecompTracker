import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/active_set_card.dart';
import 'package:recomp_tracker/ui/app_stepper.dart';
import 'package:recomp_tracker/ui/rest_timer_bar.dart';
import 'package:recomp_tracker/ui/set_row_slim.dart';
import 'package:recomp_tracker/ui/theme/app_theme.dart';

Future<void> _pump(
  WidgetTester t,
  Widget w, {
  Brightness b = Brightness.light,
  double scale = 1,
}) async {
  t.view.physicalSize = const Size(390, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: buildTheme(b),
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: w),
      ),
    ),
  );
}

class _Host extends StatefulWidget {
  const _Host({this.steps, this.start = 10, this.log});
  final List<double>? steps;
  final double start;
  final List<double>? log;
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late double v = widget.start;
  @override
  Widget build(BuildContext context) => AppStepper(
    value: v,
    name: 'weight',
    unit: 'kg',
    steps: widget.steps,
    onChanged: (n) {
      widget.log?.add(n);
      setState(() => v = n);
    },
  );
}

final _end = DateTime.utc(2026, 12, 7, 6, 0, 45);
final _now = DateTime.utc(2026, 12, 7, 6);

Widget _bar() => PlayerRestTimerBar(
  end: _end,
  now: () => _now,
  totalSec: 90,
  next: 'Rest · next Set 3',
  onAdjust: (_) {},
  onSkip: () {},
);

Widget _card({bool rpe = true, double? weight = 12.5}) => ActiveSetCard(
  setNo: 2,
  setCount: 3,
  last: '10 × 10',
  weight: weight,
  onWeight: (_) {},
  reps: 10,
  onReps: (_) {},
  showRpe: rpe,
  rpe: 8,
  onRpe: (_) {},
  onLog: () {},
);

Widget _rows() => const Column(
  spacing: 10,
  children: [
    SetRowSlim(setNo: 1, value: '16 kg × 10 · RPE 7', state: SetRowState.done),
    SetRowSlim(setNo: 2, value: '16 kg × 12', state: SetRowState.personalBest),
    SetRowSlim(setNo: 3, value: '16 kg × —', state: SetRowState.pending),
  ],
);

void main() {
  test('stepped: dumbbell list and clamps', () {
    const l = [2.0, 4.0, 6.0];
    expect(AppStepper.stepped(4, 1, steps: l), 6);
    expect(AppStepper.stepped(6, 1, steps: l), 6);
    expect(AppStepper.stepped(2, -1, steps: l), 2);
    expect(AppStepper.stepped(5, -1, steps: l), 4);
    expect(AppStepper.stepped(0, -1), 0);
    expect(AppStepper.stepped(299, 1), 300);
  });

  testWidgets('long press: step on press, repeat 150 ms after 400 ms', (
    t,
  ) async {
    final log = <double>[];
    await _pump(t, _Host(log: log));
    final g = await t.startGesture(t.getCenter(find.byIcon(Icons.add_rounded)));
    await t.pump();
    expect(log, [12.5]);
    await t.pump(const Duration(milliseconds: 399));
    expect(log.length, 1);
    await t.pump(const Duration(milliseconds: 1));
    await t.pump(const Duration(milliseconds: 150));
    expect(log.length, 2);
    await t.pump(const Duration(milliseconds: 300));
    expect(log.length, 4);
    await g.up();
    await t.pump(const Duration(seconds: 1));
    expect(log.length, 4);
  });

  testWidgets('clamps at max', (t) async {
    final log = <double>[];
    await _pump(t, _Host(start: 300, log: log));
    await t.tap(find.byIcon(Icons.add_rounded));
    expect(log, isEmpty);
  });

  testWidgets('dumbbell list steps by size', (t) async {
    final log = <double>[];
    await _pump(t, _Host(steps: const [8, 10, 12.5, 15], log: log));
    await t.tap(find.byIcon(Icons.add_rounded));
    expect(log, [12.5]);
  });

  testWidgets('RPE hidden when null, weight hidden for bodyweight', (t) async {
    await _pump(t, _card());
    expect(find.text('RPE'), findsOneWidget);
    expect(find.text('kg'), findsOneWidget);
    await _pump(t, _card(rpe: false, weight: null));
    expect(find.text('RPE'), findsNothing);
    expect(find.text('kg'), findsNothing);
  });

  testWidgets('layout helper: padding covers the bar plus inset', (t) async {
    late double p, hidden;
    await _pump(
      t,
      Builder(
        builder: (c) {
          p = PlayerRestTimerBar.listPadding(c, visible: true);
          hidden = PlayerRestTimerBar.listPadding(c, visible: false);
          return const SizedBox();
        },
      ),
    );
    expect(p, PlayerRestTimerBar.height);
    expect(hidden, 0);
    await _pump(t, _bar());
    final h = t.getSize(find.byType(PlayerRestTimerBar)).height;
    expect(h, lessThanOrEqualTo(PlayerRestTimerBar.height));
    expect(find.text('0:45'), findsOneWidget);
  });

  for (final b in Brightness.values) {
    final n = b.name;
    testWidgets('goldens $n', (t) async {
      final w = Column(
        spacing: 10,
        mainAxisSize: MainAxisSize.min,
        children: [_card(), _rows(), _bar()],
      );
      await _pump(t, SingleChildScrollView(child: w), b: b);
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/player_parts_$n.png'),
      );
    });
  }

  testWidgets('130% text scale: no overflow', (t) async {
    await _pump(
      t,
      SingleChildScrollView(
        child: Column(spacing: 10, children: [_card(), _rows(), _bar()]),
      ),
      scale: 1.3,
    );
    expect(t.takeException(), isNull);
  });
}
