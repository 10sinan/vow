// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'challenge_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Everything the user can do with one challenge, one action at a time.
///
/// Every method returns the outcome, or `null` if it was ignored because
/// another action is still running or nobody is signed in. Analytics events
/// carry no IDs, codes or texts (modules/challenges §10).

@ProviderFor(ChallengeController)
final challengeControllerProvider = ChallengeControllerFamily._();

/// Everything the user can do with one challenge, one action at a time.
///
/// Every method returns the outcome, or `null` if it was ignored because
/// another action is still running or nobody is signed in. Analytics events
/// carry no IDs, codes or texts (modules/challenges §10).
final class ChallengeControllerProvider
    extends $NotifierProvider<ChallengeController, AsyncValue<void>> {
  /// Everything the user can do with one challenge, one action at a time.
  ///
  /// Every method returns the outcome, or `null` if it was ignored because
  /// another action is still running or nobody is signed in. Analytics events
  /// carry no IDs, codes or texts (modules/challenges §10).
  ChallengeControllerProvider._({
    required ChallengeControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'challengeControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$challengeControllerHash();

  @override
  String toString() {
    return r'challengeControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ChallengeController create() => ChallengeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChallengeControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$challengeControllerHash() =>
    r'968c8c02fb02e6e96d3b6410bd13d48f4e1a129b';

/// Everything the user can do with one challenge, one action at a time.
///
/// Every method returns the outcome, or `null` if it was ignored because
/// another action is still running or nobody is signed in. Analytics events
/// carry no IDs, codes or texts (modules/challenges §10).

final class ChallengeControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ChallengeController,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  ChallengeControllerFamily._()
    : super(
        retry: null,
        name: r'challengeControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Everything the user can do with one challenge, one action at a time.
  ///
  /// Every method returns the outcome, or `null` if it was ignored because
  /// another action is still running or nobody is signed in. Analytics events
  /// carry no IDs, codes or texts (modules/challenges §10).

  ChallengeControllerProvider call(String challengeId) =>
      ChallengeControllerProvider._(argument: challengeId, from: this);

  @override
  String toString() => r'challengeControllerProvider';
}

/// Everything the user can do with one challenge, one action at a time.
///
/// Every method returns the outcome, or `null` if it was ignored because
/// another action is still running or nobody is signed in. Analytics events
/// carry no IDs, codes or texts (modules/challenges §10).

abstract class _$ChallengeController extends $Notifier<AsyncValue<void>> {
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
