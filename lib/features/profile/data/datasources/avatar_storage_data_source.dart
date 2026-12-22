import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

/// `avatars/{uid}/avatar.jpg` (docs/06 §4).
class AvatarStorageDataSource {
  new(this._storage) {
    // The defaults keep retrying for minutes, during which the user would see
    // neither progress nor an error.
    _storage
      ..setMaxUploadRetryTime(const Duration(seconds: 20))
      ..setMaxOperationRetryTime(const Duration(seconds: 10));
  }

  final FirebaseStorage _storage;

  Reference _ref(String uid) => _storage.ref('avatars/$uid/avatar.jpg');

  /// The rules require the exact content type.
  UploadTask upload(String uid, Uint8List jpeg) =>
      _ref(uid).putData(jpeg, SettableMetadata(contentType: 'image/jpeg'));

  /// Every upload gets a new token, so the URL changes with the photo and
  /// image caches never show the old one.
  Future<String> downloadUrl(String uid) => _ref(uid).getDownloadURL();

  Future<void> delete(String uid) => _ref(uid).delete();
}
