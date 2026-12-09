import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/features/more/more_screen.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/ui.dart';

import '../../support/no_danger.dart';

Future<AppDatabase> pump(
  WidgetTester tester,
  String now, {
  Brightness b = Brightness.light,
  double scale = 1,
  Future<void> Function(AppDatabase)? seed,
  Key? boundary,
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(() => db.close());
  final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());
  if (seed != null) await tester.runAsync(() => seed(db));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(FixedClock(DateTime.parse(now))),
        planProvider.overrideWith((ref) async => plan),
        databaseProvider.overrideWithValue(db),
      ],
      child: MaterialApp(
        theme: buildTheme(b),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: RepaintBoundary(key: boundary, child: child),
        ),
        home: const MoreScreen(),
      ),
    ),
  );
  await settle(tester);
  return db;
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump();
  }
}

Future<void> log(AppDatabase db, String date, int n) async {
  for (var i = 0; i < n; i++) {
    await db.logCigarette(
      date,
      DateTime.parse('${date}T09:${i.toString().padLeft(2, '0')}:00+05:30'),
    );
  }
}

Finder dots(String p) => find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith(p),
);

// Drift streams leave 0 ms timers on dispose; unmount and flush before the test ends.
void tw(String name, Future<void> Function(WidgetTester) body) =>
    testWidgets(name, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

void main() {
  const wk1 = '2026-12-09T10:00:00+05:30';

  tw('week 1: limit 9, 9 dots, tiles and lists', (tester) async {
    await pump(tester, wk1, seed: (db) => log(db, '2026-12-09', 5));
    expect(find.text('SMOKING · WEEK 1 LIMIT 9'), findsOneWidget);
    expect(dots('dot-filled'), findsNWidgets(5));
    expect(dots('dot-empty'), findsNWidgets(4));
    expect(find.textContaining('of 9 today'), findsOneWidget);
    expect(find.text('68 days'), findsOneWidget);
    expect(find.text('Mon 15 Feb 2027'), findsOneWidget);
    expect(find.text('First one Sun 20 Dec · in 11 days'), findsOneWidget);
    expect(find.text('Not logged'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  tw('money saved: Mon 9, Tue 8 = 54', (tester) async {
    await pump(
      tester,
      '2026-12-09T10:00:00+05:30',
      seed: (db) async {
        await log(db, '2026-12-07', 9);
        await log(db, '2026-12-08', 8);
      },
    );
    expect(find.text('₹54'), findsOneWidget);
  });

  tw('week 10 is smoke-free mode', (tester) async {
    await pump(tester, '2027-02-09T10:00:00+05:30');
    expect(find.text('SMOKE-FREE'), findsOneWidget);
    expect(find.text('Log a slip'), findsOneWidget);
    expect(dots('dot-empty'), findsNothing);
  });

  tw('over the limit: no extra dots, neutral line', (tester) async {
    await pump(tester, wk1, seed: (db) => log(db, '2026-12-09', 11));
    expect(dots('dot-filled'), findsNWidgets(9));
    expect(find.textContaining('Over today'), findsOneWidget);
    expectNoDanger(tester, find.byType(MoreScreen)); // no red, no alarm
  });

  tw('log opens trigger sheet; Undo removes the row', (tester) async {
    final db = await pump(tester, wk1);
    await tester.tap(find.text('+ Log a cigarette'));
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('What triggered it?'), findsOneWidget);
    await tester.tap(find.text('After tea'));
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
    expect(find.text('Logged · 1 today'), findsOneWidget);
    var rows = await tester.runAsync(
      () => db.watchCigarettesBetween('2026-12-09', '2026-12-09').first,
    );
    expect(rows!.single.trigger, 'tea');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Undo'));
    await settle(tester);
    await settle(tester);
    rows = await tester.runAsync(
      () => db.watchCigarettesBetween('2026-12-09', '2026-12-09').first,
    );
    expect(rows, isEmpty);
    await tester.pump(const Duration(seconds: 6));
  });

  for (final (name, b) in [
    ('light', Brightness.light),
    ('dark', Brightness.dark),
  ]) {
    tw('golden $name', (tester) async {
      final key = GlobalKey();
      await pump(
        tester,
        wk1,
        b: b,
        boundary: key,
        seed: (db) => log(db, '2026-12-09', 5),
      );
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/more_$name.png'),
      );
    });
  }

  tw('130% text: no overflow, tiles equal height', (tester) async {
    await pump(tester, wk1, scale: 1.3, seed: (db) => log(db, '2026-12-09', 5));
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(MetricTile).at(0)).height,
      tester.getSize(find.byType(MetricTile).at(1)).height,
    );
  });
}
