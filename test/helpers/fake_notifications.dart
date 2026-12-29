import 'dart:async';

import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/notifications/domain/entities/app_notification.dart';
import 'package:vow/features/notifications/domain/repositories/notification_repository.dart';

import 'fake_challenges.dart';

/// In-memory [NotificationRepository] without any notifications.
class FakeNotificationRepository implements NotificationRepository {
  /// All of them, newest first.
  final all = FakeLive<List<AppNotification>>(const []);
  final unread = FakeLive<int>(0);

  /// The limits asked for, once per listener.
  final limits = <int>[];

  /// The writes, as text.
  final calls = <String>[];

  /// The outcome of the next writes; success once used up.
  final failures = <Failure?>[];

  /// The latest one that was to be marked with the others.
  DateTime? readUpTo;

  /// Holds back the answers of the writes.
  Completer<void>? pending;

  @override
  Stream<NotificationPage> watch(String uid, {required int limit}) {
    limits.add(limit);
    return all.watch().map(
      (found) =>
          (items: found.take(limit).toList(), hasMore: found.length > limit),
    );
  }

  @override
  Stream<int> watchUnreadCount(String uid) => unread.watch();

  Future<Result<void>> _do(String call) async {
    calls.add(call);
    await pending?.future;
    final failure = failures.isEmpty ? null : failures.removeAt(0);
    return failure == null ? const Success(null) : Err(failure);
  }

  @override
  Future<Result<void>> markRead(AppNotification notification) =>
      _do('read ${notification.id}');

  @override
  Future<Result<void>> markAllRead(String uid, {required DateTime upTo}) {
    readUpTo = upTo;
    return _do('read all $uid');
  }
}
