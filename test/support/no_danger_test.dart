import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/ui.dart';

import 'no_danger.dart';

void main() {
  Future<void> pump(WidgetTester t, Widget Function(AppColors) child) =>
      t.pumpWidget(
        MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Builder(builder: (c) => Scaffold(body: child(AppColors.of(c)))),
        ),
      );

  testWidgets('passes on neutral colours', (t) async {
    await pump(t, (c) => Text('ok', style: TextStyle(color: c.muted)));
    expectNoDanger(t, find.byType(Scaffold));
  });

  for (final (name, build) in <(String, Widget Function(AppColors))>[
    ('text', (c) => Text('bad', style: TextStyle(color: c.danger))),
    ('icon', (c) => Icon(Icons.close, color: c.danger)),
    ('box', (c) => Container(width: 9, height: 9, color: c.danger)),
  ]) {
    testWidgets('catches danger $name', (t) async {
      await pump(t, build);
      expect(
        () => expectNoDanger(t, find.byType(Scaffold)),
        throwsA(isA<TestFailure>()),
      );
    });
  }
}
