import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/features/habits/craving_screen.dart';
import 'package:recomp_tracker/ui/ui.dart';

class _MovableClock implements Clock {
  DateTime t = DateTime.parse('2026-12-08T10:00:00+05:30');
  @override
  DateTime now() => t;
}

Future<(AppDatabase, _MovableClock)> _pump(
  WidgetTester tester,
  Brightness b, {
  double scale = 1,
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = AppDatabase(NativeDatabase.memory());
  final clock = _MovableClock();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(clock),
        databaseProvider.overrideWithValue(db),
      ],
      child: MaterialApp(
        theme: buildTheme(b),
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: const CravingScreen(),
      ),
    ),
  );
  return (db, clock);
}

Future<List<CravingLogData>> _rows(WidgetTester t, AppDatabase db) async {
  final rows = await t.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return db.select(db.cravingLog).get();
  });
  return rows!;
}

void main() {
  testWidgets('4:00, 4 s in / 6 s out, reaching 0 logs a resisted craving', (
    tester,
  ) async {
    final (db, clock) = await _pump(tester, Brightness.light);
    expect(find.text('4:00'), findsOneWidget);
    expect(find.text('Breathe in'), findsOneWidget);
    clock.t = clock.t.add(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Breathe in'), findsOneWidget);
    clock.t = clock.t.add(const Duration(seconds: 2)); // 5 s
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Breathe out'), findsOneWidget);
    clock.t = clock.t.add(const Duration(seconds: 5)); // 10 s: in again
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Breathe in'), findsOneWidget);

    await tester.tap(find.text('10 squats'));
    clock.t = clock.t.add(const Duration(minutes: 4)); // screen off, then wake
    await tester.pump(const Duration(seconds: 1));
    final rows = await _rows(tester, db);
    expect(rows.single.resisted, isTrue);
    expect(rows.single.action, 'squats');
    await tester.pumpAndSettle();
  });

  testWidgets('It passed logs a resisted craving with the action', (
    tester,
  ) async {
    final (db, _) = await _pump(tester, Brightness.light);
    await tester.tap(find.text('Drink water'));
    await tester.pump();
    await tester.tap(find.text('It passed'));
    final rows = await _rows(tester, db);
    expect(rows.single.resisted, isTrue);
    expect(rows.single.action, 'water');
    await tester.pumpAndSettle();
  });

  testWidgets('End now asks the question; No logs a resisted craving', (
    tester,
  ) async {
    final (db, _) = await _pump(tester, Brightness.light);
    await tester.tap(find.text('End now'));
    await tester.pumpAndSettle();
    expect(find.text('Did you have a cigarette?'), findsOneWidget);
    await tester.tap(find.text('No'));
    final rows = await _rows(tester, db);
    expect(rows.single.resisted, isTrue);
    await tester.pumpAndSettle();
  });

  for (final b in Brightness.values) {
    testWidgets('golden craving ${b.name}', (tester) async {
      await _pump(tester, b);
      await expectLater(
        find.byType(CravingScreen),
        matchesGoldenFile('../goldens/p3_craving_${b.name}.png'),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('130% text: no overflow', (tester) async {
    await _pump(tester, Brightness.dark, scale: 1.3);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
