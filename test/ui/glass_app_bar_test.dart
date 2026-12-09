import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/features/settings/display_settings.dart';
import 'package:recomp_tracker/ui/ui.dart';

Future<ScrollController> _pump(
  WidgetTester t, {
  bool glass = true,
  Brightness b = Brightness.light,
}) async {
  final ctl = ScrollController();
  await t.pumpWidget(
    ProviderScope(
      overrides: [glassEffectsProvider.overrideWithValue(glass)],
      child: MaterialApp(
        theme: buildTheme(b),
        home: Scaffold(
          extendBodyBehindAppBar: true,
          appBar: GlassAppBar(controller: ctl, title: 'Title'),
          body: ListView(
            controller: ctl,
            children: [for (var i = 0; i < 50; i++) Text('row $i')],
          ),
        ),
      ),
    ),
  );
  return ctl;
}

void main() {
  testWidgets('transparent at 0 and at 4 dp, glass after > 4 dp', (t) async {
    final ctl = await _pump(t);
    expect(find.byType(GlassLayer), findsNothing);
    ctl.jumpTo(4);
    await t.pump();
    expect(find.byType(GlassLayer), findsNothing);
    ctl.jumpTo(5);
    await t.pump();
    expect(find.byType(GlassLayer), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('without a controller it follows the body scroll', (t) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [glassEffectsProvider.overrideWithValue(true)],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(
            appBar: const GlassAppBar(title: 'Title'),
            body: ListView(
              children: [for (var i = 0; i < 50; i++) Text('row $i')],
            ),
          ),
        ),
      ),
    );
    expect(find.byType(GlassLayer), findsNothing);
    await t.drag(find.byType(ListView), const Offset(0, -100));
    await t.pump();
    expect(find.byType(GlassLayer), findsOneWidget);
    await t.drag(find.byType(ListView), const Offset(0, 200));
    await t.pumpAndSettle();
    expect(find.byType(GlassLayer), findsNothing);
  });

  testWidgets('solid when glass is off', (t) async {
    final ctl = await _pump(t, glass: false);
    ctl.jumpTo(50);
    await t.pump();
    expect(find.byType(GlassLayer), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  for (final b in Brightness.values) {
    testWidgets('golden scrolled ${b.name}', (t) async {
      final ctl = await _pump(t, b: b);
      ctl.jumpTo(30);
      await t.pump();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/glass_app_bar_${b.name}.png'),
      );
    });
  }
}
