// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friends_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// All records of [uid]. Keyed by the user, so that another account on the
/// same device starts from "loading" and never sees the previous list.

@ProviderFor(friendshipsOf)
final friendshipsOfProvider = FriendshipsOfFamily._();

/// All records of [uid]. Keyed by the user, so that another account on the
/// same device starts from "loading" and never sees the previous list.

final class FriendshipsOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Friendship>>,
          List<Friendship>,
          Stream<List<Friendship>>
        >
    with $FutureModifier<List<Friendship>>, $StreamProvider<List<Friendship>> {
  /// All records of [uid]. Keyed by the user, so that another account on the
  /// same device starts from "loading" and never sees the previous list.
  FriendshipsOfProvider._({
    required FriendshipsOfFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'friendshipsOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$friendshipsOfHash();

  @override
  String toString() {
    return r'friendshipsOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Friendship>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Friendship>> create(Ref ref) {
    final argument = this.argument as String;
    return friendshipsOf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FriendshipsOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$friendshipsOfHash() => r'5daad98b659c9d75e1670368e029a2870b77c170';

/// All records of [uid]. Keyed by the user, so that another account on the
/// same device starts from "loading" and never sees the previous list.

final class FriendshipsOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Friendship>>, String> {
  FriendshipsOfFamily._()
    : super(
        retry: noRetry,
        name: r'friendshipsOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// All records of [uid]. Keyed by the user, so that another account on the
  /// same device starts from "loading" and never sees the previous list.

  FriendshipsOfProvider call(String uid) =>
      FriendshipsOfProvider._(argument: uid, from: this);

  @override
  String toString() => r'friendshipsOfProvider';
}

/// The signed-in user's records: the single stream (D4) behind every list,
/// button and badge below.

@ProviderFor(friendships)
final friendshipsProvider = FriendshipsProvider._();

/// The signed-in user's records: the single stream (D4) behind every list,
/// button and badge below.

final class FriendshipsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Friendship>>,
          AsyncValue<List<Friendship>>,
          AsyncValue<List<Friendship>>
        >
    with $Provider<AsyncValue<List<Friendship>>> {
  /// The signed-in user's records: the single stream (D4) behind every list,
  /// button and badge below.
  FriendshipsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'friendshipsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$friendshipsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Friendship>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Friendship>> create(Ref ref) {
    return friendships(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Friendship>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Friendship>>>(value),
    );
  }
}

String _$friendshipsHash() => r'578156472b5369a01d299d7c3e39e852a02794e9';

/// User IDs per relation, most recent change first.

@ProviderFor(usersByRelation)
final usersByRelationProvider = UsersByRelationProvider._();

/// User IDs per relation, most recent change first.

final class UsersByRelationProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<FriendRelation, List<String>>>,
          AsyncValue<Map<FriendRelation, List<String>>>,
          AsyncValue<Map<FriendRelation, List<String>>>
        >
    with $Provider<AsyncValue<Map<FriendRelation, List<String>>>> {
  /// User IDs per relation, most recent change first.
  UsersByRelationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'usersByRelationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$usersByRelationHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<Map<FriendRelation, List<String>>>>
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  AsyncValue<Map<FriendRelation, List<String>>> create(Ref ref) {
    return usersByRelation(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    AsyncValue<Map<FriendRelation, List<String>>> value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<Map<FriendRelation, List<String>>>>(
            value,
          ),
    );
  }
}

String _$usersByRelationHash() => r'6d734453dd5c2a29f7aee2f69c91361a3ce45507';

@ProviderFor(relationWith)
final relationWithProvider = RelationWithFamily._();

final class RelationWithProvider
    extends
        $FunctionalProvider<
          AsyncValue<FriendRelation>,
          AsyncValue<FriendRelation>,
          AsyncValue<FriendRelation>
        >
    with $Provider<AsyncValue<FriendRelation>> {
  RelationWithProvider._({
    required RelationWithFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'relationWithProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$relationWithHash();

  @override
  String toString() {
    return r'relationWithProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<FriendRelation>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<FriendRelation> create(Ref ref) {
    final argument = this.argument as String;
    return relationWith(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<FriendRelation> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<FriendRelation>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RelationWithProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$relationWithHash() => r'd1d1143a13fde67991495a68b2c2d07f1552e2a9';

final class RelationWithFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<FriendRelation>, String> {
  RelationWithFamily._()
    : super(
        retry: null,
        name: r'relationWithProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  RelationWithProvider call(String uid) =>
      RelationWithProvider._(argument: uid, from: this);

  @override
  String toString() => r'relationWithProvider';
}

/// Badge on the Friends tab.

@ProviderFor(incomingRequestCount)
final incomingRequestCountProvider = IncomingRequestCountProvider._();

/// Badge on the Friends tab.

final class IncomingRequestCountProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Badge on the Friends tab.
  IncomingRequestCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incomingRequestCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incomingRequestCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return incomingRequestCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$incomingRequestCountHash() =>
    r'483306b3e93650e36f65b01c6a9fba989905f7a9';

@ProviderFor(usersWithPrefix)
final usersWithPrefixProvider = UsersWithPrefixFamily._();

final class UsersWithPrefixProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AppUser>>,
          List<AppUser>,
          FutureOr<List<AppUser>>
        >
    with $FutureModifier<List<AppUser>>, $FutureProvider<List<AppUser>> {
  UsersWithPrefixProvider._({
    required UsersWithPrefixFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'usersWithPrefixProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$usersWithPrefixHash();

  @override
  String toString() {
    return r'usersWithPrefixProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<AppUser>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AppUser>> create(Ref ref) {
    final argument = this.argument as String;
    return usersWithPrefix(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is UsersWithPrefixProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$usersWithPrefixHash() => r'e129138cee5c84a790c34392d4bd2c9af1c8c1e5';

final class UsersWithPrefixFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<AppUser>>, String> {
  UsersWithPrefixFamily._()
    : super(
        retry: noRetry,
        name: r'usersWithPrefixProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  UsersWithPrefixProvider call(String prefix) =>
      UsersWithPrefixProvider._(argument: prefix, from: this);

  @override
  String toString() => r'usersWithPrefixProvider';
}

/// Search results the user may see (BR-04). Waits for the friendships, so a
/// blocked person never flashes up.

@ProviderFor(userSearch)
final userSearchProvider = UserSearchFamily._();

/// Search results the user may see (BR-04). Waits for the friendships, so a
/// blocked person never flashes up.

final class UserSearchProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AppUser>>,
          AsyncValue<List<AppUser>>,
          AsyncValue<List<AppUser>>
        >
    with $Provider<AsyncValue<List<AppUser>>> {
  /// Search results the user may see (BR-04). Waits for the friendships, so a
  /// blocked person never flashes up.
  UserSearchProvider._({
    required UserSearchFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'userSearchProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$userSearchHash();

  @override
  String toString() {
    return r'userSearchProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<AppUser>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<AppUser>> create(Ref ref) {
    final argument = this.argument as String;
    return userSearch(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<AppUser>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<AppUser>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is UserSearchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$userSearchHash() => r'c603d3c7b4cf09f1b85428bd66c62119f0078948';

/// Search results the user may see (BR-04). Waits for the friendships, so a
/// blocked person never flashes up.

final class UserSearchFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<List<AppUser>>, String> {
  UserSearchFamily._()
    : super(
        retry: null,
        name: r'userSearchProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Search results the user may see (BR-04). Waits for the friendships, so a
  /// blocked person never flashes up.

  UserSearchProvider call(String prefix) =>
      UserSearchProvider._(argument: prefix, from: this);

  @override
  String toString() => r'userSearchProvider';
}

/// Runs friend actions towards one user, one at a time.

@ProviderFor(FriendActionController)
final friendActionControllerProvider = FriendActionControllerFamily._();

/// Runs friend actions towards one user, one at a time.
final class FriendActionControllerProvider
    extends $NotifierProvider<FriendActionController, AsyncValue<void>> {
  /// Runs friend actions towards one user, one at a time.
  FriendActionControllerProvider._({
    required FriendActionControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'friendActionControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$friendActionControllerHash();

  @override
  String toString() {
    return r'friendActionControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FriendActionController create() => FriendActionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FriendActionControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$friendActionControllerHash() =>
    r'783028584fae8a0f877425cf67f0a409130fd897';

/// Runs friend actions towards one user, one at a time.

final class FriendActionControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          FriendActionController,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  FriendActionControllerFamily._()
    : super(
        retry: null,
        name: r'friendActionControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Runs friend actions towards one user, one at a time.

  FriendActionControllerProvider call(String uid) =>
      FriendActionControllerProvider._(argument: uid, from: this);

  @override
  String toString() => r'friendActionControllerProvider';
}

/// Runs friend actions towards one user, one at a time.

abstract class _$FriendActionController extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get uid => _$args;

  AsyncValue<void> build(String uid);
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
