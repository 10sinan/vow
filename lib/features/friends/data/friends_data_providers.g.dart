// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friends_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(friendshipRepository)
final friendshipRepositoryProvider = FriendshipRepositoryProvider._();

final class FriendshipRepositoryProvider
    extends
        $FunctionalProvider<
          FriendshipRepository,
          FriendshipRepository,
          FriendshipRepository
        >
    with $Provider<FriendshipRepository> {
  FriendshipRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'friendshipRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$friendshipRepositoryHash();

  @$internal
  @override
  $ProviderElement<FriendshipRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FriendshipRepository create(Ref ref) {
    return friendshipRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FriendshipRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FriendshipRepository>(value),
    );
  }
}

String _$friendshipRepositoryHash() =>
    r'e662491bbde838cd9634e51261dbc1b3d16e41fc';

@ProviderFor(userSearchRepository)
final userSearchRepositoryProvider = UserSearchRepositoryProvider._();

final class UserSearchRepositoryProvider
    extends
        $FunctionalProvider<
          UserSearchRepository,
          UserSearchRepository,
          UserSearchRepository
        >
    with $Provider<UserSearchRepository> {
  UserSearchRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userSearchRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userSearchRepositoryHash();

  @$internal
  @override
  $ProviderElement<UserSearchRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UserSearchRepository create(Ref ref) {
    return userSearchRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UserSearchRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UserSearchRepository>(value),
    );
  }
}

String _$userSearchRepositoryHash() =>
    r'21880e18f15b3203aa1c7654e20a31f7effa70b1';
