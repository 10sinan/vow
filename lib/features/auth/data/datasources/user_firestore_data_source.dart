import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/features/auth/data/models/app_user_dto.dart';

/// Reads `users/{uid}`. Writes go through Cloud Functions (BR-04, BR-05).
class UserFirestoreDataSource {
  const new(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<AppUserDto?> watchUser(String uid) =>
      _firestore.collection('users').doc(uid).snapshots().map((snap) {
        final data = snap.data();
        if (data == null) return null;
        return AppUserDto.fromJson({...data, 'uid': data['uid'] ?? snap.id});
      });

  /// BR-08: drops the local cache. The instance must be terminated first;
  /// the SDK re-creates it (with the same settings) on next use.
  Future<void> clearLocalCache() async {
    await _firestore.terminate();
    await _firestore.clearPersistence();
  }
}
