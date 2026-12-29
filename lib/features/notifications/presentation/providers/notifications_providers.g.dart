// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(notificationsOf)
final notificationsOfProvider = NotificationsOfFamily._();

final class NotificationsOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<NotificationPage>,
          NotificationPage,
          Stream<NotificationPage>
        >
    with $FutureModifier<NotificationPage>, $StreamProvider<NotificationPage> {
  NotificationsOfProvider._({
    required NotificationsOfFamily super.from,
    required (String, int) super.argument,
  }) : super(
         retry: noRetry,
         name: r'notificationsOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$notificationsOfHash();

  @override
  String toString() {
    return r'notificationsOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<NotificationPage> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<NotificationPage> create(Ref ref) {
    final argument = this.argument as (String, int);
    return notificationsOf(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is NotificationsOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$notificationsOfHash() => r'1dcd35bf4ce35f61a00fe17175ef97003b301ac4';

final class NotificationsOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<NotificationPage>, (String, int)> {
  NotificationsOfFamily._()
    : super(
        retry: noRetry,
        name: r'notificationsOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  NotificationsOfProvider call(String uid, int limit) =>
      NotificationsOfProvider._(argument: (uid, limit), from: this);

  @override
  String toString() => r'notificationsOfProvider';
}

/// The latest [limit] notifications, live.

@ProviderFor(notifications)
final notificationsProvider = NotificationsFamily._();

/// The latest [limit] notifications, live.

final class NotificationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<NotificationPage>,
          AsyncValue<NotificationPage>,
          AsyncValue<NotificationPage>
        >
    with $Provider<AsyncValue<NotificationPage>> {
  /// The latest [limit] notifications, live.
  NotificationsProvider._({
    required NotificationsFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'notificationsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$notificationsHash();

  @override
  String toString() {
    return r'notificationsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<NotificationPage>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<NotificationPage> create(Ref ref) {
    final argument = this.argument as int;
    return notifications(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<NotificationPage> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<NotificationPage>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NotificationsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$notificationsHash() => r'80815cc53aa2b57d3a72151d88153330b04d6b46';

/// The latest [limit] notifications, live.

final class NotificationsFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<NotificationPage>, int> {
  NotificationsFamily._()
    : super(
        retry: null,
        name: r'notificationsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The latest [limit] notifications, live.

  NotificationsProvider call(int limit) =>
      NotificationsProvider._(argument: limit, from: this);

  @override
  String toString() => r'notificationsProvider';
}

/// Tries again by itself: the bell has no button for that.

@ProviderFor(unreadCountOf)
final unreadCountOfProvider = UnreadCountOfFamily._();

/// Tries again by itself: the bell has no button for that.

final class UnreadCountOfProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// Tries again by itself: the bell has no button for that.
  UnreadCountOfProvider._({
    required UnreadCountOfFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'unreadCountOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$unreadCountOfHash();

  @override
  String toString() {
    return r'unreadCountOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    final argument = this.argument as String;
    return unreadCountOf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is UnreadCountOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$unreadCountOfHash() => r'4141b08c5b400390588a8f26d200b288ff913cb1';

/// Tries again by itself: the bell has no button for that.

final class UnreadCountOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<int>, String> {
  UnreadCountOfFamily._()
    : super(
        retry: null,
        name: r'unreadCountOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Tries again by itself: the bell has no button for that.

  UnreadCountOfProvider call(String uid) =>
      UnreadCountOfProvider._(argument: uid, from: this);

  @override
  String toString() => r'unreadCountOfProvider';
}

/// The number on the bell. Zero, which shows none, while it is not known; after
/// an error the last one is not known to be right any more.

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

/// The number on the bell. Zero, which shows none, while it is not known; after
/// an error the last one is not known to be right any more.

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// The number on the bell. Zero, which shows none, while it is not known; after
  /// an error the last one is not known to be right any more.
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadCountHash() => r'4eed7139738b045149b86e8531407411d2d31b78';

/// Marks notifications read. The state is that of "mark all".

@ProviderFor(NotificationReader)
final notificationReaderProvider = NotificationReaderProvider._();

/// Marks notifications read. The state is that of "mark all".
final class NotificationReaderProvider
    extends $NotifierProvider<NotificationReader, AsyncValue<void>> {
  /// Marks notifications read. The state is that of "mark all".
  NotificationReaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationReaderProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationReaderHash();

  @$internal
  @override
  NotificationReader create() => NotificationReader();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$notificationReaderHash() =>
    r'fb332cdbac723e2f11e42495db99d4941dd0e2c8';

/// Marks notifications read. The state is that of "mark all".

abstract class _$NotificationReader extends $Notifier<AsyncValue<void>> {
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
