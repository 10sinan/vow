// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'challenges_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(challengeRepository)
final challengeRepositoryProvider = ChallengeRepositoryProvider._();

final class ChallengeRepositoryProvider
    extends
        $FunctionalProvider<
          ChallengeRepository,
          ChallengeRepository,
          ChallengeRepository
        >
    with $Provider<ChallengeRepository> {
  ChallengeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'challengeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$challengeRepositoryHash();

  @$internal
  @override
  $ProviderElement<ChallengeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChallengeRepository create(Ref ref) {
    return challengeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChallengeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChallengeRepository>(value),
    );
  }
}

String _$challengeRepositoryHash() =>
    r'f44f3bf215fef149de9fd40f8342acfe8fcbe0a2';

@ProviderFor(challengeCategoryRepository)
final challengeCategoryRepositoryProvider =
    ChallengeCategoryRepositoryProvider._();

final class ChallengeCategoryRepositoryProvider
    extends
        $FunctionalProvider<
          ChallengeCategoryRepository,
          ChallengeCategoryRepository,
          ChallengeCategoryRepository
        >
    with $Provider<ChallengeCategoryRepository> {
  ChallengeCategoryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'challengeCategoryRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$challengeCategoryRepositoryHash();

  @$internal
  @override
  $ProviderElement<ChallengeCategoryRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChallengeCategoryRepository create(Ref ref) {
    return challengeCategoryRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChallengeCategoryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChallengeCategoryRepository>(value),
    );
  }
}

String _$challengeCategoryRepositoryHash() =>
    r'72fc07ee1add32f6ca4141ba9c395dcdadcabd70';
