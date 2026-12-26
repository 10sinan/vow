// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_in_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the player and the moderator do with a check-in that is there, one
/// action at a time. Every method returns the outcome, or `null` if it was
/// ignored because another action is running or nobody is signed in.

@ProviderFor(CheckInController)
final checkInControllerProvider = CheckInControllerFamily._();

/// What the player and the moderator do with a check-in that is there, one
/// action at a time. Every method returns the outcome, or `null` if it was
/// ignored because another action is running or nobody is signed in.
final class CheckInControllerProvider
    extends $NotifierProvider<CheckInController, AsyncValue<void>> {
  /// What the player and the moderator do with a check-in that is there, one
  /// action at a time. Every method returns the outcome, or `null` if it was
  /// ignored because another action is running or nobody is signed in.
  CheckInControllerProvider._({
    required CheckInControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'checkInControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$checkInControllerHash();

  @override
  String toString() {
    return r'checkInControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CheckInController create() => CheckInController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CheckInControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$checkInControllerHash() => r'346548d681fb447ad06ff9372ec3539a1a53ba11';

/// What the player and the moderator do with a check-in that is there, one
/// action at a time. Every method returns the outcome, or `null` if it was
/// ignored because another action is running or nobody is signed in.

final class CheckInControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          CheckInController,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  CheckInControllerFamily._()
    : super(
        retry: null,
        name: r'checkInControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the player and the moderator do with a check-in that is there, one
  /// action at a time. Every method returns the outcome, or `null` if it was
  /// ignored because another action is running or nobody is signed in.

  CheckInControllerProvider call(String checkInId) =>
      CheckInControllerProvider._(argument: checkInId, from: this);

  @override
  String toString() => r'checkInControllerProvider';
}

/// What the player and the moderator do with a check-in that is there, one
/// action at a time. Every method returns the outcome, or `null` if it was
/// ignored because another action is running or nobody is signed in.

abstract class _$CheckInController extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get checkInId => _$args;

  AsyncValue<void> build(String checkInId);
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
