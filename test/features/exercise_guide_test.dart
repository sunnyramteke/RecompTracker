import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/content/content_repository.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/features/exercise/exercise_guide.dart';
import 'package:recomp_tracker/plan/plan.dart';
import 'package:recomp_tracker/plan/plan_loader.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Plan plan;
  late Content content;
  late AppDatabase db;
  setUpAll(() async {
    plan = parsePlan(File(planAsset).readAsStringSync());
    content = await loadContent(rootBundle);
  });
  setUp(() => db = AppDatabase(NativeDatabase.memory()));

  Future<void> pumpGuide(
    WidgetTester tester,
    String id, {
    Plan? withPlan,
    Content? withContent,
    ValueChanged<String>? onOpen,
    bool disableAnimations = false,
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1; // tall view: ListView builds every row
    tester.view.physicalSize = const Size(800, 4000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          planProvider.overrideWith((ref) async => withPlan ?? plan),
          contentProvider.overrideWith((ref) async => withContent ?? content),
          databaseProvider.overrideWithValue(db),
          exerciseHistoryProvider.overrideWith((ref, args) async => []),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(400, 800),
              disableAnimations: disableAnimations,
              textScaler: TextScaler.linear(textScale),
            ),
            child: Scaffold(
              body: ExerciseGuide(id: id, onOpen: onOpen ?? (_) {}),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('every plan exercise and substitute opens a guide', (
    tester,
  ) async {
    final ids = {
      for (final e in plan.workouts.values.expand((w) => w.exercises)) ...[
        e.id,
        ...e.substitutes,
      ],
    };
    expect(ids.length, greaterThanOrEqualTo(38));
    var close = 0, none = 0;
    for (final id in ids) {
      final ex = content.library.exercises[id]!;
      await pumpGuide(tester, id);
      expect(find.text('DO'), findsOneWidget, reason: id);
      expect(find.text(ex.cues.first), findsOneWidget, reason: id);
      expect(find.text(ex.mistakes.first), findsOneWidget, reason: id);
      final caption = find.text('Photo shows a close variation');
      expect(caption, ex.match == 'close' ? findsOneWidget : findsNothing);
      expect(
        find.byType(ExercisePlaceholder),
        ex.images.isEmpty ? findsOneWidget : findsNothing,
        reason: id,
      );
      if (ex.match == 'close') close++;
      if (ex.images.isEmpty) none++;
    }
    expect((close, none), (10, 2));
  });

  testWidgets('guide has no overflow at 130% text', (tester) async {
    await pumpGuide(tester, 'squat', textScale: 1.3);
    expect(find.text('DO'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('substitute opens its guide', (tester) async {
    String? opened;
    await pumpGuide(tester, 'squat', onOpen: (id) => opened = id);
    await tester.tap(find.text('Goblet squat'));
    expect(opened, 'goblet_squat');
  });

  testWidgets('no library entry: plan cue and a placeholder, no crash', (
    tester,
  ) async {
    final cue = plan.workouts.values
        .expand((w) => w.exercises)
        .firstWhere((e) => e.id == 'face_pull')
        .cue;
    final empty = Content(
      const ExerciseLibrary(exercises: {}),
      content.recipes,
    );
    await pumpGuide(tester, 'face_pull', withContent: empty);
    expect(find.text(cue), findsOneWidget);
    expect(find.byType(EmptyState), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'ImageFlip cross-fades, pauses on tap, side by side without motion',
    (tester) async {
      const images = [
        'assets/exercises/Face_Pull/0.jpg',
        'assets/exercises/Face_Pull/1.jpg',
      ];
      Widget flip(bool still) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(400, 800),
            disableAnimations: still,
          ),
          child: const ImageFlip(images: images, placeholder: SizedBox()),
        ),
      );
      await tester.pumpWidget(flip(false));
      expect(find.text('Start'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Finish'), findsOneWidget);
      await tester.tap(find.byType(ImageFlip)); // pause
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('Finish'), findsOneWidget);
      await tester.fling(find.byType(ImageFlip), const Offset(-300, 0), 1000);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Start'), findsOneWidget);
      await tester.pumpWidget(const SizedBox()); // dispose cancels the timer

      await tester.pumpWidget(flip(true));
      expect(find.byType(Image), findsNWidgets(2));
      expect(find.text('Start'), findsOneWidget);
      expect(find.text('Finish'), findsOneWidget);
    },
  );
}
