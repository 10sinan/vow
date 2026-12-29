import 'package:vow/core/errors/firebase_failure_mapper.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/notifications/data/datasources/notification_firestore_data_source.dart';
import 'package:vow/features/notifications/data/models/notification_dto.dart';
import 'package:vow/features/notifications/domain/entities/app_notification.dart';
import 'package:vow/features/notifications/domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  const new(this._store);

  final NotificationFirestoreDataSource _store;

  @override
  Stream<NotificationPage> watch(String uid, {required int limit}) => _store
      // One more tells whether there are older ones.
      .watch(uid, limit + 1)
      .map(
        (found) =>
            (items: _known(found.take(limit)), hasMore: found.length > limit),
      )
      .handleError(_rethrow);

  @override
  Stream<int> watchUnreadCount(String uid) => _store
      .watchUnread(uid, NotificationRepository.unreadLimit)
      .map((found) => _known(found).length)
      .handleError(_rethrow);

  @override
  Future<Result<void>> markRead(AppNotification notification) =>
      _write(() => _store.markRead(notification.id, notification.createdAt));

  @override
  Future<Result<void>> markAllRead(String uid, {required DateTime upTo}) =>
      _write(() => _store.markAllRead(uid, upTo));

  /// The same ones are left out of the list and of the count (BR-21).
  static List<AppNotification> _known(Iterable<NotificationDto?> found) => [
    for (final dto in found) ?dto?.toDomain(),
  ];

  static Never _rethrow(Object error) {
    // ignore: only_throw_errors, the presentation layer expects a Failure
    throw mapFirebaseFailure(error);
  }

  Future<Result<void>> _write(Future<void> Function() run) async {
    try {
      await run();
      return const Success(null);
    } on Object catch (e) {
      return Err(mapFirebaseFailure(e));
    }
  }
}
