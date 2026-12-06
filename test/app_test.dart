import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/app/app.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());

/// Pumps the app with the clock at 07:00 IST on [iso] and the disclaimer flag at [flag].
Future<void> pumpAt(WidgetTester tester, String iso, File flag) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [
      clockProvider.overrideWithValue(FixedClock(DateTime.parse('${iso}T07:00:00+05:30'))),
      planProvider.overrideWith((ref) async => plan),
      disclaimerFlagProvider.overrideWith((ref) async => flag),
    ],
    child: const RecompApp(),
  ));
  await tester.pumpAndSettle();
}

void main() {
  late Directory tmp;
  late File seen;
  setUp(() {
    tmp = Directory.systemTemp.createTempSync('app_test');
    seen = File('${tmp.path}/seen')..createSync();
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  testWidgets('first launch shows the disclaimer once', (tester) async {
    final flag = File('${tmp.path}/flag');
    await pumpAt(tester, '2026-12-07', flag);
    expect(find.textContaining('does not replace your doctor'), findsOneWidget);
    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();
    expect(flag.existsSync(), isTrue);
  });

  testWidgets('before start', (tester) async {
    await pumpAt(tester, '2026-12-06', seen);
    expect(find.text('Plan starts 7 December'), findsOneWidget);
  });

  testWidgets('week 1 shows P0_LIGHT, no deload badge', (tester) async {
    await pumpAt(tester, '2026-12-07', seen);
    expect(find.text('Week 1'), findsOneWidget);
    expect(find.text('Light full body'), findsOneWidget);
    expect(find.text('Deload'), findsNothing);
  });

  testWidgets('week 8 shows deload badge and P1_FBB', (tester) async {
    await pumpAt(tester, '2027-01-25', seen);
    expect(find.text('Week 8'), findsOneWidget);
    expect(find.text('Deload'), findsOneWidget);
    expect(find.text('Full Body B'), findsOneWidget);
  });

  testWidgets('week 53 shows plan complete', (tester) async {
    await pumpAt(tester, '2027-12-06', seen);
    expect(find.text('Plan complete — import the next plan'), findsOneWidget);
  });

  testWidgets('plan tab → workout → cue in 2 taps', (tester) async {
    await pumpAt(tester, '2026-12-07', seen);
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Full Body A'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Elbows inside knees, chest tall'), findsOneWidget);
  });
}
