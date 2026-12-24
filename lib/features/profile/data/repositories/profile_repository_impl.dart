import 'dart:async';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:vow/core/errors/firebase_failure_mapper.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/data/datasources/user_firestore_data_source.dart';
import 'package:vow/features/auth/data/models/app_user_dto.dart';
import 'package:vow/features/profile/data/datasources/avatar_storage_data_source.dart';
import 'package:vow/features/profile/domain/entities/profile_update.dart';
import 'package:vow/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const new(this._users, this._avatars);

  final UserFirestoreDataSource _users;
  final AvatarStorageDataSource _avatars;

  @override
  Future<Result<void>> updateProfile(String uid, ProfileUpdate update) async {
    if (update.isEmpty) return const Success(null);
    try {
      await _users.updateFields(uid, toFields(update));
      return const Success(null);
    } on Object catch (e) {
      return Err(mapFirebaseFailure(e));
    }
  }

  @visibleForTesting
  static Map<String, Object?> toFields(ProfileUpdate update) => {
    'displayName': ?update.displayName,
    if (update.bio case final bio?) 'bio': bio.value,
    if (update.photoUrl case final photo?) 'photoUrl': photo.value,
    'timezone': ?update.timezone,
    'locale': ?update.locale,
    if (update.notificationPrefs case final prefs?)
      'notificationPrefs': AppUserDto.prefsToJson(prefs),
  };

  @override
  AvatarUpload uploadAvatar(String uid, Uint8List jpeg) => _FirebaseUpload(
    _avatars.upload(uid, jpeg),
    () => _avatars.downloadUrl(uid),
  );

  @override
  Future<Result<void>> removeAvatar(String uid) async {
    final result = await updateProfile(
      uid,
      const ProfileUpdate(photoUrl: (value: null)),
    );
    if (result.isSuccess) await discardAvatar(uid);
    return result;
  }

  @override
  Future<void> discardAvatar(String uid) async {
    try {
      await _avatars.delete(uid);
    } on Object catch (e) {
      // The photo is not shown anywhere. A leftover file is replaced by the
      // next upload or removed with the account.
      debugPrint('avatar file not deleted: $e');
    }
  }
}

class _FirebaseUpload implements AvatarUpload {
  new(this._task, Future<String> Function() downloadUrl) {
    result = _finish(downloadUrl);
  }

  final UploadTask _task;
  @override
  bool isStored = false;

  @override
  late final Future<Result<String>> result;

  Future<Result<String>> _finish(Future<String> Function() downloadUrl) async {
    try {
      await _task;
      isStored = true;
      return Success(await downloadUrl());
    } on Object catch (e) {
      return Err(mapFirebaseFailure(e));
    }
  }

  @override
  Stream<double> get progress => _task.snapshotEvents
      .where((s) => s.totalBytes > 0)
      .map((s) => s.bytesTransferred / s.totalBytes)
      // Failures are reported by [result].
      .handleError((_) {});

  @override
  Future<void> cancel() async {
    // Not remembered: the plugin ignores a cancel that comes too early, and
    // the user may have to tap again.
    if (!isStored) await _task.cancel();
  }
}
