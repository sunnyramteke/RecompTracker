// Android device only: `flutter test integration_test/home_widget_test.dart -d <device>`.
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_widget/home_widget.dart';
import 'package:integration_test/integration_test.dart';
import 'package:recomp_tracker/app/app.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/plan/plan_loader.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/widget/home_widget_sync.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final iso in ['2026-12-07T06:15:00', '2026-12-07T13:00:00']) {
    testWidgets('widget Next Up equals Today\'s at $iso IST', (tester) async {
      final now = DateTime.parse('$iso+05:30');
      final db = AppDatabase(NativeDatabase.memory());
      final plan = parsePlan(await rootBundle.loadString(planAsset));
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            clockProvider.overrideWithValue(FixedClock(now)),
            planProvider.overrideWith((ref) async => plan),
            databaseProvider.overrideWithValue(db),
            initialSettingsProvider.overrideWithValue({kDisclaimer: '1'}),
          ],
          child: const RecompApp(),
        ),
      );
      await tester.pumpAndSettle();

      await refreshHomeWidget(db, plan, now);
      final title = await HomeWidget.getWidgetData<String>('title');
      expect(title, isNotNull);
      expect(find.textContaining(title!), findsWidgets);
      expect(
        await HomeWidget.getWidgetData<String>('protein'),
        matches(r'g · .*(to go|done)$'),
      );
    });
  }
}
