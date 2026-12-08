// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(clock)
final clockProvider = ClockProvider._();

final class ClockProvider extends $FunctionalProvider<Clock, Clock, Clock>
    with $Provider<Clock> {
  ClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clockHash();

  @$internal
  @override
  $ProviderElement<Clock> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Clock create(Ref ref) {
    return clock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Clock value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Clock>(value),
    );
  }
}

String _$clockHash() => r'55214d6539f7396a3ae1aa23b06eea79fdac0ebe';

/// Debug-only "Simulated date" (USER_STORIES time-travel note).

@ProviderFor(SimulatedDate)
final simulatedDateProvider = SimulatedDateProvider._();

/// Debug-only "Simulated date" (USER_STORIES time-travel note).
final class SimulatedDateProvider
    extends $NotifierProvider<SimulatedDate, DateTime?> {
  /// Debug-only "Simulated date" (USER_STORIES time-travel note).
  SimulatedDateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'simulatedDateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$simulatedDateHash();

  @$internal
  @override
  SimulatedDate create() => SimulatedDate();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime?>(value),
    );
  }
}

String _$simulatedDateHash() => r'845af8374cc28f8d9db5ed74ae9c018a5eab8236';

/// Debug-only "Simulated date" (USER_STORIES time-travel note).

abstract class _$SimulatedDate extends $Notifier<DateTime?> {
  DateTime? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime?, DateTime?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime?, DateTime?>,
              DateTime?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Today's plan date in Asia/Kolkata. The app shell invalidates it on resume, so
/// the date rolls over when the app comes back to the foreground.

@ProviderFor(today)
final todayProvider = TodayProvider._();

/// Today's plan date in Asia/Kolkata. The app shell invalidates it on resume, so
/// the date rolls over when the app comes back to the foreground.

final class TodayProvider
    extends $FunctionalProvider<DateTime, DateTime, DateTime>
    with $Provider<DateTime> {
  /// Today's plan date in Asia/Kolkata. The app shell invalidates it on resume, so
  /// the date rolls over when the app comes back to the foreground.
  TodayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayHash();

  @$internal
  @override
  $ProviderElement<DateTime> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DateTime create(Ref ref) {
    return today(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$todayHash() => r'67b2cb3caf16abf5175a2742968465f3e84e0106';

@ProviderFor(plan)
final planProvider = PlanProvider._();

final class PlanProvider
    extends $FunctionalProvider<AsyncValue<Plan>, Plan, FutureOr<Plan>>
    with $FutureModifier<Plan>, $FutureProvider<Plan> {
  PlanProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'planProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$planHash();

  @$internal
  @override
  $FutureProviderElement<Plan> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Plan> create(Ref ref) {
    return plan(ref);
  }
}

String _$planHash() => r'9a7a2b0b01b411d89bf461159635d1acf91682d7';

/// Overridden in `main` with the opened database.

@ProviderFor(database)
final databaseProvider = DatabaseProvider._();

/// Overridden in `main` with the opened database.

final class DatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  /// Overridden in `main` with the opened database.
  DatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'databaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$databaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return database(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$databaseHash() => r'5b3fc628d74dfa6088c79f6b8a06b13835d86647';

/// Settings read once at startup, so reads stay synchronous. Overridden in `main`.

@ProviderFor(initialSettings)
final initialSettingsProvider = InitialSettingsProvider._();

/// Settings read once at startup, so reads stay synchronous. Overridden in `main`.

final class InitialSettingsProvider
    extends
        $FunctionalProvider<
          Map<String, String>,
          Map<String, String>,
          Map<String, String>
        >
    with $Provider<Map<String, String>> {
  /// Settings read once at startup, so reads stay synchronous. Overridden in `main`.
  InitialSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'initialSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$initialSettingsHash();

  @$internal
  @override
  $ProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, String> create(Ref ref) {
    return initialSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, String>>(value),
    );
  }
}

String _$initialSettingsHash() => r'd024818e6ec4a4ee813868b5f75a2a841db3020b';

/// Key/value settings (SPEC §6 `settings`): memory copy + write-through to Drift.

@ProviderFor(AppSettings)
final appSettingsProvider = AppSettingsProvider._();

/// Key/value settings (SPEC §6 `settings`): memory copy + write-through to Drift.
final class AppSettingsProvider
    extends $NotifierProvider<AppSettings, Map<String, String>> {
  /// Key/value settings (SPEC §6 `settings`): memory copy + write-through to Drift.
  AppSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appSettingsHash();

  @$internal
  @override
  AppSettings create() => AppSettings();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, String>>(value),
    );
  }
}

String _$appSettingsHash() => r'c025de75df781dd9906461e6d671584a9c344741';

/// Key/value settings (SPEC §6 `settings`): memory copy + write-through to Drift.

abstract class _$AppSettings extends $Notifier<Map<String, String>> {
  Map<String, String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Map<String, String>, Map<String, String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, String>, Map<String, String>>,
              Map<String, String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// shortcut: re-evaluated on settings change and app resume (todayProvider), not by a timer;
/// an app left open across 20:00 flips at its next resume.

@ProviderFor(themeMode)
final themeModeProvider = ThemeModeProvider._();

/// shortcut: re-evaluated on settings change and app resume (todayProvider), not by a timer;
/// an app left open across 20:00 flips at its next resume.

final class ThemeModeProvider
    extends $FunctionalProvider<ThemeMode, ThemeMode, ThemeMode>
    with $Provider<ThemeMode> {
  /// shortcut: re-evaluated on settings change and app resume (todayProvider), not by a timer;
  /// an app left open across 20:00 flips at its next resume.
  ThemeModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeModeHash();

  @$internal
  @override
  $ProviderElement<ThemeMode> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThemeMode create(Ref ref) {
    return themeMode(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$themeModeHash() => r'fa4d2f87209a6e734c2fd2826729e0fea8b9d336';

/// Ids of supplements whose Settings condition switch is on.

@ProviderFor(supplementConditions)
final supplementConditionsProvider = SupplementConditionsProvider._();

/// Ids of supplements whose Settings condition switch is on.

final class SupplementConditionsProvider
    extends $FunctionalProvider<Set<String>, Set<String>, Set<String>>
    with $Provider<Set<String>> {
  /// Ids of supplements whose Settings condition switch is on.
  SupplementConditionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'supplementConditionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$supplementConditionsHash();

  @$internal
  @override
  $ProviderElement<Set<String>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Set<String> create(Ref ref) {
    return supplementConditions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$supplementConditionsHash() =>
    r'49bf0dfddd69bd7d5aaa1f210f8773a76c8653cc';

/// Ids of supplements stopped via "Stop and call doctor" (SPEC §5.8).

@ProviderFor(disabledSupplements)
final disabledSupplementsProvider = DisabledSupplementsProvider._();

/// Ids of supplements stopped via "Stop and call doctor" (SPEC §5.8).

final class DisabledSupplementsProvider
    extends $FunctionalProvider<Set<String>, Set<String>, Set<String>>
    with $Provider<Set<String>> {
  /// Ids of supplements stopped via "Stop and call doctor" (SPEC §5.8).
  DisabledSupplementsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'disabledSupplementsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$disabledSupplementsHash();

  @$internal
  @override
  $ProviderElement<Set<String>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Set<String> create(Ref ref) {
    return disabledSupplements(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$disabledSupplementsHash() =>
    r'e2468c7d2ce1929265171a8fd093a5e0b133a144';

@ProviderFor(equipmentSettings)
final equipmentSettingsProvider = EquipmentSettingsProvider._();

final class EquipmentSettingsProvider
    extends
        $FunctionalProvider<
          EquipmentSettings,
          EquipmentSettings,
          EquipmentSettings
        >
    with $Provider<EquipmentSettings> {
  EquipmentSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'equipmentSettingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$equipmentSettingsHash();

  @$internal
  @override
  $ProviderElement<EquipmentSettings> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  EquipmentSettings create(Ref ref) {
    return equipmentSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EquipmentSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EquipmentSettings>(value),
    );
  }
}

String _$equipmentSettingsHash() => r'93f957bffb6789199ae735eae7b50cd89c35e13f';

/// Bar weight and available plates for the plate calculator (05 §5).

@ProviderFor(plateSettings)
final plateSettingsProvider = PlateSettingsProvider._();

/// Bar weight and available plates for the plate calculator (05 §5).

final class PlateSettingsProvider
    extends
        $FunctionalProvider<
          ({double bar, List<double> plates}),
          ({double bar, List<double> plates}),
          ({double bar, List<double> plates})
        >
    with $Provider<({double bar, List<double> plates})> {
  /// Bar weight and available plates for the plate calculator (05 §5).
  PlateSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'plateSettingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$plateSettingsHash();

  @$internal
  @override
  $ProviderElement<({double bar, List<double> plates})> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ({double bar, List<double> plates}) create(Ref ref) {
    return plateSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({double bar, List<double> plates}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<({double bar, List<double> plates})>(
        value,
      ),
    );
  }
}

String _$plateSettingsHash() => r'ea4096a8f67faf663a30d7bf8eb7e8c23bd52c59';

@ProviderFor(autoAdvance)
final autoAdvanceProvider = AutoAdvanceProvider._();

final class AutoAdvanceProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  AutoAdvanceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoAdvanceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoAdvanceHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return autoAdvance(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$autoAdvanceHash() => r'3748a08d385d48b9c7b1bf0476f67a9f3ec044bb';

@ProviderFor(restSound)
final restSoundProvider = RestSoundProvider._();

final class RestSoundProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  RestSoundProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'restSoundProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$restSoundHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return restSound(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$restSoundHash() => r'12b71fa0ec95a4c5ead60542987ffc21148edb59';

@ProviderFor(keepAwake)
final keepAwakeProvider = KeepAwakeProvider._();

final class KeepAwakeProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  KeepAwakeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keepAwakeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keepAwakeHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return keepAwake(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$keepAwakeHash() => r'266254a43f16cbf422d9e7c7c030cf3e64cb4949';

@ProviderFor(betaBlocker)
final betaBlockerProvider = BetaBlockerProvider._();

final class BetaBlockerProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  BetaBlockerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'betaBlockerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$betaBlockerHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return betaBlocker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$betaBlockerHash() => r'4db5a195ba990e40db8104f58ea1fe7d735aed16';

/// Past sessions of [id], newest first, without the open session [sessionId].

@ProviderFor(exerciseHistory)
final exerciseHistoryProvider = ExerciseHistoryFamily._();

/// Past sessions of [id], newest first, without the open session [sessionId].

final class ExerciseHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<List<LoggedSet>>>,
          List<List<LoggedSet>>,
          FutureOr<List<List<LoggedSet>>>
        >
    with
        $FutureModifier<List<List<LoggedSet>>>,
        $FutureProvider<List<List<LoggedSet>>> {
  /// Past sessions of [id], newest first, without the open session [sessionId].
  ExerciseHistoryProvider._({
    required ExerciseHistoryFamily super.from,
    required (String, bool, int?) super.argument,
  }) : super(
         retry: null,
         name: r'exerciseHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$exerciseHistoryHash();

  @override
  String toString() {
    return r'exerciseHistoryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<List<LoggedSet>>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<List<LoggedSet>>> create(Ref ref) {
    final argument = this.argument as (String, bool, int?);
    return exerciseHistory(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is ExerciseHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$exerciseHistoryHash() => r'9b49ed2f698e74aa28fd6824596e81c75d49647d';

/// Past sessions of [id], newest first, without the open session [sessionId].

final class ExerciseHistoryFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<List<LoggedSet>>>,
          (String, bool, int?)
        > {
  ExerciseHistoryFamily._()
    : super(
        retry: null,
        name: r'exerciseHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Past sessions of [id], newest first, without the open session [sessionId].

  ExerciseHistoryProvider call(String id, bool seconds, int? sessionId) =>
      ExerciseHistoryProvider._(argument: (id, seconds, sessionId), from: this);

  @override
  String toString() => r'exerciseHistoryProvider';
}

@ProviderFor(content)
final contentProvider = ContentProvider._();

final class ContentProvider
    extends $FunctionalProvider<AsyncValue<Content>, Content, FutureOr<Content>>
    with $FutureModifier<Content>, $FutureProvider<Content> {
  ContentProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contentProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contentHash();

  @$internal
  @override
  $FutureProviderElement<Content> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Content> create(Ref ref) {
    return content(ref);
  }
}

String _$contentHash() => r'95779aa1d96ca6522962247a74f25a32d6323e35';

/// Plan/content cross-check plus bundled-image check, for the debug About list.

@ProviderFor(contentHealth)
final contentHealthProvider = ContentHealthProvider._();

/// Plan/content cross-check plus bundled-image check, for the debug About list.

final class ContentHealthProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// Plan/content cross-check plus bundled-image check, for the debug About list.
  ContentHealthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contentHealthProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contentHealthHash();

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    return contentHealth(ref);
  }
}

String _$contentHealthHash() => r'eb45be288c7cc7c3e4e7a4d2a55fb3046465b4fa';

@ProviderFor(guideSeen)
final guideSeenProvider = GuideSeenProvider._();

final class GuideSeenProvider
    extends $FunctionalProvider<Set<String>, Set<String>, Set<String>>
    with $Provider<Set<String>> {
  GuideSeenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'guideSeenProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$guideSeenHash();

  @$internal
  @override
  $ProviderElement<Set<String>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Set<String> create(Ref ref) {
    return guideSeen(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$guideSeenHash() => r'ec509b5f42c81ae8e93e15c67fc07e93c779d89d';
