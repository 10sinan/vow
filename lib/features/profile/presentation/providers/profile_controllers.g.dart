// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(EditProfileController)
final editProfileControllerProvider = EditProfileControllerProvider._();

final class EditProfileControllerProvider
    extends $NotifierProvider<EditProfileController, AsyncValue<void>> {
  EditProfileControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'editProfileControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$editProfileControllerHash();

  @$internal
  @override
  EditProfileController create() => EditProfileController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$editProfileControllerHash() =>
    r'f9d757602c85dec59ac5ccb5ec007c793dfb9e7f';

abstract class _$EditProfileController extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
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
    return element.handleCreate(ref, build);
  }
}

/// Notification switches. They flip at once and go back if saving fails.
///
/// The state is what the user chose on this screen, or `null` to show the
/// stored value.

@ProviderFor(NotificationPrefsController)
final notificationPrefsControllerProvider =
    NotificationPrefsControllerProvider._();

/// Notification switches. They flip at once and go back if saving fails.
///
/// The state is what the user chose on this screen, or `null` to show the
/// stored value.
final class NotificationPrefsControllerProvider
    extends $NotifierProvider<NotificationPrefsController, NotificationPrefs?> {
  /// Notification switches. They flip at once and go back if saving fails.
  ///
  /// The state is what the user chose on this screen, or `null` to show the
  /// stored value.
  NotificationPrefsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationPrefsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationPrefsControllerHash();

  @$internal
  @override
  NotificationPrefsController create() => NotificationPrefsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationPrefs? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationPrefs?>(value),
    );
  }
}

String _$notificationPrefsControllerHash() =>
    r'260c9edaf421a4d7c8aee46419a8ac129147a501';

/// Notification switches. They flip at once and go back if saving fails.
///
/// The state is what the user chose on this screen, or `null` to show the
/// stored value.

abstract class _$NotificationPrefsController
    extends $Notifier<NotificationPrefs?> {
  NotificationPrefs? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NotificationPrefs?, NotificationPrefs?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NotificationPrefs?, NotificationPrefs?>,
              NotificationPrefs?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
