import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'widget/home_widget_sync.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = openAppDatabase();
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      initialSettingsProvider.overrideWithValue(await db.allSettings()),
    ],
  );
  runApp(
    UncontrolledProviderScope(container: container, child: const RecompApp()),
  );
  startHomeWidgetSync(db, router.go, () => container.read(planProvider.future));
}
