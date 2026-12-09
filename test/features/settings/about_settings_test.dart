import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/features/settings/about_screen.dart';
import 'package:recomp_tracker/features/settings/settings_screen.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';
import 'package:recomp_tracker/ui/theme/font_licences.dart';
import 'package:recomp_tracker/ui/ui.dart';

Future<void> _pump(WidgetTester tester, Widget home, double scale) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        planProvider.overrideWith((ref) async => plan),
        databaseProvider.overrideWithValue(
          AppDatabase(NativeDatabase.memory()),
        ),
      ],
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump();
}

void main() {
  testWidgets('About shows palette credit, Manrope and licences', (t) async {
    await _pump(t, const AboutScreen(), 1);
    expect(find.textContaining('Colours from Sanzo Wada'), findsOneWidget);
    expect(find.textContaining('Manrope'), findsOneWidget);
    expect(find.text('Licences'), findsOneWidget);
    expect(find.textContaining('Plan version'), findsOneWidget);
  });

  test('licences screen carries the Manrope OFL', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFontLicences();
    final manrope = await LicenseRegistry.licenses.firstWhere(
      (l) => l.packages.contains('Manrope'),
    );
    expect(
      manrope.paragraphs.map((p) => p.text).join('\n'),
      contains('SIL OPEN FONT LICENSE'),
    );
  });

  testWidgets('Settings has Glass effects and Doctor\'s phone number', (
    t,
  ) async {
    await _pump(t, const SettingsScreen(), 1.3);
    expect(find.text('Glass effects'), findsOneWidget);
    expect(find.text("Doctor's phone number"), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
