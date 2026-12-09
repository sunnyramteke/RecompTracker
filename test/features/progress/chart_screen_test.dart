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
import 'package:recomp_tracker/features/progress/chart_providers.dart';
import 'package:recomp_tracker/features/progress/chart_screen.dart';
import 'package:recomp_tracker/features/progress/past_summaries_screen.dart';
import 'package:recomp_tracker/features/progress/progress_providers.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/theme/app_colors.dart';
import 'package:recomp_tracker/ui/theme/app_theme.dart';

final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());
final today = DateTime(2026, 12, 9);

String key(int i) => dateKey(plan.startDate.add(Duration(days: i)));

List<DailyLogData> weights(int n, {int from = 0}) => [
  for (var i = from; i < from + n; i++)
    DailyLogData(date: key(i), weightKg: 66 - i / 100),
];

ProgressData data(List<DailyLogData> daily, {List<SetPoint> sets = const []}) =>
    ProgressData(
      daily: daily,
      measurements: const [],
      tests: const [],
      sets: sets,
      trained: const {},
      pbs: const [],
      photos: const [],
      runs: const [],
    );

ChartSpec spec(String metric, ProgressData d, {int days = 28}) =>
    buildChartSpec(metric, plan, d, today, AppColors.of(_ctx), days: days);

late BuildContext _ctx;

Future<AppDatabase> pump(
  WidgetTester tester,
  List<DailyLogData> daily, {
  String metric = 'weight',
  Brightness brightness = Brightness.light,
  double scale = 1,
  List<SetPoint> sets = const [],
}) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => ChartScreen(metric: metric),
      ),
      GoRoute(
        path: '/more/log',
        builder: (_, s) =>
            Scaffold(body: Text('LOG ${s.uri.queryParameters['date']}')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(
          FixedClock(DateTime.parse('2026-12-09T07:00:00+05:30')),
        ),
        planProvider.overrideWith((ref) async => plan),
        databaseProvider.overrideWithValue(db),
        allDailyProvider.overrideWith((ref) => Stream.value(daily)),
        measurementsProvider.overrideWith((ref) => Stream.value(const [])),
        testsProvider.overrideWith((ref) => Stream.value(const [])),
        setPointsProvider.overrideWith((ref) => Stream.value(sets)),
        stepOffsetProvider.overrideWithValue(0),
      ],
      child: MaterialApp.router(
        theme: buildTheme(brightness),
        routerConfig: router,
        builder: (c, w) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: w!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return db;
}

void main() {
  testWidgets('weight band runs from 66 kg (week 0) to 62-63 kg (week 12)', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Builder(
          builder: (c) {
            _ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final (low, high) = spec('weight', data(weights(3))).band!;
    expect((low.first.x, low.first.y, high.first.y), (0, 66, 66));
    final w12 = low.indexWhere((p) => p.x == 84);
    expect((low[w12].y, high[w12].y), (62, 63));
    for (final n in [0, 1, 365]) {
      final s = spec('weight', data(weights(n)), days: 0);
      expect(s.entries, hasLength(n));
      expect(s.semantics, contains('$n entries'));
    }
    expect(spec('weight', data(weights(0))).headline, '—');
    expect(spec('weight', data(weights(3))).headline, '66.0 kg');
    final all = {for (final m in chartMetrics) m: spec(m, data(weights(2)))};
    expect(all, hasLength(7));
  });

  testWidgets('range chips filter the entries list', (tester) async {
    await pump(tester, weights(60, from: -50)); // 50 days before start .. day 9
    await tester.pumpAndSettle();
    Finder rows() => find.textContaining(' kg');
    expect(find.text('✓ 4 wk'), findsOneWidget);
    final four = rows().evaluate().length;
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('✓ All'), findsOneWidget);
    expect(rows().evaluate().length, greaterThan(four));
  });

  testWidgets('long-press on an entry opens that day log', (tester) async {
    await pump(tester, weights(10));
    await tester.ensureVisible(find.text('Tue 8 Dec'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Tue 8 Dec'));
    await tester.pumpAndSettle();
    expect(find.text('LOG 2026-12-08'), findsOneWidget);
  });

  testWidgets('series are distinguishable without colour (glyph legend)', (
    tester,
  ) async {
    final sets = [
      for (var i = 0; i < 3; i++) ...[
        SetPoint(key(i), 'goblet_squat', 10.0 + i, 10, null),
        SetPoint(key(i), 'deadlift', 20.0 + i, 5, null),
      ],
    ];
    await pump(tester, const [], metric: 'lifts', sets: sets);
    expect(find.text('● Goblet squat'), findsOneWidget);
    expect(find.text('■ Deadlift'), findsOneWidget);
    expect(find.text('✕ Bench'), findsOneWidget);
  });

  testWidgets('unknown metric shows an empty state', (tester) async {
    await pump(tester, const [], metric: 'nope');
    expect(find.text('No such chart'), findsOneWidget);
  });

  testWidgets('empty: no chart, no entries', (tester) async {
    await pump(tester, const []);
    expect(find.text('No data yet'), findsOneWidget);
    expect(find.text('Nothing logged in this range.'), findsOneWidget);
  });

  for (final b in Brightness.values) {
    testWidgets('golden weight chart ${b.name}', (tester) async {
      await pump(tester, weights(10), brightness: b);
      await expectLater(
        find.byType(ChartScreen),
        matchesGoldenFile('goldens/chart_weight_${b.name}.png'),
      );
    });
  }

  testWidgets('130% text: no overflow', (tester) async {
    await pump(tester, weights(10), scale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('past summaries: empty states and milestone result', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(
            FixedClock(DateTime.parse('2026-12-09T07:00:00+05:30')),
          ),
          planProvider.overrideWith((ref) async => plan),
          databaseProvider.overrideWithValue(db),
          allDailyProvider.overrideWith((ref) => Stream.value(const [])),
          measurementsProvider.overrideWith((ref) => Stream.value(const [])),
          testsProvider.overrideWith((ref) => Stream.value(const [])),
          setPointsProvider.overrideWith((ref) => Stream.value(const [])),
          stepOffsetProvider.overrideWithValue(0),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: const PastSummariesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('The first one arrives after week 1.'), findsOneWidget);
    expect(find.textContaining('is the first milestone'), findsOneWidget);
  });
}
