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

/// Today's plan date in Asia/Kolkata.
// shortcut: computed when first read, so it does not roll over at midnight while
// the app stays open; add a resume/midnight invalidate when M3 notifications land.

@ProviderFor(today)
final todayProvider = TodayProvider._();

/// Today's plan date in Asia/Kolkata.
// shortcut: computed when first read, so it does not roll over at midnight while
// the app stays open; add a resume/midnight invalidate when M3 notifications land.

final class TodayProvider
    extends $FunctionalProvider<DateTime, DateTime, DateTime>
    with $Provider<DateTime> {
  /// Today's plan date in Asia/Kolkata.
  // shortcut: computed when first read, so it does not roll over at midnight while
  // the app stays open; add a resume/midnight invalidate when M3 notifications land.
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

/// Ids of supplements whose Settings condition switch is on.
// shortcut: in memory for M1; persisted in the settings table in M2 (US-07).

@ProviderFor(SupplementConditions)
final supplementConditionsProvider = SupplementConditionsProvider._();

/// Ids of supplements whose Settings condition switch is on.
// shortcut: in memory for M1; persisted in the settings table in M2 (US-07).
final class SupplementConditionsProvider
    extends $NotifierProvider<SupplementConditions, Set<String>> {
  /// Ids of supplements whose Settings condition switch is on.
  // shortcut: in memory for M1; persisted in the settings table in M2 (US-07).
  SupplementConditionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'supplementConditionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$supplementConditionsHash();

  @$internal
  @override
  SupplementConditions create() => SupplementConditions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$supplementConditionsHash() =>
    r'4d96936f69510f0a2e6794bcc21634cc6f36c859';

/// Ids of supplements whose Settings condition switch is on.
// shortcut: in memory for M1; persisted in the settings table in M2 (US-07).

abstract class _$SupplementConditions extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Ids of supplements stopped via "Stop and call doctor" (SPEC §5.8).

@ProviderFor(DisabledSupplements)
final disabledSupplementsProvider = DisabledSupplementsProvider._();

/// Ids of supplements stopped via "Stop and call doctor" (SPEC §5.8).
final class DisabledSupplementsProvider
    extends $NotifierProvider<DisabledSupplements, Set<String>> {
  /// Ids of supplements stopped via "Stop and call doctor" (SPEC §5.8).
  DisabledSupplementsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'disabledSupplementsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$disabledSupplementsHash();

  @$internal
  @override
  DisabledSupplements create() => DisabledSupplements();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$disabledSupplementsHash() =>
    r'e03ef3e4e74217a23b2b9688c2ab80dde552a939';

/// Ids of supplements stopped via "Stop and call doctor" (SPEC §5.8).

abstract class _$DisabledSupplements extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Exists once the first-launch disclaimer was acknowledged (SPEC §14).

@ProviderFor(disclaimerFlag)
final disclaimerFlagProvider = DisclaimerFlagProvider._();

/// Exists once the first-launch disclaimer was acknowledged (SPEC §14).

final class DisclaimerFlagProvider
    extends $FunctionalProvider<AsyncValue<File>, File, FutureOr<File>>
    with $FutureModifier<File>, $FutureProvider<File> {
  /// Exists once the first-launch disclaimer was acknowledged (SPEC §14).
  DisclaimerFlagProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'disclaimerFlagProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$disclaimerFlagHash();

  @$internal
  @override
  $FutureProviderElement<File> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<File> create(Ref ref) {
    return disclaimerFlag(ref);
  }
}

String _$disclaimerFlagHash() => r'27c059c80537590ed1e955a0ddc88909c45d34d2';
