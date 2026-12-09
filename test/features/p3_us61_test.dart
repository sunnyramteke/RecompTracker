import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recomp_tracker/features/more/more_screen.dart';
import 'package:recomp_tracker/ui/ui.dart';

Future<void> _pump(WidgetTester t, Brightness b, double scale) async {
  t.view.physicalSize = const Size(400, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp.router(
      theme: buildTheme(b),
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      routerConfig: GoRouter(
        routes: [GoRoute(path: '/', builder: (_, _) => const MoreScreen())],
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  for (final b in Brightness.values) {
    testWidgets('golden more ${b.name}', (t) async {
      await _pump(t, b, 1);
      await expectLater(
        find.byType(MoreScreen),
        matchesGoldenFile('goldens/p3_more_${b.name}.png'),
      );
    });
  }

  testWidgets('more at 130% text: no overflow', (t) async {
    await _pump(t, Brightness.dark, 1.3);
    expect(t.takeException(), isNull);
    expect(find.text('Settings'), findsOneWidget);
  });
}
