import 'dart:convert';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../content/content.dart';
import '../content/content_repository.dart';
import '../core/clock.dart';
import '../data/database.dart';
import '../engine/plates.dart';
import '../engine/progression.dart';
import '../plan/plan.dart';
import '../plan/plan_loader.dart';
import '../ui/theme/theme_mode.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
Clock clock(Ref ref) => const SystemClock();

/// Debug-only "Simulated date" (USER_STORIES time-travel note).
@Riverpod(keepAlive: true)
class SimulatedDate extends _$SimulatedDate {
  @override
  DateTime? build() => null;
  void set(DateTime? date) => state = date;
}

/// Today's plan date in Asia/Kolkata. The app shell invalidates it on resume, so
/// the date rolls over when the app comes back to the foreground.
@Riverpod(keepAlive: true)
DateTime today(Ref ref) =>
    ref.watch(simulatedDateProvider) ??
    planDateOf(ref.watch(clockProvider).now());

@Riverpod(keepAlive: true)
Future<Plan> plan(Ref ref) async =>
    loadPlan(await getApplicationDocumentsDirectory(), rootBundle);

/// Overridden in `main` with the opened database.
@Riverpod(keepAlive: true)
AppDatabase database(Ref ref) =>
    throw UnimplementedError('override databaseProvider');

/// Settings read once at startup, so reads stay synchronous. Overridden in `main`.
@Riverpod(keepAlive: true)
Map<String, String> initialSettings(Ref ref) => const {};

/// Key/value settings (SPEC §6 `settings`): memory copy + write-through to Drift.
@Riverpod(keepAlive: true)
class AppSettings extends _$AppSettings {
  @override
  Map<String, String> build() => ref.watch(initialSettingsProvider);

  /// Fills in settings read later (the splash re-reads them if `main`'s read
  /// failed); values already in memory win.
  void absorb(Map<String, String> stored) => state = {...stored, ...state};

  void put(String key, String value) {
    state = {...state, key: value};
    ref.read(databaseProvider).putSetting(key, value);
  }

  /// Adds/removes [id] in the JSON id list stored at [key].
  void toggleId(String key, String id, bool on) {
    final ids = _ids(state[key])..remove(id);
    put(key, jsonEncode([...ids, if (on) id]));
  }
}

Set<String> _ids(String? json) =>
    json == null ? {} : {...(jsonDecode(json) as List).cast<String>()};

const kConditions = 'supplement_conditions';
const kDisabled = 'disabled_supplements';
const kDisclaimer = 'disclaimer_seen';
const kDumbbells = 'dumbbells'; // csv kg
const kCableStep = 'cable_step';
const kBetaBlocker = 'beta_blocker';
const kRack = 'rack_available';
const kClassNights = 'class_nights'; // csv Mon..Sun
const kBarKg = 'bar_kg';
const kPlates = 'plates'; // csv kg
const kAutoAdvance = 'auto_advance'; // default on
const kRestSound = 'rest_sound'; // default on
const kKeepAwake = 'keep_awake'; // default on

/// shortcut: re-evaluated on settings change and app resume (todayProvider), not by a timer;
/// an app left open across 20:00 flips at its next resume.
@riverpod
ThemeMode themeMode(Ref ref) {
  ref.watch(todayProvider);
  return themeModeFor(
    ref.watch(appSettingsProvider)[kThemeMode],
    ref.watch(clockProvider).now(),
  );
}

/// Ids of supplements whose Settings condition switch is on.
@riverpod
Set<String> supplementConditions(Ref ref) =>
    _ids(ref.watch(appSettingsProvider)[kConditions]);

/// Ids of supplements stopped via "Stop and call doctor" (SPEC §5.8).
@riverpod
Set<String> disabledSupplements(Ref ref) =>
    _ids(ref.watch(appSettingsProvider)[kDisabled]);

@riverpod
EquipmentSettings equipmentSettings(Ref ref) {
  final s = ref.watch(appSettingsProvider);
  final sizes = s[kDumbbells]
      ?.split(',')
      .map((e) => double.tryParse(e.trim()))
      .nonNulls
      .toList();
  return EquipmentSettings(
    dumbbells: sizes == null || sizes.isEmpty
        ? defaultDumbbells
        : (sizes..sort()),
    cableStep: double.tryParse(s[kCableStep] ?? '') ?? 2.5,
  );
}

/// Bar weight and available plates for the plate calculator (05 §5).
@riverpod
({double bar, List<double> plates}) plateSettings(Ref ref) {
  final s = ref.watch(appSettingsProvider);
  final plates = s[kPlates]
      ?.split(',')
      .map((e) => double.tryParse(e.trim()))
      .nonNulls
      .where((p) => p > 0)
      .toList();
  return (
    bar: double.tryParse(s[kBarKg] ?? '') ?? defaultBarKg,
    plates: plates == null || plates.isEmpty ? defaultPlates : plates,
  );
}

@riverpod
bool autoAdvance(Ref ref) =>
    ref.watch(appSettingsProvider)[kAutoAdvance] != '0';

@riverpod
bool restSound(Ref ref) => ref.watch(appSettingsProvider)[kRestSound] != '0';

@riverpod
bool keepAwake(Ref ref) => ref.watch(appSettingsProvider)[kKeepAwake] != '0';

@riverpod
bool betaBlocker(Ref ref) =>
    ref.watch(appSettingsProvider)[kBetaBlocker] == '1';

/// Past sessions of [id], newest first, without the open session [sessionId].
@riverpod
Future<List<List<LoggedSet>>> exerciseHistory(
  Ref ref,
  String id,
  bool seconds,
  int? sessionId,
) => ref
    .watch(databaseProvider)
    .exerciseHistory(id, seconds: seconds, excludeSessionId: sessionId);

@Riverpod(keepAlive: true)
Future<Content> content(Ref ref) async {
  final c = await loadContent(rootBundle);
  reportProblems(validateContent(await ref.watch(planProvider.future), c));
  return c;
}

/// Plan/content cross-check plus bundled-image check, for the debug About list.
@riverpod
Future<List<String>> contentHealth(Ref ref) async {
  final c = await ref.watch(contentProvider.future);
  return [
    ...validateContent(await ref.watch(planProvider.future), c),
    ...await missingImages(c, rootBundle),
  ];
}

const kGuideSeen =
    'guide_seen'; // JSON id list: exercises whose guide was opened

@riverpod
Set<String> guideSeen(Ref ref) =>
    _ids(ref.watch(appSettingsProvider)[kGuideSeen]);

/// Plan exercise names by id; the first workout to list an id wins.
Map<String, String> exerciseNames(Plan plan) => {
  for (final w in plan.workouts.values.toList().reversed)
    for (final e in w.exercises.reversed) e.id: e.name,
};
