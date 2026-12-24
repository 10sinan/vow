// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'avatar_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Picks and uploads the signed-in user's avatar (BR-02).
///
/// With [attach] the photo is saved to the profile straight away. Profile setup
/// passes `false`: the rules do not accept a `photoUrl` before the profile is
/// complete, so the setup form saves [AvatarState.url] itself (BR-03).

@ProviderFor(AvatarController)
final avatarControllerProvider = AvatarControllerFamily._();

/// Picks and uploads the signed-in user's avatar (BR-02).
///
/// With [attach] the photo is saved to the profile straight away. Profile setup
/// passes `false`: the rules do not accept a `photoUrl` before the profile is
/// complete, so the setup form saves [AvatarState.url] itself (BR-03).
final class AvatarControllerProvider
    extends $NotifierProvider<AvatarController, AvatarState> {
  /// Picks and uploads the signed-in user's avatar (BR-02).
  ///
  /// With [attach] the photo is saved to the profile straight away. Profile setup
  /// passes `false`: the rules do not accept a `photoUrl` before the profile is
  /// complete, so the setup form saves [AvatarState.url] itself (BR-03).
  AvatarControllerProvider._({
    required AvatarControllerFamily super.from,
    required bool super.argument,
  }) : super(
         retry: null,
         name: r'avatarControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$avatarControllerHash();

  @override
  String toString() {
    return r'avatarControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AvatarController create() => AvatarController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AvatarState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AvatarState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AvatarControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$avatarControllerHash() => r'767b33b62601313a42162e9406f8fe3fa2dcc779';

/// Picks and uploads the signed-in user's avatar (BR-02).
///
/// With [attach] the photo is saved to the profile straight away. Profile setup
/// passes `false`: the rules do not accept a `photoUrl` before the profile is
/// complete, so the setup form saves [AvatarState.url] itself (BR-03).

final class AvatarControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          AvatarController,
          AvatarState,
          AvatarState,
          AvatarState,
          bool
        > {
  AvatarControllerFamily._()
    : super(
        retry: null,
        name: r'avatarControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Picks and uploads the signed-in user's avatar (BR-02).
  ///
  /// With [attach] the photo is saved to the profile straight away. Profile setup
  /// passes `false`: the rules do not accept a `photoUrl` before the profile is
  /// complete, so the setup form saves [AvatarState.url] itself (BR-03).

  AvatarControllerProvider call({required bool attach}) =>
      AvatarControllerProvider._(argument: attach, from: this);

  @override
  String toString() => r'avatarControllerProvider';
}

/// Picks and uploads the signed-in user's avatar (BR-02).
///
/// With [attach] the photo is saved to the profile straight away. Profile setup
/// passes `false`: the rules do not accept a `photoUrl` before the profile is
/// complete, so the setup form saves [AvatarState.url] itself (BR-03).

abstract class _$AvatarController extends $Notifier<AvatarState> {
  late final _$args = ref.$arg as bool;
  bool get attach => _$args;

  AvatarState build({required bool attach});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AvatarState, AvatarState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AvatarState, AvatarState>,
              AvatarState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(attach: _$args));
  }
}

/// The photo Android handed over after killing the app while the camera was
/// open. Fetched at start-up; the first avatar editor that opens takes it.
///
/// It belongs to whoever is signed in at start-up and is dropped as soon as
/// that session ends.

@ProviderFor(LostAvatar)
final lostAvatarProvider = LostAvatarProvider._();

/// The photo Android handed over after killing the app while the camera was
/// open. Fetched at start-up; the first avatar editor that opens takes it.
///
/// It belongs to whoever is signed in at start-up and is dropped as soon as
/// that session ends.
final class LostAvatarProvider
    extends $AsyncNotifierProvider<LostAvatar, Uint8List?> {
  /// The photo Android handed over after killing the app while the camera was
  /// open. Fetched at start-up; the first avatar editor that opens takes it.
  ///
  /// It belongs to whoever is signed in at start-up and is dropped as soon as
  /// that session ends.
  LostAvatarProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lostAvatarProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lostAvatarHash();

  @$internal
  @override
  LostAvatar create() => LostAvatar();
}

String _$lostAvatarHash() => r'a6b56a970ff338c1aba1b74a567ea0d8e934dc7a';

/// The photo Android handed over after killing the app while the camera was
/// open. Fetched at start-up; the first avatar editor that opens takes it.
///
/// It belongs to whoever is signed in at start-up and is dropped as soon as
/// that session ends.

abstract class _$LostAvatar extends $AsyncNotifier<Uint8List?> {
  FutureOr<Uint8List?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Uint8List?>, Uint8List?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Uint8List?>, Uint8List?>,
              AsyncValue<Uint8List?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
