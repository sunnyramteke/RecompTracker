import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'widget/home_widget_sync.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = openAppDatabase();
  // A failed or slow read must not block runApp: the splash shows its own
  // database / timeout card (08) and re-reads the settings on retry.
  var settings = const <String, String>{};
  try {
    settings = await db.allSettings().timeout(const Duration(seconds: 3));
  } catch (e) {
    debugPrint('Settings not read at start-up: $e');
  }
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      initialSettingsProvider.overrideWithValue(settings),
    ],
  );
  runApp(
    UncontrolledProviderScope(container: container, child: const RecompApp()),
  );
  startHomeWidgetSync(db, router.go, () => container.read(planProvider.future));
}
