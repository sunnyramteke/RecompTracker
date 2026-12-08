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

void main() {
  testWidgets('smoke-free mode in week 10, slip text after the quit date', (
    tester,
  ) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = AppDatabase(NativeDatabase.memory());
    final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());
    await tester.runAsync(
      () => db.logCigarette(
        '2027-02-16',
        DateTime.parse('2027-02-16T09:00:00+05:30'),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(
            FixedClock(DateTime.parse('2027-02-16T10:00:00+05:30')),
          ),
          planProvider.overrideWith((ref) async => plan),
          databaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: const SmokingScreen(),
        ),
      ),
    );
    final slip = find.text('Slips happen. Your quit date still stands.');
    for (var i = 0; i < 20 && slip.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(find.text('smoke-free days'), findsOneWidget);
    expect(
      find.text('Slips happen. Your quit date still stands.'),
      findsOneWidget,
    );
    expect(find.text('Log a cigarette'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
