import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/app/db_providers.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/features/progress/weekly_summary_card.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/theme/app_theme.dart';

final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());

Future<void> pumpCard(
  WidgetTester tester,
  AppDatabase db,
  String iso,
  List<DailyLogData> daily,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(
          FixedClock(DateTime.parse('${iso}T07:00:00+05:30')),
        ),
        planProvider.overrideWith((ref) async => plan),
        databaseProvider.overrideWithValue(db),
        // drift streams keep timers alive in widget tests.
        allDailyProvider.overrideWith((ref) => Stream.value(daily)),
        measurementsProvider.overrideWith((ref) => Stream.value(const [])),
        testsProvider.overrideWith((ref) => Stream.value(const [])),
        setPointsProvider.overrideWith((ref) => Stream.value(const [])),
        stepOffsetProvider.overrideWithValue(0),
      ],
      child: MaterialApp(
        theme: ThemeData(extensions: const [AppAccents.light]),
        home: const Scaffold(body: WeeklySummaryTodayCard()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  final daily = [
    for (var i = 0; i < 7; i++)
      DailyLogData(
        date: '2026-12-${14 + i}',
        weightKg: 65.0,
        steps: 7000,
        proteinHit: true,
        cigarettes: i < 2 ? 1 : 0,
      ),
  ];

  testWidgets('Monday: generates last week once, shows it until dismissed', (
    tester,
  ) async {
    await db.logCraving(
      '2026-12-15',
      DateTime.utc(2026, 12, 15),
      resisted: true,
    );
    await pumpCard(tester, db, '2026-12-21', daily); // Monday, week 3
    expect(find.text('Week 2 summary'), findsOneWidget);
    expect(find.text('Focus next week: Get all sessions in'), findsOneWidget);
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.textContaining('5 smoke-free days'), findsOneWidget);
    expect(find.textContaining('1 cravings resisted'), findsOneWidget);
    final row = await db.select(db.weeklySummary).getSingle();
    expect(row.week, 2);
    expect((jsonDecode(row.json) as Map)['proteinDays'], 7);

    await tester.tapAt(const Offset(10, 10)); // close the sheet
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dismiss'));
    await tester.pumpAndSettle();
    expect(find.text('Week 2 summary'), findsNothing);
    expect((await db.select(db.weeklySummary).getSingle()).dismissed, true);
  });

  testWidgets('not shown on other days, in week 1, or after an empty week', (
    tester,
  ) async {
    await pumpCard(tester, db, '2026-12-22', daily); // Tuesday
    expect(find.textContaining('summary'), findsNothing);
    await pumpCard(tester, db, '2026-12-07', const []); // Monday, week 1
    expect(find.textContaining('summary'), findsNothing);
    await pumpCard(tester, db, '2026-12-28', daily); // week 3 had no logs
    expect(find.textContaining('summary'), findsNothing);
    expect(await db.select(db.weeklySummary).get(), isEmpty);
  });
}
