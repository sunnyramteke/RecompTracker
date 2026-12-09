import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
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
          snoozeUntil: logged.snoozes['meal:${s.slot}'],
        ),
    TimelineItem(
      key: 'walk:14:00',
      kind: TimelineKind.walk,
      minute: 14 * 60,
      title: '10-min walk',
      status: status('walk:14:00'),
      skipReason: logged.skipReasons['walk:14:00'],
      snoozeUntil: logged.snoozes['walk:14:00'],
    ),
  ];
  return (timeline: timeline, next: const NextUp(NextUpKind.none));
}

late AppDatabase db;

Future<void> pumpToday(
  WidgetTester tester, {
  String at = '2026-12-21T07:30:00+05:30',
  Brightness brightness = Brightness.light,
  double textScale = 1,
  Map<String, String> settings = const {},
}) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // Monday, week 3 (P1_FBA).
        clockProvider.overrideWithValue(FixedClock(DateTime.parse(at))),
        initialSettingsProvider.overrideWithValue(settings),
        planProvider.overrideWith((ref) async => plan),
        databaseProvider.overrideWithValue(db),
        dayEngineProvider.overrideWithValue(fakeEngine),
      ],
      child: MaterialApp(
        theme: buildTheme(brightness),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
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
  // ensureVisible parks it under the app bar; pull it to mid-screen.
  await tester.drag(find.byType(Scrollable).first, const Offset(0, 250));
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

  testWidgets('swipe right marks done, writes the mark, Undo restores', (
    tester,
  ) async {
    await pumpToday(tester);
    await reveal(tester, find.text('10-min walk'), 200);
    await tester.drag(find.text('10-min walk'), const Offset(500, 0));
    await settle(tester);
    expect((await marks(tester)).map((m) => (m.date, m.itemKey, m.state)), [
      ('2026-12-21', 'walk:14:00', 'done'),
    ]);
    expect(find.text('10-min walk marked done'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(await marks(tester), isEmpty);
    await unmount(tester);
  });

  testWidgets('the state button toggles done without a swipe', (tester) async {
    await pumpToday(tester);
    await reveal(tester, find.text('10-min walk'), 200);
    await tester.tap(find.bySemanticsLabel('Mark 10-min walk done'));
    await settle(tester);
    expect((await marks(tester)).single.state, 'done');
    await unmount(tester);
  });

  testWidgets('swipe left: Swap meal only on food rows; skip keeps the row', (
    tester,
  ) async {
    await pumpToday(tester);
    await reveal(tester, find.text('10-min walk'), 200);
    await tester.drag(find.text('10-min walk'), const Offset(-500, 0));
    await settle(tester);
    expect(find.text('Snooze 30 min'), findsOneWidget);
    expect(find.text('Swap meal'), findsNothing);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'travelling');
    await tester.tap(find.text('Save'));
    await settle(tester);
    final skip = (await marks(tester)).single;
    expect((skip.state, skip.reason), ('skipped', 'travelling'));
    expect(find.text('Skipped'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is DayProgressBar && w.done == 0),
      findsOneWidget,
    ); // skipped is not done

    await reveal(tester, find.text('Evening snack'), 200);
    await tester.drag(find.text('Evening snack'), const Offset(-500, 0));
    await settle(tester);
    expect(find.text('Swap meal'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    await tester.tap(find.text('Skip without reason'));
    await settle(tester);
    final eve = (await marks(tester))
        .firstWhere((m) => m.itemKey == 'meal:eve');
    expect((eve.state, eve.reason), ('skipped', null));
    await unmount(tester);
  });

  testWidgets('snooze moves the row 30 min and survives a restart', (
    tester,
  ) async {
    await pumpToday(tester);
    await reveal(tester, find.text('10-min walk'), 200);
    expect(find.text('14:00'), findsOneWidget);
    await tester.drag(find.text('10-min walk'), const Offset(-500, 0));
    await settle(tester);
    await tester.tap(find.text('Snooze 30 min'));
    await settle(tester);
    expect(find.text('14:30'), findsOneWidget);
    expect(find.text('+30 min'), findsOneWidget);
    await unmount(tester);

    await pumpToday(tester); // "restart": same database
    await reveal(tester, find.text('10-min walk'), 200);
    expect(find.text('14:30'), findsOneWidget);
    await unmount(tester);

    await pumpToday(tester, at: '2026-12-22T07:30:00+05:30'); // next day
    await reveal(tester, find.text('10-min walk'), 200);
    expect(find.text('14:00'), findsOneWidget);
    expect(find.text('+30 min'), findsNothing);
    await unmount(tester);
  });

  testWidgets('the protein tile and progress move when lunch is eaten', (
    tester,
  ) async {
    await pumpToday(tester);
    final target = nutritionTargetFor(plan, 3).proteinG.min.toDouble();
    expect(find.text('${formatGrams(target)} to go'), findsOneWidget);
    await reveal(tester, find.text('Lunch'), 200);
    await tester.drag(find.text('Lunch'), const Offset(500, 0));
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
        .toDouble();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
    await settle(tester);
    expect(find.text('${formatGrams(target - protein)} to go'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is DayProgressBar && w.done == 1),
      findsOneWidget,
    );
    await unmount(tester);
  });

  testWidgets('DoneGroup is hidden until something is done, then expands', (
    tester,
  ) async {
    await pumpToday(tester);
    expect(find.byIcon(Icons.expand_more_rounded), findsNothing);
    await reveal(tester, find.text('10-min walk'), 200);
    await tester.drag(find.text('10-min walk'), const Offset(500, 0));
    await settle(tester);
    expect(find.textContaining('1 done'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the creatine chip in the breakfast row logs creatine', (
    tester,
  ) async {
    await pumpToday(tester);
    final chip = find.text('creatine');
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

  testWidgets(
    'stop card: first in the Next Up slot, dismissed until midnight',
    (tester) async {
      await tester.runAsync(
        () => db
            .into(db.workoutSession)
            .insert(
              WorkoutSessionCompanion.insert(
                date: '2026-12-21',
                workoutId: 'P1_UPPER',
                phase: 1,
                week: 3,
                startedAt: DateTime.parse('2026-12-21T06:30:00+05:30'),
                finishedAt: Value(DateTime.parse('2026-12-21T06:40:00+05:30')),
                endReason: Value(SessionEndReason.stopped.name),
              ),
            ),
      );
      await pumpToday(tester);
      expect(find.text('Stop and call your doctor'), findsOneWidget);
      expect(find.text("Add doctor's number"), findsOneWidget);
      expect(find.text('All done for today'), findsNothing);
      await tester.tap(find.text("I've spoken to them"));
      await settle(tester);
      expect(find.text('Stop and call your doctor'), findsNothing);
      final rows = (await tester.runAsync(
        () => db.select(db.stopCardDismissal).get(),
      ))!;
      expect(rows.map((r) => (r.date, r.trigger)), [
        ('2026-12-21', 'chest_pain'),
      ]);
      await unmount(tester);
    },
  );

  testWidgets('app bar is transparent at scroll 0 and glass once scrolled', (
    tester,
  ) async {
    await pumpToday(tester);
    expect(find.byType(GlassLayer), findsNothing);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await settle(tester);
    expect(find.byType(GlassLayer), findsWidgets);
    await unmount(tester);
  });

  for (final b in Brightness.values) {
    testWidgets('no overflow at 130% text, ${b.name}', (tester) async {
      await pumpToday(tester, brightness: b, textScale: 1.3);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  }

  testWidgets('before the plan starts the screen still renders', (
    tester,
  ) async {
    await pumpToday(tester, at: '2026-12-01T09:00:00+05:30');
    expect(find.textContaining('Plan starts'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  for (final b in Brightness.values) {
    testWidgets('golden, ${b.name}', (tester) async {
      await pumpToday(tester, brightness: b);
      await expectLater(
        find.byType(TodayScreen),
        matchesGoldenFile('goldens/today_${b.name}.png'),
      );
      await unmount(tester);
    });
  }
}
