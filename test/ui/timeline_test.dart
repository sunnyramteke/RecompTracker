import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/ui.dart';

Future<void> _pump(
  WidgetTester t,
  Widget w,
  Brightness b, {
  double scale = 1,
  bool disableAnim = false,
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
          disableAnimations: disableAnim,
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

TimelineRow _row(
  TimelineRowState s, {
  String title = 'Lunch (tiffin)',
  VoidCallback? onDone,
  VoidCallback? onMore,
  VoidCallback? onToggle,
}) => TimelineRow(
  title: title,
  state: s,
  time: '13:30',
  meta: s == TimelineRowState.current ? 'now' : null,
  categoryColor: const Color(0xFFBB7125), // test-only literal
  onDone: onDone,
  onMore: onMore,
  onToggle: onToggle,
);

Widget _all() => SizedBox(
  width: 368,
  child: Column(
    children: [
      DoneGroup(titles: const ['Weigh-in', 'Session', 'Breakfast', 'Walk']),
      const SizedBox(height: 8),
      TimelineCard(
        children: [
          for (final s in TimelineRowState.values) _row(s, title: s.name),
        ],
      ),
    ],
  ),
);

void main() {
  for (final b in Brightness.values) {
    testWidgets('golden timeline ${b.name}', (t) async {
      await _pump(
        t,
        RepaintBoundary(key: const ValueKey('shot'), child: _all()),
        b,
      );
      await expectLater(
        find.byKey(const ValueKey('shot')),
        matchesGoldenFile('goldens/timeline_${b.name}.png'),
      );
    });
  }

  testWidgets('130% text does not overflow', (t) async {
    await _pump(t, _all(), Brightness.light, scale: 1.3);
    expect(t.takeException(), isNull);
  });

  Future<void> swipe(WidgetTester t, double frac) async {
    final w = t.getSize(find.byType(TimelineRow)).width;
    await t.drag(find.byType(TimelineRow), Offset(w * frac, 0));
    await t.pumpAndSettle();
  }

  testWidgets('right swipe: 39% snaps back, 41% calls onDone', (t) async {
    var done = 0;
    await _pump(
      t,
      SizedBox(
        width: 368,
        child: _row(TimelineRowState.upcoming, onDone: () => done++),
      ),
      Brightness.light,
    );
    await swipe(t, 0.39);
    expect(done, 0);
    await swipe(t, 0.41);
    expect(done, 1);
    expect(t.getTopLeft(find.byType(InkWell).first).dx, 16); // snapped back
  });

  testWidgets('left swipe: 39% nothing, 41% onMore', (t) async {
    var more = 0, done = 0;
    await _pump(
      t,
      SizedBox(
        width: 368,
        child: _row(
          TimelineRowState.upcoming,
          onMore: () => more++,
          onDone: () => done++,
        ),
      ),
      Brightness.light,
    );
    await swipe(t, -0.39);
    expect(more, 0);
    await swipe(t, -0.41);
    expect(more, 1);
    expect(done, 0);
  });

  testWidgets('done rows are not swipeable', (t) async {
    var done = 0;
    await _pump(
      t,
      SizedBox(
        width: 368,
        child: _row(TimelineRowState.done, onDone: () => done++),
      ),
      Brightness.light,
    );
    await swipe(t, 0.8);
    expect(done, 0);
  });

  testWidgets('swipe works with animations disabled', (t) async {
    var done = 0;
    await _pump(
      t,
      SizedBox(
        width: 368,
        child: _row(TimelineRowState.upcoming, onDone: () => done++),
      ),
      Brightness.light,
      disableAnim: true,
    );
    await swipe(t, 0.5);
    expect(done, 1);
  });

  testWidgets('state button toggles and is labelled', (t) async {
    final sem = t.ensureSemantics();
    var n = 0;
    await _pump(
      t,
      SizedBox(
        width: 368,
        child: _row(TimelineRowState.upcoming, onToggle: () => n++),
      ),
      Brightness.light,
    );
    expect(
      find.bySemanticsLabel(RegExp('Mark Lunch .tiffin. done')),
      findsOneWidget,
    );
    await t.tap(find.byType(InkResponse));
    expect(n, 1);
    sem.dispose();
  });

  testWidgets('skipped row shows the chip', (t) async {
    await _pump(
      t,
      SizedBox(width: 368, child: _row(TimelineRowState.skipped)),
      Brightness.light,
    );
    expect(find.text('Skipped'), findsOneWidget);
  });

  testWidgets('marked-done snackbar: Undo calls back, lasts 5 s', (t) async {
    var undone = 0;
    await _pump(
      t,
      Builder(
        builder: (c) => TextButton(
          onPressed: () => showMarkedDoneSnackBar(c, 'Walk', () => undone++),
          child: const Text('go'),
        ),
      ),
      Brightness.light,
    );
    await t.tap(find.text('go'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 750));
    expect(find.text('Walk marked done'), findsOneWidget);
    await t.pump(const Duration(seconds: 4));
    expect(
      find.text('Walk marked done'),
      findsOneWidget,
    ); // still up before 5 s
    await t.tap(find.text('Undo'));
    expect(undone, 1);
    await t.pumpAndSettle();
  });

  testWidgets('DoneGroup: count, names, expand, hidden at zero', (t) async {
    await _pump(t, const DoneGroup(titles: []), Brightness.light);
    expect(
      find
          .byType(Material)
          .evaluate()
          .where(
            (e) =>
                e.widget is Material &&
                (e.widget as Material).borderRadius != null,
          ),
      isEmpty,
    );
    await _pump(
      t,
      SizedBox(
        width: 368,
        child: DoneGroup(
          titles: const ['Weigh-in', 'Session'],
          rows: [_row(TimelineRowState.done, title: 'Weigh-in')],
        ),
      ),
      Brightness.light,
    );
    expect(find.textContaining('2 done', findRichText: true), findsOneWidget);
    expect(
      find.textContaining('Weigh-in, Session', findRichText: true),
      findsOneWidget,
    );
    expect(find.byType(TimelineRow), findsNothing);
    await t.tap(find.textContaining('2 done', findRichText: true));
    await t.pumpAndSettle();
    expect(find.byType(TimelineRow), findsOneWidget);
    await t.tap(find.textContaining('2 done', findRichText: true));
    await t.pumpAndSettle();
    expect(find.byType(TimelineRow), findsNothing);
  });
}
