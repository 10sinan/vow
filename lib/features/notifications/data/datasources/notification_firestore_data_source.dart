import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/firebase/confirmed_query.dart';
import 'package:vow/core/firebase/online_write.dart';
import 'package:vow/features/notifications/data/models/notification_dto.dart';

class NotificationFirestoreDataSource {
  const new(this._firestore);

  /// How many are marked in one transaction.
  static const _groupSize = 100;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  JsonQuery _unread(String uid) => _notifications
      .where('userId', isEqualTo: uid)
      .where('isRead', isEqualTo: false);

  static NotificationDto? _parse(JsonDoc doc) =>
      NotificationDto.tryParse({...doc.data()!, 'id': doc.id});

  /// `null` stands for one that this version does not know.
  Stream<List<NotificationDto?>> watch(String uid, int limit) => watchList(
    _notifications
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(limit),
    _parse,
  );

  Stream<List<NotificationDto?>> watchUnread(String uid, int limit) =>
      watchList(_unread(uid).limit(limit), _parse);

  /// Only if it is still the one from [seenAt] (modules/notifications BR-20).
  Future<void> markRead(String id, DateTime seenAt) =>
      _markRead([(_notifications.doc(id), seenAt)]);

  /// What is unread and not newer than [upTo], whatever its type: a type this
  /// version does not know would otherwise turn up as unread after an update.
  Future<void> markAllRead(String uid, DateTime upTo) async {
    var seen = [
      for (final (ref, createdAt) in await _loadUnread(uid))
        if (createdAt != null && !createdAt.isAfter(upTo)) (ref, createdAt),
    ];
    for (var attempt = 1; ; attempt++) {
      try {
        for (var i = 0; i < seen.length; i += _groupSize) {
          await _markRead(seen.skip(i).take(_groupSize).toList());
        }
        return;
      } on FirebaseException catch (e) {
        // The rules refuse to read a notification that is gone, and that stops
        // its whole group. Again without those, and without what is done.
        if (e.code != 'permission-denied' || attempt == 3) rethrow;
        final now = {
          for (final (ref, createdAt) in await _loadUnread(uid))
            ref.id: createdAt,
        };
        seen = [
          for (final (ref, createdAt) in seen)
            if (now[ref.id] == createdAt) (ref, createdAt),
        ];
      }
    }
  }

  Future<List<(DocumentReference<Map<String, dynamic>>, DateTime?)>>
  _loadUnread(String uid) async {
    final all = <(DocumentReference<Map<String, dynamic>>, DateTime?)>[];
    Object? after;
    do {
      final (page, next) = await readPage(
        _unread(uid),
        (doc) => (doc.reference, _createdAt(doc)),
        size: _groupSize,
        after: after,
      );
      all.addAll(page);
      after = next;
    } while (after != null);
    return all;
  }

  Future<void> _markRead(List<_Seen> seen) => onlineWriteAll<void>(
    _firestore,
    read: [for (final (ref, _) in seen) ref],
    write: (tx, current) {
      for (final (i, doc) in current.indexed) {
        final isSame = doc.exists && _createdAt(doc) == seen[i].$2;
        if (!isSame || doc.data()?['isRead'] == true) continue;
        // The rules ask for the time, too (K15).
        tx.update(doc.reference, {
          'isRead': true,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    },
  );

  static DateTime? _createdAt(JsonDoc doc) => switch (doc.data()) {
    {'createdAt': final Timestamp at} => at.toDate(),
    _ => null,
  };
}

/// A notification and the `createdAt` it had when the user saw it.
typedef _Seen = (DocumentReference<Map<String, dynamic>>, DateTime);
