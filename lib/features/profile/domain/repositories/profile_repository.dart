import 'dart:typed_data';

import 'package:vow/core/result/result.dart';
import 'package:vow/features/profile/domain/entities/profile_update.dart';

/// A running avatar upload.
abstract interface class AvatarUpload {
  /// 0–1, and 1 once cancelling is no longer possible. Closes when the upload
  /// ends, successfully or not.
  Stream<double> get progress;

  /// Whether the file has replaced the previous one, whose URL is dead then.
  bool get isStored;

  /// The download URL, or `Failure.cancelled` after [cancel].
  Future<Result<String>> get result;

  /// Has no effect once the file is stored: it has then already replaced the
  /// previous one, so stopping would leave the profile without a photo.
  Future<void> cancel();
}

/// Writes to the signed-in user's own profile (modules/profile-friends §8.1).
abstract interface class ProfileRepository {
  /// Writes the changed fields. Fails (instead of queueing) while offline.
  Future<Result<void>> updateProfile(String uid, ProfileUpdate update);

  /// Uploads the JPEG only. The photo is not visible to anyone until its URL
  /// has been saved with [updateProfile] (BR-02).
  AvatarUpload uploadAvatar(String uid, Uint8List jpeg);

  /// Deletes a file that was uploaded but never saved to the profile.
  Future<void> discardAvatar(String uid);

  /// Clears `photoUrl`, then deletes the file (BR-02).
  Future<Result<void>> removeAvatar(String uid);
}
