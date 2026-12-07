import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/engine/day_timeline.dart';
import 'package:recomp_tracker/engine/next_up.dart';
import 'package:recomp_tracker/engine/nutrition.dart';
import 'package:recomp_tracker/features/today/today_screen.dart';
import 'package:recomp_tracker/features/today/today_snapshot.dart';
import 'package:recomp_tracker/plan/plan.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/ui.dart';

final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());

/// Stand-in for the US-42 engine: one row per non-empty meal slot (creatine
/// with breakfast) plus the 14:00 walk; status from the logged marks and meals.
DayRun fakeEngine(
  Plan _,
  TodayDay t,
  DayLogged logged,
  TodayRows _,
  DateTime _,
) {
  TimelineStatus status(String key, {bool eaten = false}) =>
      eaten || logged.marks[key] == 'done'
      ? TimelineStatus.done
      : logged.marks[key] == 'skipped'
      ? TimelineStatus.skipped
      : TimelineStatus.upcoming;
  final timeline = [
    for (final s in t.menu)
      if (s.items.isNotEmpty)
        TimelineItem(
          key: 'meal:${s.slot}',
          kind: TimelineKind.meal,
          minute: hhmmMinute(s.time)!,
          title: s.slot,
          mealSlot: s.slot,
          status: status(
            'meal:${s.slot}',
            eaten: logged.eatenSlots.contains(s.slot),
          ),
          supplements: [
            if (s.slot == 'bf')
              ...t.supplements.where((x) => x.id == 'creatine'),
          ],
          skipReason: logged.skipReasons['meal:${s.slot}'],
        ),
    TimelineItem(
      key: 'walk:14:00',
      kind: TimelineKind.walk,
      minute: 14 * 60,
      title: '10-min walk',
      status: status('walk:14:00'),
      skipReason: logged.skipReasons['walk:14:00'],
    ),
  ];
  return (timeline: timeline, next: const NextUp(NextUpKind.none));
}

late AppDatabase db;

Future<void> pumpToday(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // Monday, week 3 (P1_FBA).
        clockProvider.overrideWithValue(
          FixedClock(DateTime.parse('2026-12-21T07:30:00+05:30')),
        ),
        planProvider.overrideWith((ref) async => plan),
        databaseProvider.overrideWithValue(db),
        dayEngineProvider.overrideWithValue(fakeEngine),
      ],
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        home: const TodayScreen(),
      ),
    ),
  );
  await settle(tester);
}

/// Lets drift's streams deliver outside fake-async, then rebuilds.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(seconds: 1)); // ring / sheet animations
}

/// Scrolls [f] fully into view.
Future<void> reveal(WidgetTester tester, Finder f, double delta) async {
  await tester.scrollUntilVisible(
    f,
    delta,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(f);
  await tester.pump(const Duration(seconds: 1));
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

Future<List<TimelineLogData>> marks(WidgetTester tester) async =>
    (await tester.runAsync(() => db.select(db.timelineLog).get()))!;

void main() {
  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
  });

  testWidgets('swipe right ticks a row, swipe left skips with a reason', (
    tester,
  ) async {
    await pumpToday(tester);
    final walk = find.text('14:00  10-min walk');
    await reveal(tester, walk, 200);
    await tester.drag(walk, const Offset(500, 0));
    await settle(tester);
    expect((await marks(tester)).map((m) => (m.date, m.itemKey, m.state)), [
      ('2026-12-21', 'walk:14:00', 'done'),
    ]);
    expect(find.text('10-min walk: done'), findsOneWidget); // undo snackbar

    final snack = find.text('16:30  eve');
    await reveal(tester, snack, 200);
    await tester.drag(snack, const Offset(-500, 0));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'travelling');
    await tester.tap(find.text('Skip'));
    await settle(tester);
    final skip = (await marks(tester))
        .firstWhere((m) => m.itemKey == 'meal:eve');
    expect((skip.state, skip.reason), ('skipped', 'travelling'));
    expect(find.textContaining('Skipped: travelling'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the protein ring moves when lunch is marked eaten', (
    tester,
  ) async {
    await pumpToday(tester);
    final target = nutritionTargetFor(plan, 3).proteinG.min.round();
    expect(find.text('0/$target'), findsOneWidget);
    final lunch = find.text('13:30  lunch');
    await reveal(tester, lunch, 200);
    await tester.drag(lunch, const Offset(500, 0));
    await settle(tester);
    await settle(tester); // saveMeal writes twice
    final day = resolveToday(
      plan,
      DateTime.utc(2026, 12, 21),
      const TodayRows(),
    );
    final protein = day.menu
        .firstWhere((s) => s.slot == 'lunch')
        .macros
        .proteinG
        .round();
    await reveal(tester, find.text('$protein/$target'), -200);
    expect(find.text('$protein/$target'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the creatine chip in the breakfast row logs creatine', (
    tester,
  ) async {
    await pumpToday(tester);
    final chip = find.widgetWithText(FilterChip, 'Creatine monohydrate');
    await reveal(tester, chip, 200);
    await tester.tap(chip);
    await settle(tester);
    final rows = (await tester.runAsync(
      () => db.select(db.supplementLog).get(),
    ))!;
    expect(rows.map((r) => (r.date, r.supplementId, r.taken, r.time)), [
      ('2026-12-21', 'creatine', true, '07:30'),
    ]);
    await unmount(tester);
  });
}
