import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recomp_tracker/app/db_providers.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/content/content_repository.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/features/exercise/exercise_library_screen.dart';
import 'package:recomp_tracker/features/train/train_screen.dart';
import 'package:recomp_tracker/features/train/week_strip.dart';
import 'package:recomp_tracker/plan/plan_loader.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final plan = parsePlan(File(planAsset).readAsStringSync());
  late Content content;
  late AppDatabase db;
  setUpAll(() async => content = await loadContent(rootBundle));
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> pump(
    WidgetTester t,
    Widget screen, {
    String iso = '2026-12-09', // Wed of week 1
    Brightness brightness = Brightness.light,
    double scale = 1,
    bool light = false,
  }) async {
    t.view.physicalSize = const Size(400, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final now = DateTime.parse('${iso}T07:00:00+05:30');
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(FixedClock(now)),
          nowProvider.overrideWith((ref) => now),
          planProvider.overrideWith((ref) async => plan),
          contentProvider.overrideWith((ref) async => content),
          databaseProvider.overrideWithValue(db),
          lightDayProvider.overrideWith((ref) => light),
          recentLogsProvider.overrideWith((ref) => Stream.value(const [])),
          unfinishedSessionProvider.overrideWith((ref) => Stream.value(null)),
        ],
        child: MaterialApp.router(
          theme: buildTheme(brightness),
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          routerConfig: GoRouter(
            routes: [GoRoute(path: '/', builder: (_, _) => screen)],
          ),
        ),
      ),
    );
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await t.pumpAndSettle();
  }

  Future<void> tapDay(WidgetTester t, String weekday) async {
    await t.tap(
      find.descendant(of: find.byType(WeekStrip), matching: find.text(weekday)),
    );
    await t.pumpAndSettle();
  }

  void buttons(List<String> shown, List<String> hidden) {
    for (final s in shown) {
      expect(find.widgetWithText(AppButton, s), findsOneWidget, reason: s);
    }
    for (final s in hidden) {
      expect(find.widgetWithText(AppButton, s), findsNothing, reason: s);
    }
  }

  testWidgets('today not done: Preview + Start; strip shows week 1', (t) async {
    await pump(t, const TrainScreen());
    buttons(['Preview', 'Start'], ['View summary', 'Log it now']);
    expect(find.text('0 of 6 sessions'), findsOneWidget);
    expect(find.text('Light full body'), findsWidgets);
  });

  testWidgets('future day: Preview only; missed: Log it now; rest: yoga', (
    t,
  ) async {
    await pump(t, const TrainScreen());
    await tapDay(t, 'Fri');
    buttons(['Preview'], ['Start', 'Log it now']);
    await tapDay(t, 'Mon');
    buttons(['Log it now'], ['Start', 'Preview']);
    await tapDay(t, 'Sun');
    buttons(['Open yoga checklist'], ['Start', 'Preview']);
  });

  testWidgets('done day: View summary + Exercises with the log line', (
    t,
  ) async {
    await db
        .into(db.workoutSession)
        .insert(
          WorkoutSessionCompanion.insert(
            date: '2026-12-09',
            workoutId: 'P0_LIGHT',
            phase: 0,
            week: 1,
            startedAt: DateTime.parse('2026-12-09T06:34:00+05:30'),
            finishedAt: Value(DateTime.parse('2026-12-09T07:26:00+05:30')),
          ),
        );
    await pump(t, const TrainScreen());
    buttons(['View summary'], ['Start']);
    expect(find.text('Exercises'), findsWidgets);
    expect(find.textContaining('Done 06:34 · 52 min'), findsOneWidget);
    expect(find.text('1 of 6 sessions'), findsOneWidget);
  });

  testWidgets('deload badge in week 8', (t) async {
    await pump(t, const TrainScreen(), iso: '2027-01-27');
    expect(find.text('Deload'), findsWidgets);
  });

  testWidgets('Light day badge on a light day', (t) async {
    await pump(t, const TrainScreen(), light: true);
    expect(find.text('Light day'), findsWidgets);
  });

  testWidgets('library: "pull" finds pulling exercises with This week on', (
    t,
  ) async {
    await pump(t, const ExerciseLibraryScreen());
    await t.enterText(find.byType(TextField), 'pull');
    await t.pumpAndSettle();
    // lat pulldown, pull-up, pull-up negative, pull-through, face pull
    expect(find.byType(ExerciseThumb), findsNWidgets(5));
    expect(find.textContaining('This week'), findsOneWidget); // still on
    for (final name in [
      'Lat pulldown',
      'Pull-up',
      'Pull-up negative',
      'Pull-through',
      'Face pull',
    ]) {
      expect(
        find.textContaining(RegExp(name, caseSensitive: false)),
        findsWidgets,
        reason: name,
      );
    }
  });

  for (final b in Brightness.values) {
    testWidgets('golden train home ${b.name}', (t) async {
      await pump(t, const TrainScreen(), brightness: b);
      await expectLater(
        find.byType(TrainScreen),
        matchesGoldenFile('goldens/train_home_${b.name}.png'),
      );
    });
    testWidgets('golden library ${b.name}', (t) async {
      await pump(t, const ExerciseLibraryScreen(), brightness: b);
      await expectLater(
        find.byType(ExerciseLibraryScreen),
        matchesGoldenFile('goldens/library_${b.name}.png'),
      );
    });
  }

  testWidgets('130% text: no overflow on Train and library', (t) async {
    await pump(t, const TrainScreen(), scale: 1.3, brightness: Brightness.dark);
    expect(t.takeException(), isNull);
    await pump(
      t,
      const ExerciseLibraryScreen(),
      scale: 1.3,
      brightness: Brightness.dark,
    );
    expect(t.takeException(), isNull);
  });
}
