import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/features/workout/hold_row.dart';
import 'package:recomp_tracker/ui/ui.dart';

void main() {
  Widget host(ValueChanged<int> onDone, {bool perSide = true}) => MaterialApp(
    theme: buildTheme(Brightness.light),
    home: Scaffold(
      body: HoldRow(
        setNo: 1,
        setCount: 2,
        targetSec: 20,
        perSide: perSide,
        onDone: onDone,
      ),
    ),
  );

  testWidgets('side plank: 3-2-1, left, switch, 3-2-1, right, logs 20 s', (
    tester,
  ) async {
    final logged = <int>[];
    await tester.pumpWidget(host(logged.add));
    expect(find.text('Target 20 s each side'), findsOneWidget);
    await tester.tap(find.text('Start hold'));
    await tester.pump();
    expect(find.text('Get ready · left side'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Hold · left side'), findsOneWidget);
    await tester.pump(const Duration(seconds: 20)); // side over: switch + 3-2-1
    expect(find.text('Get ready · right side'), findsOneWidget);
    expect(logged, isEmpty);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Hold · right side'), findsOneWidget);
    await tester.pump(const Duration(seconds: 20));
    expect(logged, [20]);
  });

  testWidgets('Done logs the seconds held; Stop logs nothing', (tester) async {
    final logged = <int>[];
    await tester.pumpWidget(host(logged.add, perSide: false));
    await tester.tap(find.text('Start hold'));
    await tester.pump(const Duration(seconds: 3 + 7));
    await tester.tap(find.text('Stop'));
    await tester.pump();
    expect(logged, isEmpty);
    expect(find.text('Start hold'), findsOneWidget);
    await tester.tap(find.text('Start hold'));
    await tester.pump(const Duration(seconds: 3 + 7));
    await tester.tap(find.text('✓ Done'));
    await tester.pump();
    expect(logged, [7]);
  });
}
