import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/data/auth_data_providers.dart';
import 'package:vow/features/profile/data/profile_data_providers.dart';
import 'package:vow/features/profile/domain/entities/profile_update.dart';
import 'package:vow/features/profile/domain/repositories/profile_repository.dart';
import 'package:vow/features/profile/domain/services/avatar_picker.dart';

part 'avatar_controller.g.dart';

enum AvatarPhase { idle, preparing, uploading, saving }

@immutable
class AvatarState {
  const new({
    this.phase = AvatarPhase.idle,
    this.progress = 0,
    this.photo,
    this.url,
    this.failure,
  });

  final AvatarPhase phase;

  /// 0–1 while uploading.
  final double progress;

  /// The picked photo, shown right away.
  final Uint8List? photo;

  /// Set once the file is uploaded.
  final String? url;
  final Failure? failure;

  bool get isBusy => phase != AvatarPhase.idle;

  /// There is a photo to try again with.
  bool get canRetry => !isBusy && failure != null && photo != null;
}

/// Picks and uploads the signed-in user's avatar (BR-02).
///
/// With [attach] the photo is saved to the profile straight away. Profile setup
/// passes `false`: the rules do not accept a `photoUrl` before the profile is
/// complete, so the setup form saves [AvatarState.url] itself (BR-03).
@riverpod
class AvatarController extends _$AvatarController {
  AvatarUpload? _upload;

  @override
  AvatarState build({required bool attach}) => const AvatarState();

  Future<void> pick(AvatarSource source) => _run(() async {
    final picker = ref.read(avatarPickerProvider);
    _set(AvatarState(phase: AvatarPhase.preparing, url: state.url));
    final picked = await picker.pick(source);
    switch (picked) {
      case Success(value: final photo?):
        await _send(photo);
      case Success():
        _set(AvatarState(url: state.url));
      case Err(:final failure):
        _set(AvatarState(url: state.url, failure: failure));
    }
  });

  /// Continues with a photo that was picked earlier (see `LostAvatar`).
  Future<void> use(Uint8List photo) => _run(() => _send(photo));

  /// Repeats only the step that failed.
  Future<void> retry() => _run(() async {
    final photo = state.photo;
    if (photo == null) return;
    final url = state.url;
    url == null ? await _send(photo) : await _save(photo, url);
  });

  Future<void> cancel() async => await _upload?.cancel();

  Future<void> remove() => _run(() async {
    if (!attach) return _set(const AvatarState());
    final uid = _uid;
    if (uid == null) return _set(const AvatarState());
    final analytics = ref.read(analyticsProvider);
    final repository = ref.read(profileRepositoryProvider);
    _set(const AvatarState(phase: AvatarPhase.saving));
    final result = await repository.removeAvatar(uid);
    _set(
      AvatarState(
        failure: result.when(success: (_) => null, failure: (f) => f),
      ),
    );
    if (result.isSuccess) {
      await analytics.log('avatar_updated', {'action': 'remove'});
    }
  });

  /// Profile setup uses this too, before there is an `activeUid`.
  String? get _uid => ref.read(authRepositoryProvider).currentUser?.uid;

  Future<void> _send(Uint8List photo) async {
    final uid = _uid;
    if (uid == null) return _set(const AvatarState());
    final upload = _upload = ref
        .read(profileRepositoryProvider)
        .uploadAvatar(uid, photo);
    _set(AvatarState(phase: AvatarPhase.uploading, photo: photo));
    final progress = upload.progress.listen(
      (value) => _set(
        AvatarState(
          phase: AvatarPhase.uploading,
          photo: photo,
          progress: value,
        ),
      ),
    );
    final result = await upload.result;
    // Not awaited: some streams only finish cancelling once they are done.
    unawaited(progress.cancel());
    _upload = null;
    switch (result) {
      case Success(value: final url):
        await _save(photo, url);
      case Err(failure: CancelledFailure()):
        _set(const AvatarState());
      case Err(:final failure):
        _set(AvatarState(photo: photo, failure: failure));
    }
  }

  Future<void> _save(Uint8List photo, String url) async {
    if (!attach) return _set(AvatarState(photo: photo, url: url));
    final uid = _uid;
    if (uid == null) return _set(const AvatarState());
    final analytics = ref.read(analyticsProvider);
    _set(AvatarState(phase: AvatarPhase.saving, photo: photo, url: url));
    final result = await ref
        .read(profileRepositoryProvider)
        .updateProfile(uid, ProfileUpdate(photoUrl: (value: url)));
    _set(
      AvatarState(
        photo: photo,
        url: url,
        failure: result.when(success: (_) => null, failure: (f) => f),
      ),
    );
    if (result.isSuccess) {
      await analytics.log('avatar_updated', {'action': 'set'});
    }
  }

  void _set(AvatarState next) {
    if (ref.mounted) state = next;
  }

  /// One operation at a time. The controller stays alive until it ends, so
  /// leaving the screen does not lose the photo halfway.
  Future<void> _run(Future<void> Function() operation) async {
    if (state.isBusy) return;
    final link = ref.keepAlive();
    try {
      await operation();
    } finally {
      link.close();
    }
  }
}

/// The photo Android handed over after killing the app while the camera was
/// open. Fetched at start-up; the first avatar editor that opens takes it.
@Riverpod(keepAlive: true)
class LostAvatar extends _$LostAvatar {
  @override
  Future<Uint8List?> build() => ref.read(avatarPickerProvider).retrieveLost();

  Future<Uint8List?> take() async {
    final photo = await future;
    if (photo != null) state = const AsyncData(null);
    return photo;
  }
}
