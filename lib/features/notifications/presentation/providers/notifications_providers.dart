import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/presentation/providers/action_state.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/providers/session_value.dart';
import 'package:vow/features/notifications/data/notifications_data_providers.dart';
import 'package:vow/features/notifications/domain/entities/app_notification.dart';
import 'package:vow/features/notifications/domain/repositories/notification_repository.dart';

part 'notifications_providers.g.dart';

@Riverpod(retry: noRetry)
Stream<NotificationPage> notificationsOf(Ref ref, String uid, int limit) =>
    ref.watch(notificationRepositoryProvider).watch(uid, limit: limit);

/// The latest [limit] notifications, live.
@riverpod
AsyncValue<NotificationPage> notifications(Ref ref, int limit) =>
    forSession(ref, (uid) => ref.watch(notificationsOfProvider(uid, limit)));

/// Tries again by itself: the bell has no button for that.
@riverpod
Stream<int> unreadCountOf(Ref ref, String uid) =>
    ref.watch(notificationRepositoryProvider).watchUnreadCount(uid);

/// The number on the bell. Zero, which shows none, while it is not known; after
/// an error the last one is not known to be right any more.
@riverpod
int unreadCount(Ref ref) =>
    forSession(
      ref,
      (uid) => ref.watch(unreadCountOfProvider(uid)),
    ).unwrapPrevious().value ??
    0;

/// Marks notifications read. The state is that of "mark all".
@riverpod
class NotificationReader extends _$NotificationReader {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// To be called when [notification] is opened. Nobody waits for it: if it
  /// fails, the notification stays unread (BR-20).
  Future<void> open(AppNotification notification) async {
    final analytics = ref.read(analyticsProvider);
    // The screen may be left meanwhile.
    final link = ref.keepAlive();
    final marking = notification.isRead
        ? null
        : ref.read(notificationRepositoryProvider).markRead(notification);
    // Offline the write takes a while to give up; the tap counts at once.
    await analytics.log('notification_opened', {
      'type': notification.type.wire,
    });
    await marking;
    link.close();
  }

  /// Marks everything up to [upTo], the time of the latest one on the screen.
  /// The outcome, or `null` if it was ignored because this is under way
  /// already or nobody is signed in.
  Future<Result<void>?> markAll({required DateTime upTo}) async {
    final uid = ref.read(activeUidProvider);
    if (state.isLoading || uid == null) return null;
    final analytics = ref.read(analyticsProvider);
    final link = ref.keepAlive();
    state = const AsyncLoading();
    final result = await ref
        .read(notificationRepositoryProvider)
        .markAllRead(uid, upTo: upTo);
    if (ref.mounted) state = asyncFromResult(result);
    link.close();
    if (result.isSuccess) await analytics.log('notifications_all_read');
    return result;
  }
}
