import 'dart:async';
import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:workmanager/workmanager.dart';

import '../core/clock.dart';
import '../data/database.dart';
import '../engine/next_up.dart';
import '../features/today/today_snapshot.dart';
import '../plan/plan.dart';
import '../plan/plan_loader.dart';

// Home-screen widget (07 Widget, US-48). The Android side lives in
// android/app/src/main/kotlin/.../NextUpWidgets.kt and reads the keys below.

const _providers = [
  'com.example.recomp_tracker.NextUpSmallWidget',
  'com.example.recomp_tracker.NextUpMediumWidget',
];

/// Widget taps open `recomp://app<go_router path>`; the cigarette button
/// broadcasts `recomp://log-cigarette` to [onWidgetInteraction].
const _launchHost = 'app';
const _logCigaretteHost = 'log-cigarette';

/// The app database, shared across isolates so a cigarette logged from the
/// widget in the background reaches the open app's streams.
AppDatabase openAppDatabase() => AppDatabase(
  driftDatabase(
    name: 'recomp',
    native: const DriftNativeOptions(shareAcrossIsolates: true),
  ),
);

/// The go_router path a tap on the widget opens for [n].
String nextUpPath(NextUp n) => switch (n.kind) {
  NextUpKind.meal when n.item?.mealSlot != null =>
    '/food/meal/${n.item!.mealSlot}',
  NextUpKind.checkIn => '/more/checkin',
  NextUpKind.shopping => '/food/shopping',
  _ => '/today', // stop, weigh-in and session cards act on Today itself
};

String _hhmm(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

String _num(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

String _k(double v) => v >= 1000 ? '${_num(v / 1000)}k' : _num(v);

int _pct(RingValue r) =>
    r.target <= 0 ? 100 : (r.value / r.target * 100).clamp(0, 100).round();

/// Everything the Android layouts show, keyed as the Kotlin providers read it.
Map<String, Object> widgetData(TodaySnapshot s) {
  final n = s.nextUp;
  // "Log cigarette" only when nothing else is due (07 Widget, small size).
  final quiet = n.kind == NextUpKind.item || n.kind == NextUpKind.none;
  return {
    'title': n.kind == NextUpKind.none || n.title.isEmpty
        ? 'All done for today'
        : n.title,
    'time': n.minute == null ? '' : _hhmm(n.minute!),
    'uri': 'recomp://$_launchHost${nextUpPath(n)}',
    'action': quiet ? 'Log cigarette' : 'Open',
    'action_log': quiet,
    'protein': 'Protein ${_num(s.protein.value)}/${_num(s.protein.target)} g',
    'protein_pct': _pct(s.protein),
    'steps': 'Steps ${_k(s.steps.value)}/${_k(s.steps.target)}',
    'steps_pct': _pct(s.steps),
    'water': 'Water ${_num(s.water.value)}/${_num(s.water.target)} L',
    'water_pct': _pct(s.water),
    'cigarettes': 'Cigarettes ${s.cigarettes} of ${s.cigaretteTarget}',
  };
}

Future<Plan> _loadPlan() async =>
    loadPlan(await getApplicationDocumentsDirectory(), rootBundle);

/// Writes today's snapshot to the widget storage and redraws both sizes.
Future<void> refreshHomeWidget(AppDatabase db, Plan plan, DateTime now) async =>
    _save(widgetData(await loadTodaySnapshot(db, plan, now)));

Future<void> _save(Map<String, Object> data) async {
  for (final e in data.entries) {
    await HomeWidget.saveWidgetData(e.key, e.value);
  }
  for (final p in _providers) {
    await HomeWidget.updateWidget(qualifiedAndroidName: p);
  }
}

/// Runs in a background engine (widget button or WorkManager), app maybe closed.
Future<void> _backgroundRefresh({bool logCigarette = false}) async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = openAppDatabase();
  try {
    final now = const SystemClock().now();
    if (logCigarette) await db.logCigarette(dateKey(planDateOf(now)), now);
    await refreshHomeWidget(db, await _loadPlan(), now);
  } finally {
    await db.close();
  }
}

@pragma('vm:entry-point')
Future<void> onWidgetInteraction(Uri? uri) =>
    _backgroundRefresh(logCigarette: uri?.host == _logCigaretteHost);

@pragma('vm:entry-point')
void widgetTaskDispatcher() => Workmanager().executeTask((_, _) async {
  await _backgroundRefresh();
  return true;
});

/// Called once from `main`: keeps the widget fresh on every DB write (debounced)
/// and every 30 min, and opens [go] at the path a widget tap carries. [plan] is
/// the app's already-parsed plan, so a write never re-parses plan.json on the UI isolate.
void startHomeWidgetSync(
  AppDatabase db,
  void Function(String path) go,
  Future<Plan> Function() plan,
) {
  if (kIsWeb || !Platform.isAndroid) return;

  Map<String, Object>? last;
  Future<void> push() async {
    try {
      final data = widgetData(
        await loadTodaySnapshot(db, await plan(), const SystemClock().now()),
      );
      // Most writes don't change what the widget shows: skip the platform calls.
      if (mapEquals(data, last)) return;
      await _save(data);
      last = data;
    } catch (e) {
      debugPrint('home widget refresh failed: $e');
    }
  }

  Timer? debounce;
  db.tableUpdates().listen((_) {
    debounce?.cancel();
    debounce = Timer(const Duration(seconds: 2), push);
  });
  push();

  HomeWidget.registerInteractivityCallback(onWidgetInteraction);
  Workmanager()
      .initialize(widgetTaskDispatcher)
      .then(
        (_) => Workmanager().registerPeriodicTask(
          'home-widget-refresh',
          'home-widget-refresh',
          frequency: const Duration(minutes: 30),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        ),
      );

  void open(Uri? uri) {
    if (uri?.host == _launchHost && uri!.path.isNotEmpty) go(uri.path);
  }

  HomeWidget.initiallyLaunchedFromHomeWidget().then(open);
  HomeWidget.widgetClicked.listen(open);
}
