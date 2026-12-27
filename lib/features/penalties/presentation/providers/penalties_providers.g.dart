// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'penalties_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(penaltiesOf)
final penaltiesOfProvider = PenaltiesOfFamily._();

final class PenaltiesOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Penalty>>,
          List<Penalty>,
          Stream<List<Penalty>>
        >
    with $FutureModifier<List<Penalty>>, $StreamProvider<List<Penalty>> {
  PenaltiesOfProvider._({
    required PenaltiesOfFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'penaltiesOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$penaltiesOfHash();

  @override
  String toString() {
    return r'penaltiesOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<Penalty>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Penalty>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return penaltiesOf(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is PenaltiesOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$penaltiesOfHash() => r'14f635748e1b63c388c2dfc55de28134c5765628';

final class PenaltiesOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Penalty>>, (String, String)> {
  PenaltiesOfFamily._()
    : super(
        retry: noRetry,
        name: r'penaltiesOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PenaltiesOfProvider call(String uid, String challengeId) =>
      PenaltiesOfProvider._(argument: (uid, challengeId), from: this);

  @override
  String toString() => r'penaltiesOfProvider';
}

/// Every penalty of one challenge.

@ProviderFor(penalties)
final penaltiesProvider = PenaltiesFamily._();

/// Every penalty of one challenge.

final class PenaltiesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Penalty>>,
          AsyncValue<List<Penalty>>,
          AsyncValue<List<Penalty>>
        >
    with $Provider<AsyncValue<List<Penalty>>> {
  /// Every penalty of one challenge.
  PenaltiesProvider._({
    required PenaltiesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'penaltiesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$penaltiesHash();

  @override
  String toString() {
    return r'penaltiesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Penalty>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Penalty>> create(Ref ref) {
    final argument = this.argument as String;
    return penalties(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Penalty>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Penalty>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PenaltiesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$penaltiesHash() => r'6d943ab1078870229ba1046c2ab110342b534188';

/// Every penalty of one challenge.

final class PenaltiesFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<List<Penalty>>, String> {
  PenaltiesFamily._()
    : super(
        retry: null,
        name: r'penaltiesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Every penalty of one challenge.

  PenaltiesProvider call(String challengeId) =>
      PenaltiesProvider._(argument: challengeId, from: this);

  @override
  String toString() => r'penaltiesProvider';
}

@ProviderFor(penaltyOf)
final penaltyOfProvider = PenaltyOfFamily._();

final class PenaltyOfProvider
    extends $FunctionalProvider<AsyncValue<Penalty>, Penalty, Stream<Penalty>>
    with $FutureModifier<Penalty>, $StreamProvider<Penalty> {
  PenaltyOfProvider._({
    required PenaltyOfFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'penaltyOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$penaltyOfHash();

  @override
  String toString() {
    return r'penaltyOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<Penalty> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Penalty> create(Ref ref) {
    final argument = this.argument as (String, String);
    return penaltyOf(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is PenaltyOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$penaltyOfHash() => r'ba579a0a946b91d86ec1947fbfd913ebc43d7cce';

final class PenaltyOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Penalty>, (String, String)> {
  PenaltyOfFamily._()
    : super(
        retry: noRetry,
        name: r'penaltyOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PenaltyOfProvider call(String uid, String id) =>
      PenaltyOfProvider._(argument: (uid, id), from: this);

  @override
  String toString() => r'penaltyOfProvider';
}

@ProviderFor(penalty)
final penaltyProvider = PenaltyFamily._();

final class PenaltyProvider
    extends
        $FunctionalProvider<
          AsyncValue<Penalty>,
          AsyncValue<Penalty>,
          AsyncValue<Penalty>
        >
    with $Provider<AsyncValue<Penalty>> {
  PenaltyProvider._({
    required PenaltyFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'penaltyProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$penaltyHash();

  @override
  String toString() {
    return r'penaltyProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<Penalty>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<Penalty> create(Ref ref) {
    final argument = this.argument as String;
    return penalty(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Penalty> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Penalty>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PenaltyProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$penaltyHash() => r'66a577d30743196b84c195e8fc3498b82063c84a';

final class PenaltyFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<Penalty>, String> {
  PenaltyFamily._()
    : super(
        retry: null,
        name: r'penaltyProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PenaltyProvider call(String id) =>
      PenaltyProvider._(argument: id, from: this);

  @override
  String toString() => r'penaltyProvider';
}
