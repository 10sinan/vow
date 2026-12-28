// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badges_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(badgeRepository)
final badgeRepositoryProvider = BadgeRepositoryProvider._();

final class BadgeRepositoryProvider
    extends
        $FunctionalProvider<BadgeRepository, BadgeRepository, BadgeRepository>
    with $Provider<BadgeRepository> {
  BadgeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'badgeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$badgeRepositoryHash();

  @$internal
  @override
  $ProviderElement<BadgeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BadgeRepository create(Ref ref) {
    return badgeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BadgeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BadgeRepository>(value),
    );
  }
}

String _$badgeRepositoryHash() => r'0ccb19f4a457395cfee09788ec551e414174d06a';
