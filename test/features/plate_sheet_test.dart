import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/plates.dart';
import 'package:recomp_tracker/features/workout/plate_sheet.dart';

Future<double?> open(WidgetTester tester, double kg) async {
  double? result;
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () async => result = await showPlateSheet(
            c,
            kg,
            bar: defaultBarKg,
            plates: defaultPlates,
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return result;
}

void main() {
  testWidgets('62.5 kg shows bar + plates per side', (tester) async {
    await open(tester, 62.5);
    expect(find.text('bar 20 + each side: 20, 1.25'), findsOneWidget);
  });

  testWidgets('an impossible weight offers the nearest one and returns it', (
    tester,
  ) async {
    double? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () async => picked = await showPlateSheet(
              c,
              61,
              bar: defaultBarKg,
              plates: defaultPlates,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Use 60 kg'), findsOneWidget);
    await tester.tap(find.text('Use 60 kg'));
    await tester.pumpAndSettle();
    expect(picked, 60);
  });
}
