import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/features/settings/display_settings.dart';
import 'package:recomp_tracker/ui/ui.dart';

Widget _wrap(
  Widget child, {
  bool glass = true,
  Brightness b = Brightness.light,
  bool highContrast = false,
  bool noAnim = false,
  double scale = 1,
}) => ProviderScope(
  overrides: [glassEffectsProvider.overrideWithValue(glass)],
  child: MaterialApp(
    theme: buildTheme(b),
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        highContrast: highContrast,
        disableAnimations: noAnim,
        textScaler: TextScaler.linear(scale),
      ),
      child: c!,
    ),
    home: Scaffold(
      body: Stack(
        children: [
          Container(color: const Color(0xFFFF8800)),
          Align(alignment: Alignment.bottomCenter, child: child),
        ],
      ),
    ),
  ),
);

const _layer = GlassLayer(child: SizedBox(height: 60, width: 300));

void main() {
  testWidgets('glass on: one BackdropFilter', (t) async {
    await t.pumpWidget(_wrap(_layer));
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('solid when glass effects off', (t) async {
    await t.pumpWidget(_wrap(_layer, glass: false));
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('solid in high contrast', (t) async {
    await t.pumpWidget(_wrap(_layer, highContrast: true));
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('solid when animations disabled', (t) async {
    await t.pumpWidget(_wrap(_layer, noAnim: true));
    expect(find.byType(BackdropFilter), findsNothing);
  });

  for (final b in Brightness.values) {
    testWidgets('golden ${b.name}', (t) async {
      await t.pumpWidget(_wrap(_layer, b: b));
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/glass_layer_${b.name}.png'),
      );
    });
  }
}
