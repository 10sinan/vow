// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moderation_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Decisions about one user, check-in or comment.

@ProviderFor(ModerationController)
final moderationControllerProvider = ModerationControllerFamily._();

/// Decisions about one user, check-in or comment.
final class ModerationControllerProvider
    extends $NotifierProvider<ModerationController, AsyncValue<void>> {
  /// Decisions about one user, check-in or comment.
  ModerationControllerProvider._({
    required ModerationControllerFamily super.from,
    required (ReportTargetType, String) super.argument,
  }) : super(
         retry: null,
         name: r'moderationControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$moderationControllerHash();

  @override
  String toString() {
    return r'moderationControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  ModerationController create() => ModerationController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ModerationControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$moderationControllerHash() =>
    r'6e84019c5186bddd2dcfb55b713c29aac3ce5e95';

/// Decisions about one user, check-in or comment.

final class ModerationControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ModerationController,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          (ReportTargetType, String)
        > {
  ModerationControllerFamily._()
    : super(
        retry: null,
        name: r'moderationControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Decisions about one user, check-in or comment.

  ModerationControllerProvider call(ReportTargetType type, String targetId) =>
      ModerationControllerProvider._(argument: (type, targetId), from: this);

  @override
  String toString() => r'moderationControllerProvider';
}

/// Decisions about one user, check-in or comment.

abstract class _$ModerationController extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as (ReportTargetType, String);
  ReportTargetType get type => _$args.$1;
  String get targetId => _$args.$2;

  AsyncValue<void> build(ReportTargetType type, String targetId);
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
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}

/// Gives one user the admin role or takes it away (BR-02).

@ProviderFor(RoleController)
final roleControllerProvider = RoleControllerFamily._();

/// Gives one user the admin role or takes it away (BR-02).
final class RoleControllerProvider
    extends $NotifierProvider<RoleController, AsyncValue<void>> {
  /// Gives one user the admin role or takes it away (BR-02).
  RoleControllerProvider._({
    required RoleControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'roleControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$roleControllerHash();

  @override
  String toString() {
    return r'roleControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RoleController create() => RoleController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RoleControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$roleControllerHash() => r'44f12bd07e7467b40f044a78b2bc6e732bbb2b6e';

/// Gives one user the admin role or takes it away (BR-02).

final class RoleControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          RoleController,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  RoleControllerFamily._()
    : super(
        retry: null,
        name: r'roleControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gives one user the admin role or takes it away (BR-02).

  RoleControllerProvider call(String uid) =>
      RoleControllerProvider._(argument: uid, from: this);

  @override
  String toString() => r'roleControllerProvider';
}

/// Gives one user the admin role or takes it away (BR-02).

abstract class _$RoleController extends $Notifier<AsyncValue<void>> {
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
