import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/content/content_repository.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/features/food/batch_cook_screen.dart';
import 'package:recomp_tracker/plan/plan.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Plan plan;
  late Content content;
  setUpAll(() async {
    plan = parsePlan(File('assets/plan/plan.json').readAsStringSync());
    content = await loadContent(rootBundle);
  });

  Future<void> pump(WidgetTester tester, Widget screen, String iso) async {
    tester.view.devicePixelRatio = 1; // tall view: ListView builds every row
    tester.view.physicalSize = const Size(800, 4000);
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => screen),
        GoRoute(
          path: '/food/recipe/:id',
          builder: (_, s) => Text('recipe ${s.pathParameters['id']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(
            FixedClock(DateTime.parse('${iso}T07:00:00+05:30')),
          ),
          planProvider.overrideWith((ref) async => plan),
          contentProvider.overrideWith((ref) async => content),
        ],
        child: MaterialApp.router(
          theme: ThemeData(extensions: const [AppAccents.light]),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Sunday shows next week: chicken curry x4, dal x5, hung curd x5',
    (tester) async {
      await pump(tester, const BatchCookScreen(), '2026-12-13');
      expect(find.text('Batch cook for 14 Dec – 20 Dec'), findsOneWidget);
      expect(find.text('Light chicken curry × 4'), findsOneWidget);
      expect(find.text('Dal tadka × 5'), findsOneWidget);
      expect(find.text('Hung curd (chakka) × 5'), findsOneWidget);
      expect(
        find.textContaining('600 g Boneless chicken breast'),
        findsOneWidget,
      );
      await tester.tap(find.text('Dal tadka × 5'));
      await tester.pumpAndSettle();
      expect(find.text('recipe dal_tadka'), findsOneWidget);
    },
  );
}
