import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/firebase/online_write.dart';
import 'package:vow/core/firebase/server_confirmed.dart';
import 'package:vow/features/auth/data/models/app_user_dto.dart';

/// `users` access. Creation, deletion and the username go through Cloud
/// Functions (BR-04, BR-05); the owner edits the other profile fields here.
class UserFirestoreDataSource {
  const new(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<AppUserDto?> watchUser(String uid) =>
      serverConfirmed(
        _firestore
            .collection('users')
            .doc(uid)
            // Otherwise "missing" would not be repeated once the server agrees.
            .snapshots(includeMetadataChanges: true),
        unconfirmed: (snap) => !snap.exists && snap.metadata.isFromCache,
      ).map((snap) {
        final data = snap.data();
        return data == null ? null : _dto(snap.id, data);
      }).distinct();

  static AppUserDto _dto(String id, Map<String, dynamic> data) =>
      AppUserDto.fromJson({...data, 'uid': data['uid'] ?? id});

  /// `users/{uid}/private/data` (docs/04 §3.1).
  Stream<String?> watchBlockReason(String uid) =>
      serverConfirmed(
            _firestore
                .doc('users/$uid/private/data')
                .snapshots(includeMetadataChanges: true),
            unconfirmed: (snap) => !snap.exists && snap.metadata.isFromCache,
          )
          .map(
            (snap) => switch (snap.data()) {
              {'moderation': {'reason': final String reason}} => reason,
              _ => null,
            },
          )
          .distinct();

  /// Writes exactly [fields]. `updatedAt` is not one of the fields the rules
  /// let the owner touch, so it is not added (docs/06 §3.1).
  Future<void> updateFields(String uid, Map<String, Object?> fields) {
    final ref = _firestore.collection('users').doc(uid);
    return onlineWrite(
      _firestore,
      read: ref,
      write: (tx, _) => tx.update(ref, fields),
    );
  }

  /// Users whose username starts with [prefix]. Asks the server: from the
  /// cache, an offline search would look like "no such user".
  Future<List<AppUserDto>> searchByUsername(
    String prefix, {
    required int limit,
  }) async {
    final page = await _firestore
        .collection('users')
        .orderBy('username')
        .startAt([prefix])
        .endAt(['$prefix\uf8ff'])
        .limit(limit)
        .get(const GetOptions(source: Source.server))
        .timeout(onlineTimeout);
    return [for (final doc in page.docs) _dto(doc.id, doc.data())];
  }

  /// BR-08: drops the local cache. The instance must be terminated first;
  /// the SDK re-creates it (with the same settings) on next use.
  Future<void> clearLocalCache() async {
    await _firestore.terminate();
    await _firestore.clearPersistence();
  }
}
