import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/features/habits/smoking_screen.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/ui.dart';

Future<void> _pump(
  WidgetTester tester,
  Brightness b,
  double scale, {
  double h = 800,
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tester.view.physicalSize = Size(400, h);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = AppDatabase(NativeDatabase.memory());
  final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());
  await tester.runAsync(() async {
    await db.logCigarette(
      '2026-12-08',
      DateTime.parse('2026-12-08T09:00:00+05:30'),
      trigger: 'tea',
    );
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(
          FixedClock(DateTime.parse('2026-12-09T10:00:00+05:30')),
        ),
        planProvider.overrideWith((ref) async => plan),
        databaseProvider.overrideWithValue(db),
      ],
      child: MaterialApp(
        theme: buildTheme(b),
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: const SmokingScreen(),
      ),
    ),
  );
  final insight = find.textContaining('Most cigarettes');
  for (var i = 0; i < 20 && insight.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

Future<void> _end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('insight, milestones with source, quitline Call', (tester) async {
    await _pump(tester, Brightness.light, 1, h: 1600);
    expect(
      find.textContaining('Most cigarettes this week came after tea'),
      findsOneWidget,
    );
    expect(find.text("WHAT'S IMPROVING"), findsOneWidget);
    expect(find.text('20 minutes'), findsOneWidget);
    expect(find.textContaining('Source: WHO'), findsOneWidget);
    expect(find.textContaining('Quitline 1800'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsWidgets);
    await _end(tester);
  });

  for (final b in Brightness.values) {
    testWidgets('golden smoking details ${b.name}', (tester) async {
      await _pump(tester, b, 1);
      await expectLater(
        find.byType(SmokingScreen),
        matchesGoldenFile('../goldens/p3_smoking_${b.name}.png'),
      );
      await _end(tester);
    });
  }

  testWidgets('130% text: no overflow', (tester) async {
    await _pump(tester, Brightness.dark, 1.3);
    expect(tester.takeException(), isNull);
    await _end(tester);
  });
}
