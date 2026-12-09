import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recomp_tracker/app/db_providers.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/engine/checkin.dart';
import 'package:recomp_tracker/features/progress/progress_screen.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/metric_tile.dart';
import 'package:recomp_tracker/ui/sparkline.dart';
import 'package:recomp_tracker/ui/theme/app_theme.dart';

import '../../support/no_danger.dart';

final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());

DailyLogData day(String d, {double? w, int? cig, double? sleep}) =>
    DailyLogData(date: d, weightKg: w, cigarettes: cig, sleepH: sleep);

final week1 = [
  day('2026-12-07', w: 66.4, cig: 9),
  day('2026-12-08', w: 66.3, cig: 8),
  day('2026-12-09', w: 66.2),
];
const sets = [
  SetPoint('2026-12-07', 'goblet_squat', 10, 10, null),
  SetPoint('2026-12-09', 'goblet_squat', 12.5, 10, null),
];

Future<String?> pump(
  WidgetTester tester,
  AppDatabase db,
  String iso,
  List<DailyLogData> daily, {
  Brightness brightness = Brightness.light,
  double scale = 1,
  List<SetPoint> setPoints = const [],
  List<PerformanceTestData> tests = const [],
}) async {
  String? pushed;
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const ProgressScreen()),
      GoRoute(
        path: '/progress/chart/:m',
        builder: (_, s) {
          pushed = s.uri.path;
          return const Scaffold(body: Text('chart'));
        },
      ),
    ],
  );
  tester.view.physicalSize = const Size(420, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(
          FixedClock(DateTime.parse('${iso}T07:00:00+05:30')),
        ),
        planProvider.overrideWith((ref) async => plan),
        databaseProvider.overrideWithValue(db),
        allDailyProvider.overrideWith((ref) => Stream.value(daily)),
        measurementsProvider.overrideWith((ref) => Stream.value(const [])),
        testsProvider.overrideWith((ref) => Stream.value(tests)),
        setPointsProvider.overrideWith((ref) => Stream.value(setPoints)),
        stepOffsetProvider.overrideWithValue(0),
      ],
      child: MaterialApp.router(
        theme: buildTheme(brightness),
        routerConfig: router,
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: RepaintBoundary(key: const Key('shot'), child: child!),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return pushed;
}

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  testWidgets('week 1: milestone card, five rows, no chips, info card', (
    tester,
  ) async {
    await pump(tester, db, '2026-12-09', week1, setPoints: sets);
    expect(find.text('Week 1 of 52'), findsOneWidget);
    expect(find.text('NEXT MILESTONE · WEEK 12'), findsOneWidget);
    expect(find.text('28 Feb · 81 days'), findsOneWidget);
    for (final l in ['Weight', 'Waist', 'Pull-ups', 'Push-ups', 'Run']) {
      expect(find.text(l), findsWidgets);
    }
    for (final chip in ['Met', 'Close', 'Behind', '✓ Met']) {
      expect(find.text(chip), findsNothing);
    }
    expect(
      find.text('Your first weekly summary arrives Mon 14 Dec.'),
      findsOneWidget,
    );
  });

  testWidgets('week 4: status chips appear', (tester) async {
    await pump(tester, db, '2026-12-29', week1);
    expect(find.text('Behind'), findsWidgets);
    expect(find.textContaining("Status shows from week 4"), findsNothing);
    expectNoDanger(tester, find.byType(Scaffold)); // no row is ever red
  });

  testWidgets('tiles from fixtures, tap pushes the chart', (tester) async {
    final pushed = await pump(tester, db, '2026-12-09', week1, setPoints: sets);
    expect(find.text('66.2 kg', findRichText: true), findsOneWidget);
    expect(find.text('+0.2 since start'), findsOneWidget);
    expect(find.text('16.7 kg', findRichText: true), findsOneWidget);
    expect(find.text('▲ 3.3 since Mon'), findsOneWidget);
    expect(find.text('8.5', findRichText: true), findsOneWidget);
    expect(find.text('▼ 1.5 vs baseline 10'), findsOneWidget);
    expectNoDanger(tester, find.byType(MetricTile)); // tiles never red
    expect(pushed, isNull);
    await tester.tap(find.text('Weight').last);
    await tester.pumpAndSettle();
    expect(find.text('chart'), findsOneWidget);
  });

  testWidgets('sparkline hidden under 2 points', (tester) async {
    await pump(tester, db, '2026-12-09', [day('2026-12-09', w: 66.2)]);
    expect(
      find.descendant(
        of: find.byType(Sparkline),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
  });

  testWidgets('sparkline drawn with 2+ points', (tester) async {
    await pump(tester, db, '2026-12-09', week1);
    expect(
      find.descendant(
        of: find.byType(Sparkline),
        matching: find.byType(CustomPaint),
      ),
      findsWidgets,
    );
  });

  for (final b in Brightness.values) {
    for (final s in [1.0, 1.3]) {
      testWidgets('golden ${b.name} x$s, no overflow', (tester) async {
        await pump(
          tester,
          db,
          '2026-12-09',
          week1,
          setPoints: sets,
          brightness: b,
          scale: s,
        );
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(const Key('shot')),
          matchesGoldenFile('goldens/progress_home_${b.name}_$s.png'),
        );
      });
    }
  }
}
