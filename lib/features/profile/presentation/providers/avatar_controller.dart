import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/data/auth_data_providers.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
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
    this.canRetry = false,
  });

  final AvatarPhase phase;

  /// 0–1 while uploading.
  final double progress;

  /// The picked photo, shown right away. In profile setup it always belongs to
  /// [url] unless an operation is running.
  final Uint8List? photo;

  /// Set once the file is uploaded.
  final String? url;
  final Failure? failure;

  /// Whether `retry` can repeat what failed.
  final bool canRetry;

  bool get isBusy => phase != AvatarPhase.idle;
}

/// A photo, and its URL if it is uploaded already.
typedef _Unfinished = (Uint8List, String?);

/// Picks and uploads the signed-in user's avatar (BR-02).
///
/// With [attach] the photo is saved to the profile straight away. Profile setup
/// passes `false`: the rules do not accept a `photoUrl` before the profile is
/// complete, so the setup form saves [AvatarState.url] itself (BR-03).
@riverpod
class AvatarController extends _$AvatarController {
  AvatarUpload? _upload;

  /// What to go back to when the user backs out, cancels or an upload fails:
  /// the last photo whose file was stored. If saving that one failed, the
  /// error and [_settledRetry] are part of it: its file replaced the old one.
  AvatarState _settled = const AvatarState();
  _Unfinished? _settledRetry;

  /// What `retry` continues with.
  _Unfinished? _unfinished;

  /// A file was stored that no profile points to yet (profile setup).
  bool _hasLooseFile = false;

  @override
  AvatarState build({required bool attach}) => const AvatarState();

  Future<void> pick(AvatarSource source) => _run(() async {
    final picker = ref.read(avatarPickerProvider);
    _set(AvatarState(phase: AvatarPhase.preparing, photo: state.photo));
    final picked = await picker.pick(source);
    switch (picked) {
      case Success(value: final photo?):
        await _send(photo);
      case Success():
        _goBack();
      case Err(:final failure):
        _goBack(failure);
    }
  });

  /// Continues with a photo that was picked earlier (see `LostAvatar`).
  Future<void> use(Uint8List photo) => _run(() => _send(photo));

  /// Repeats only the step that failed.
  Future<void> retry() => _run(() async {
    final unfinished = _unfinished;
    if (unfinished == null) return;
    final (photo, url) = unfinished;
    url == null ? await _send(photo) : await _save(photo, url);
  });

  Future<void> cancel() async => await _upload?.cancel();

  Future<void> remove() => _run(() async {
    final uid = _uid;
    if (uid == null) return _set(const AvatarState());
    if (!attach) {
      // Otherwise the file could still be downloaded. Busy until it is gone:
      // a late delete would hit the next photo, which has the same path.
      if (_hasLooseFile) {
        _set(const AvatarState(phase: AvatarPhase.saving));
        await ref.read(profileRepositoryProvider).discardAvatar(uid);
        _hasLooseFile = false;
      }
      return _settle(const AvatarState());
    }
    final analytics = ref.read(analyticsProvider);
    final repository = ref.read(profileRepositoryProvider);
    _set(const AvatarState(phase: AvatarPhase.saving));
    final result = await repository.removeAvatar(uid);
    switch (result) {
      case Success():
        _settle(const AvatarState());
        await analytics.log('avatar_updated', {'action': 'remove'});
      case Err(:final failure):
        _goBack(failure);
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
          // At 100% it is too late to cancel.
          phase: value < 1 ? AvatarPhase.uploading : AvatarPhase.saving,
          photo: photo,
          progress: value,
        ),
      ),
    );
    final result = await upload.result;
    // Not awaited: some streams only finish cancelling once they are done.
    unawaited(progress.cancel());
    _upload = null;
    if (upload.isStored) _hasLooseFile = !attach;
    switch (result) {
      case Success(value: final url):
        await _save(photo, url);
      case Err(failure: CancelledFailure()):
        _goBack();
      case Err(:final failure) when upload.isStored:
        _settleFailed(failure, (photo, null));
      case Err(:final failure):
        _goBack(failure, (photo, null));
    }
  }

  Future<void> _save(Uint8List photo, String url) async {
    if (!attach) {
      return _settle(AvatarState(photo: photo, url: url));
    }
    final uid = _uid;
    if (uid == null) return _set(const AvatarState());
    final analytics = ref.read(analyticsProvider);
    _set(AvatarState(phase: AvatarPhase.saving, photo: photo, url: url));
    final result = await ref
        .read(profileRepositoryProvider)
        .updateProfile(uid, ProfileUpdate(photoUrl: (value: url)));
    switch (result) {
      case Success():
        _settle(AvatarState(photo: photo, url: url));
        await analytics.log('avatar_updated', {'action': 'set'});
      case Err(:final failure):
        _settleFailed(failure, (photo, url));
    }
  }

  void _settle(AvatarState next, [_Unfinished? retry]) {
    _settled = next;
    _settledRetry = _unfinished = retry;
    _set(next);
  }

  /// The file is stored, but the profile does not show it. There is no way back
  /// to the photo before it.
  void _settleFailed(Failure failure, _Unfinished retry) => _settle(
    AvatarState(photo: retry.$1, failure: failure, canRetry: true),
    retry,
  );

  /// Shows the settled photo again, with [failure] if something went wrong.
  void _goBack([Failure? failure, _Unfinished? retry]) {
    _unfinished = retry ?? _settledRetry;
    _set(
      AvatarState(
        photo: _settled.photo,
        url: _settled.url,
        failure: failure ?? _settled.failure,
        canRetry: _unfinished != null,
      ),
    );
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
///
/// It belongs to whoever is signed in at start-up and is dropped as soon as
/// that session ends.
@Riverpod(keepAlive: true)
class LostAvatar extends _$LostAvatar {
  String? _owner;

  @override
  Future<Uint8List?> build() {
    ref.listen(authStateProvider, fireImmediately: true, (previous, next) {
      if (!next.hasValue) return;
      final uid = next.value?.uid;
      if (previous == null || !previous.hasValue) _owner = uid;
      if (uid != _owner) _owner = null;
    });
    return ref.read(avatarPickerProvider).retrieveLost();
  }

  Future<Uint8List?> take() async {
    final photo = await future;
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null || uid != _owner) return null;
    if (photo != null) state = const AsyncData(null);
    return photo;
  }
}
