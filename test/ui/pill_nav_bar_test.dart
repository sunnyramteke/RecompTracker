import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/ui.dart';

Widget _app(Brightness b, {double scale = 1, int sel = 0, Widget? extra}) =>
    ProviderScope(
      child: MaterialApp(
        theme: buildTheme(b),
        builder: (context, c) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            padding: const EdgeInsets.only(bottom: 20),
          ),
          child: c!,
        ),
        home: Scaffold(
          body: Stack(
            children: [
              extra ?? const SizedBox.expand(),
              Align(
                alignment: Alignment.bottomCenter,
                child: PillNavBar(selectedIndex: sel, onSelected: (_) {}),
              ),
            ],
          ),
        ),
      ),
    );

void main() {
  testWidgets('five tabs, selected is marked and tappable', (t) async {
    var tapped = -1;
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(
            body: PillNavBar(selectedIndex: 2, onSelected: (i) => tapped = i),
          ),
        ),
      ),
    );
    for (final l in ['Today', 'Train', 'Food', 'Progress', 'More']) {
      expect(find.text(l), findsOneWidget);
    }
    final sem = t.getSemantics(find.bySemanticsLabel('Food'));
    expect(sem.flagsCollection.isSelected.toString(), contains('isTrue'));
    expect(sem.flagsCollection.isButton, isTrue);
    await t.tap(find.text('More'));
    expect(tapped, 4);
  });

  testWidgets('pill sits 12 dp + inset above the bottom, height 60', (t) async {
    await t.pumpWidget(_app(Brightness.light));
    final r = t.getRect(find.byType(GlassLayer));
    final screen = t.getSize(find.byType(Scaffold));
    expect(r.height, 60);
    expect(screen.height - r.bottom, 32);
    expect(r.left, 14);
  });

  testWidgets('clearance is 84 plus the system inset', (t) async {
    late double v;
    await t.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(padding: EdgeInsets.only(bottom: 20)),
          child: Builder(
            builder: (c) {
              v = pillClearance(c);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(v, 104);
  });

  testWidgets('130% text scale: no overflow', (t) async {
    await t.pumpWidget(_app(Brightness.light, scale: 1.3));
    expect(t.takeException(), isNull);
  });

  for (final b in Brightness.values) {
    testWidgets('golden ${b.name}', (t) async {
      await t.pumpWidget(
        _app(b, sel: 1, extra: Container(color: const Color(0xFFFF8800))),
      );
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/pill_nav_bar_${b.name}.png'),
      );
    });
  }
}
