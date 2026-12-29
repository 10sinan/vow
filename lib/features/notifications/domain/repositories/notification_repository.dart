import 'package:vow/core/result/result.dart';
import 'package:vow/features/notifications/domain/entities/app_notification.dart';

/// The latest notifications, newest first.
typedef NotificationPage = ({List<AppNotification> items, bool hasMore});

/// Cloud Functions create, renew and delete notifications; the app only marks
/// them read. Streams are live and fail with a `Failure`.
abstract interface class NotificationRepository {
  Stream<NotificationPage> watch(String uid, {required int limit});

  /// How many are unread; [unreadLimit] stands for "that many or more".
  Stream<int> watchUnreadCount(String uid);

  static const unreadLimit = 100;

  /// Leaves [notification] unread if it was renewed since it was shown (BR-20).
  Future<Result<void>> markRead(AppNotification notification);

  /// Every unread one up to [upTo], the `createdAt` of the latest one the user
  /// saw. What arrived or was renewed since then stays unread.
  Future<Result<void>> markAllRead(String uid, {required DateTime upTo});
}
