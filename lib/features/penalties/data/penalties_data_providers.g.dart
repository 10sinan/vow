// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'penalties_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(penaltyRepository)
final penaltyRepositoryProvider = PenaltyRepositoryProvider._();

final class PenaltyRepositoryProvider
    extends
        $FunctionalProvider<
          PenaltyRepository,
          PenaltyRepository,
          PenaltyRepository
        >
    with $Provider<PenaltyRepository> {
  PenaltyRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'penaltyRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$penaltyRepositoryHash();

  @$internal
  @override
  $ProviderElement<PenaltyRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PenaltyRepository create(Ref ref) {
    return penaltyRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PenaltyRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PenaltyRepository>(value),
    );
  }
}

String _$penaltyRepositoryHash() => r'25107544a59bd3b6d99b115b19e85d75b0adb971';
