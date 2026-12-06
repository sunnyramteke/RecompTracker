import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/app/app.dart';
import 'package:recomp_tracker/app/db_providers.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());

late AppDatabase db;

/// Pumps the app with the clock at 07:00 IST on [iso]; [seen] = disclaimer already acknowledged.
Future<void> pumpAt(WidgetTester tester, String iso, bool seen) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [
      clockProvider.overrideWithValue(FixedClock(DateTime.parse('${iso}T07:00:00+05:30'))),
      planProvider.overrideWith((ref) async => plan),
      databaseProvider.overrideWithValue(db),
      // drift streams keep timers alive; the widget tests don't need logs.
      recentLogsProvider.overrideWith((ref) => Stream.value(const [])),
      initialSettingsProvider.overrideWithValue({if (seen) kDisclaimer: '1'}),
    ],
    child: const RecompApp(),
  ));
  await tester.pumpAndSettle();
}

void main() {
  // Not closed: close() never completes inside testWidgets' fake-async zone.
  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
    router.go('/today'); // the router is global and keeps its location between tests
  });

  testWidgets('first launch shows the disclaimer once', (tester) async {
    await pumpAt(tester, '2026-12-07', false);
    expect(find.textContaining('does not replace your doctor'), findsOneWidget);
    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();
    expect(find.textContaining('does not replace your doctor'), findsNothing);
  });

  testWidgets('before start', (tester) async {
    await pumpAt(tester, '2026-12-06', true);
    expect(find.text('Plan starts 7 December'), findsOneWidget);
  });

  testWidgets('week 1 shows P0_LIGHT, no deload badge', (tester) async {
    await pumpAt(tester, '2026-12-07', true);
    expect(find.text('Week 1'), findsOneWidget);
    expect(find.text('Light full body'), findsOneWidget);
    expect(find.text('Deload'), findsNothing);
  });

  testWidgets('week 8 shows deload badge and P1_FBB', (tester) async {
    await pumpAt(tester, '2027-01-25', true);
    expect(find.text('Week 8'), findsOneWidget);
    expect(find.text('Deload'), findsOneWidget);
    expect(find.text('Full Body B'), findsOneWidget);
  });

  testWidgets('week 53 shows plan complete', (tester) async {
    await pumpAt(tester, '2027-12-06', true);
    expect(find.text('Plan complete — import the next plan'), findsOneWidget);
  });

  testWidgets('plan tab → workout → cue in 2 taps', (tester) async {
    await pumpAt(tester, '2026-12-07', true);
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Full Body A'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Elbows inside knees, chest tall'), findsOneWidget);
  });

  testWidgets('workout player: save a set → logged, rest timer runs', (tester) async {
    await pumpAt(tester, '2026-12-21', true); // P1_FBA
    await tester.tap(find.text('Start workout').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save set'));
    final rows = (await tester.runAsync(() async {
      for (var i = 0; i < 40; i++) {
        final r = await db.select(db.setLog).get();
        if (r.isNotEmpty) return r;
        await Future.delayed(const Duration(milliseconds: 50));
      }
      return <SetLogData>[];
    }))!;
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    expect(rows.single.setNo, 1);
    expect(find.textContaining('Rest '), findsOneWidget);
    await tester.tap(find.text('Skip')); // cancels the periodic timer
    await tester.pumpWidget(const SizedBox()); // unmount; drift stream cleanup timers are flushed below
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
    await tester.pump(const Duration(milliseconds: 100));
  });
}
