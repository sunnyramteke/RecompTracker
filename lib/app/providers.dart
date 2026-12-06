import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/clock.dart';
import '../plan/plan.dart';
import '../plan/plan_loader.dart';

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

/// Today's plan date in Asia/Kolkata.
// shortcut: computed when first read, so it does not roll over at midnight while
// the app stays open; add a resume/midnight invalidate when M3 notifications land.
@Riverpod(keepAlive: true)
DateTime today(Ref ref) =>
    ref.watch(simulatedDateProvider) ?? planDateOf(ref.watch(clockProvider).now());

@Riverpod(keepAlive: true)
Future<Plan> plan(Ref ref) async =>
    loadPlan(await getApplicationDocumentsDirectory(), rootBundle);

/// Ids of supplements whose Settings condition switch is on.
// shortcut: in memory for M1; persisted in the settings table in M2 (US-07).
@Riverpod(keepAlive: true)
class SupplementConditions extends _$SupplementConditions {
  @override
  Set<String> build() => {};
  void set(String id, bool on) => state = on ? {...state, id} : ({...state}..remove(id));
}

/// Ids of supplements stopped via "Stop and call doctor" (SPEC §5.8).
@Riverpod(keepAlive: true)
class DisabledSupplements extends _$DisabledSupplements {
  @override
  Set<String> build() => {};
  void set(String id, bool disabled) =>
      state = disabled ? {...state, id} : ({...state}..remove(id));
}

/// Exists once the first-launch disclaimer was acknowledged (SPEC §14).
@Riverpod(keepAlive: true)
Future<File> disclaimerFlag(Ref ref) async =>
    File('${(await getApplicationDocumentsDirectory()).path}/.disclaimer_seen');
