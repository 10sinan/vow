// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in account, or `null` when signed out.

@ProviderFor(authState)
final authStateProvider = AuthStateProvider._();

/// The signed-in account, or `null` when signed out.

final class AuthStateProvider
    extends
        $FunctionalProvider<AsyncValue<AuthUser?>, AuthUser?, Stream<AuthUser?>>
    with $FutureModifier<AuthUser?>, $StreamProvider<AuthUser?> {
  /// The signed-in account, or `null` when signed out.
  AuthStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authStateHash();

  @$internal
  @override
  $StreamProviderElement<AuthUser?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<AuthUser?> create(Ref ref) {
    return authState(ref);
  }
}

String _$authStateHash() => r'77a1bfaaf734442d65c4e40dc4ac34ec55b85f7f';

/// `users/{uid}` of the signed-in account. `null` when signed out, while the
/// e-mail is unverified, or while `onUserCreate` has not written it yet.

@ProviderFor(currentAppUser)
final currentAppUserProvider = CurrentAppUserProvider._();

/// `users/{uid}` of the signed-in account. `null` when signed out, while the
/// e-mail is unverified, or while `onUserCreate` has not written it yet.

final class CurrentAppUserProvider
    extends
        $FunctionalProvider<AsyncValue<AppUser?>, AppUser?, Stream<AppUser?>>
    with $FutureModifier<AppUser?>, $StreamProvider<AppUser?> {
  /// `users/{uid}` of the signed-in account. `null` when signed out, while the
  /// e-mail is unverified, or while `onUserCreate` has not written it yet.
  CurrentAppUserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentAppUserProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentAppUserHash();

  @$internal
  @override
  $StreamProviderElement<AppUser?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<AppUser?> create(Ref ref) {
    return currentAppUser(ref);
  }
}

String _$currentAppUserHash() => r'2a940ec4b57c6f4db6fdc0a286c488be0160a98e';

/// Why the signed-in account is blocked (modules/admin BR-18). Not for
/// [activeUid], which such an account does not have.

@ProviderFor(blockReason)
final blockReasonProvider = BlockReasonProvider._();

/// Why the signed-in account is blocked (modules/admin BR-18). Not for
/// [activeUid], which such an account does not have.

final class BlockReasonProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, Stream<String?>>
    with $FutureModifier<String?>, $StreamProvider<String?> {
  /// Why the signed-in account is blocked (modules/admin BR-18). Not for
  /// [activeUid], which such an account does not have.
  BlockReasonProvider._()
    : super(
        from: null,
        argument: null,
        retry: noRetry,
        name: r'blockReasonProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$blockReasonHash();

  @$internal
  @override
  $StreamProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<String?> create(Ref ref) {
    return blockReason(ref);
  }
}

String _$blockReasonHash() => r'7481d6938bbce8b8da2594c5e5c03f563f5d8749';

/// Whether the onboarding (S02) has been seen on this device.

@ProviderFor(OnboardingSeen)
final onboardingSeenProvider = OnboardingSeenProvider._();

/// Whether the onboarding (S02) has been seen on this device.
final class OnboardingSeenProvider
    extends $NotifierProvider<OnboardingSeen, bool> {
  /// Whether the onboarding (S02) has been seen on this device.
  OnboardingSeenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingSeenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingSeenHash();

  @$internal
  @override
  OnboardingSeen create() => OnboardingSeen();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$onboardingSeenHash() => r'42a61e5878176e50232e53ee688551aa2fe74fbf';

/// Whether the onboarding (S02) has been seen on this device.

abstract class _$OnboardingSeen extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The signed-in user once they may use the app: profile complete and not
/// blocked. Everything that belongs to a user hangs off this (or [activeUid]),
/// so it goes away on sign-out.

@ProviderFor(activeUser)
final activeUserProvider = ActiveUserProvider._();

/// The signed-in user once they may use the app: profile complete and not
/// blocked. Everything that belongs to a user hangs off this (or [activeUid]),
/// so it goes away on sign-out.

final class ActiveUserProvider
    extends $FunctionalProvider<AppUser?, AppUser?, AppUser?>
    with $Provider<AppUser?> {
  /// The signed-in user once they may use the app: profile complete and not
  /// blocked. Everything that belongs to a user hangs off this (or [activeUid]),
  /// so it goes away on sign-out.
  ActiveUserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeUserProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeUserHash();

  @$internal
  @override
  $ProviderElement<AppUser?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppUser? create(Ref ref) {
    return activeUser(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppUser? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppUser?>(value),
    );
  }
}

String _$activeUserHash() => r'a76b7491e7ceec65a39c012e742fefb6ec107398';

@ProviderFor(activeUid)
final activeUidProvider = ActiveUidProvider._();

final class ActiveUidProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  ActiveUidProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeUidProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeUidHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return activeUid(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$activeUidHash() => r'1751c95d3b6d6b57ed74997b53de4dddb17ee988';
