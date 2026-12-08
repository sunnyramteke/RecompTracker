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

void main() {
  testWidgets('craving timer reaches "Craving passed?" by wall clock; Yes logs '
      'a resisted craving', (tester) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = AppDatabase(NativeDatabase.memory());
    final clock = _MovableClock();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(clock),
          databaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: const CravingScreen(),
        ),
      ),
    );
    expect(find.text('4:00'), findsOneWidget);
    expect(find.text('Breathe in'), findsOneWidget);

    clock.t = clock.t.add(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Breathe out'), findsOneWidget);
    await tester.tap(find.text('Drink water'));

    // Screen off for 4 minutes: one tick after waking shows the prompt.
    clock.t = clock.t.add(const Duration(minutes: 4));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Craving passed?'), findsOneWidget);

    await tester.tap(find.text('Yes'));
    final rows = (await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      return db.select(db.cravingLog).get();
    }))!;
    expect(rows.single.resisted, isTrue);
    expect(rows.single.action, 'water');
    expect(rows.single.date, '2026-12-08');
    await tester.pumpAndSettle();
  });
}
