import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/firebase/online_write.dart';
import 'package:vow/core/firebase/server_confirmed.dart';
import 'package:vow/features/friends/data/models/friendship_dto.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/domain/entities/friendship.dart';

/// Thrown when the stored record no longer allows the action (BR-09).
class FriendshipConflict implements Exception {
  const new(this.relation);

  final FriendRelation relation;
}

class FriendshipFirestoreDataSource {
  const new(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('friendships');

  /// The `userIds` filter is what lets the rules accept the query.
  Stream<List<FriendshipDto>> watchAll(String uid) =>
      serverConfirmed(
        _collection
            .where('userIds', arrayContains: uid)
            .snapshots(includeMetadataChanges: true),
        unconfirmed: (page) => page.docs.isEmpty && page.metadata.isFromCache,
      ).map(
        (page) => [for (final d in page.docs) FriendshipDto.fromJson(d.data())],
      );

  Future<void> perform(FriendAction action, String me, String other) async {
    final cleared = await _run(action, me, other);
    // A declined request was in the way (BR-06). Deleting and creating it in
    // one transaction would count as an update, which the rules reject.
    if (cleared) await _run(action, me, other);
  }

  /// Returns whether the action has to run again on the now missing record.
  Future<bool> _run(FriendAction action, String me, String other) {
    final ref = _collection.doc(friendshipId(me, other));
    return onlineWrite(
      _firestore,
      read: ref,
      write: (tx, snap) {
        final data = snap.data();
        final relation = relationOf(
          data == null ? null : FriendshipDto.fromJson(data).toDomain(),
          me,
        );
        if (!allowedActions(relation).contains(action)) {
          throw FriendshipConflict(relation);
        }
        final now = FieldValue.serverTimestamp();
        switch (action) {
          case FriendAction.add when relation == FriendRelation.declinedByMe:
            tx.delete(ref);
            return true;
          case FriendAction.add:
            tx.set(ref, _new(me, other, {'status': 'pending'}));
          case FriendAction.block when relation == FriendRelation.none:
            tx.set(
              ref,
              _new(me, other, {'status': 'blocked', 'blockedBy': me}),
            );
          case FriendAction.block:
            tx.update(ref, {
              'status': 'blocked',
              'blockedBy': me,
              'updatedAt': now,
            });
          case FriendAction.accept || FriendAction.decline:
            tx.update(ref, {
              'status': action == FriendAction.accept ? 'accepted' : 'declined',
              'respondedAt': now,
              'updatedAt': now,
            });
          case FriendAction.withdraw ||
              FriendAction.remove ||
              FriendAction.unblock:
            tx.delete(ref);
        }
        return false;
      },
    );
  }

  static Map<String, Object?> _new(
    String me,
    String other,
    Map<String, Object?> state,
  ) => {
    'userIds': friendshipUserIds(me, other),
    'requesterId': me,
    'addresseeId': other,
    ...state,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
