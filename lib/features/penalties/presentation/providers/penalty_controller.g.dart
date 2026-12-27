// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'penalty_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the moderator decides about the penalties of one challenge, one
/// decision at a time over all of them. Every method returns the outcome, or
/// `null` if it was ignored because another one is running or nobody is signed
/// in.

@ProviderFor(PenaltyController)
final penaltyControllerProvider = PenaltyControllerFamily._();

/// What the moderator decides about the penalties of one challenge, one
/// decision at a time over all of them. Every method returns the outcome, or
/// `null` if it was ignored because another one is running or nobody is signed
/// in.
final class PenaltyControllerProvider
    extends $NotifierProvider<PenaltyController, AsyncValue<void>> {
  /// What the moderator decides about the penalties of one challenge, one
  /// decision at a time over all of them. Every method returns the outcome, or
  /// `null` if it was ignored because another one is running or nobody is signed
  /// in.
  PenaltyControllerProvider._({
    required PenaltyControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'penaltyControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$penaltyControllerHash();

  @override
  String toString() {
    return r'penaltyControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PenaltyController create() => PenaltyController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PenaltyControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$penaltyControllerHash() => r'afa3fc6eaaf01c137a8f3086356792289f45318e';

/// What the moderator decides about the penalties of one challenge, one
/// decision at a time over all of them. Every method returns the outcome, or
/// `null` if it was ignored because another one is running or nobody is signed
/// in.

final class PenaltyControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          PenaltyController,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  PenaltyControllerFamily._()
    : super(
        retry: null,
        name: r'penaltyControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the moderator decides about the penalties of one challenge, one
  /// decision at a time over all of them. Every method returns the outcome, or
  /// `null` if it was ignored because another one is running or nobody is signed
  /// in.

  PenaltyControllerProvider call(String challengeId) =>
      PenaltyControllerProvider._(argument: challengeId, from: this);

  @override
  String toString() => r'penaltyControllerProvider';
}

/// What the moderator decides about the penalties of one challenge, one
/// decision at a time over all of them. Every method returns the outcome, or
/// `null` if it was ignored because another one is running or nobody is signed
/// in.

abstract class _$PenaltyController extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get challengeId => _$args;

  AsyncValue<void> build(String challengeId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
