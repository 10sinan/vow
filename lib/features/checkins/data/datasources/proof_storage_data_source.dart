import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

/// `proofs/{challengeId}/{userId}/{checkInId}/{mediaId}.jpg` (docs/06 §4).
class ProofStorageDataSource {
  new(this._storage) {
    // The defaults keep retrying for minutes, during which the user would see
    // neither progress nor an error.
    _storage
      ..setMaxUploadRetryTime(const Duration(seconds: 20))
      ..setMaxDownloadRetryTime(const Duration(seconds: 20));
  }

  /// Same limit as in storage.rules.
  static const int maxBytes = 5 * 1024 * 1024;

  final FirebaseStorage _storage;

  /// The rules require the exact content type.
  UploadTask upload(String path, Uint8List jpeg) => _storage
      .ref(path)
      .putData(jpeg, SettableMetadata(contentType: 'image/jpeg'));

  /// `null` if it is empty.
  Future<Uint8List?> read(String path) => _storage.ref(path).getData(maxBytes);
}
