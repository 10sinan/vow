import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/checkins/data/check_ins_data_providers.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/services/check_in_limits.dart';
import 'package:vow/features/checkins/presentation/providers/photo_uploader.dart';
import 'package:vow/features/penalties/data/penalties_data_providers.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';
import 'package:vow/features/penalties/presentation/providers/penalties_providers.dart';
import 'package:vow/features/penalties/presentation/providers/penalty_controller.dart';

part 'penalty_proof_form.g.dart';

@immutable
class PenaltyProofState {
  const new({
    this.photos = const [],
    this.phase = PhotoFormPhase.idle,
    this.progress = 0,
    this.failure,
    this.isSent = false,
  });

  /// In the order they are shown.
  final List<ProofPhoto> photos;
  final PhotoFormPhase phase;

  /// 0–1 over all photos while uploading.
  final double progress;
  final Failure? failure;

  /// The server has it; only the screen is left to close.
  final bool isSent;

  bool get isBusy => phase != PhotoFormPhase.idle;

  /// Whether leaving would lose photos.
  bool get hasUnsent => !isSent && photos.isNotEmpty;
}

/// The photos that prove a social penalty was done, and sending them (S17).
/// [uid] is who the form belongs to.
@riverpod
class PenaltyProofForm extends _$PenaltyProofForm {
  late final _uploader = PhotoUploader(ref.read(proofPhotoRepositoryProvider));

  /// The photos of every request. The server may have saved any of them
  /// although no answer came (§11).
  final _requests = <List<String>>[];

  @override
  PenaltyProofState build(String uid, String penaltyId) =>
      const PenaltyProofState();

  bool get _isMine => ref.read(activeUidProvider) == uid;

  String get _target => penaltyPhotoTarget(penaltyId);

  /// Takes or chooses a photo.
  Future<void> pick(ProofSource source) => _run(() async {
    if (!_isMine || state.photos.length >= CheckInLimits.maxPhotos) return;
    _set(phase: PhotoFormPhase.preparing);
    final result = await ref
        .read(proofPhotoPickerProvider)
        .pick(source, uid: uid, target: _target);
    switch (result) {
      case Success(value: final photo):
        _set(photos: [...state.photos, if (photo != null) _named(photo)]);
      case Err(:final failure):
        _set(failure: failure);
    }
  });

  /// Adds the photo that was taken when Android closed the app.
  Future<void> recover() => _run(() async {
    if (!_isMine) return;
    // Nothing can be sent before it is in the list.
    _set(phase: PhotoFormPhase.preparing);
    final photo = await ref
        .read(proofPhotoPickerProvider)
        .takeLost(uid: uid, target: _target);
    _set(
      photos: [
        ...state.photos,
        if (photo != null && state.photos.length < CheckInLimits.maxPhotos)
          _named(photo),
      ],
    );
  });

  void remove(String mediaId) {
    if (state.isBusy) return;
    _set(
      photos: [
        for (final p in state.photos)
          if (p.mediaId != mediaId) p,
      ],
    );
  }

  /// Stops the upload; what was uploaded completely is not sent again.
  Future<void> cancel() => _uploader.cancel();

  /// Uploads the photos that are not stored yet, then sends them. `null` if
  /// nothing was sent: busy, signed out or cancelled.
  ///
  /// Trying again after a failure continues where it stopped, with the same
  /// names, so the server recognises proof it has saved already (§11).
  Future<Result<void>?> send(Penalty penalty) async {
    Result<void>? outcome;
    await _run(() async {
      if (!_isMine || penalty.userId != uid || state.photos.isEmpty) return;
      final failure = await _uploader.run(
        state.photos,
        pathOf: penalty.photoPath,
        onProgress: (progress, photos) => _set(
          phase: PhotoFormPhase.uploading,
          progress: progress,
          photos: photos,
        ),
      );
      if (failure != null || _uploader.isCancelled) {
        if (failure != null) outcome = Err(failure);
        return _set(failure: failure);
      }
      // Never for whoever signed in meanwhile.
      if (!ref.mounted || !_isMine) return _set();
      _set(phase: PhotoFormPhase.sending);
      final photos = state.photos.whereType<NewPhoto>().toList();
      _requests.add([for (final p in photos) p.mediaId]);
      final analytics = ref.read(analyticsProvider);
      final result = outcome = await ref
          .read(penaltyRepositoryProvider)
          .submitProof(penalty.id, photos);
      switch (result) {
        case Success():
          _set(isSent: true);
          await _log(analytics, photos.length);
        case Err(:final failure):
          _set(
            photos: switch (failure) {
              // Its name is used up, whatever is stored there.
              CheckInFailure(
                code: CheckInErrorCode.photoMissing,
                :final mediaId,
              ) =>
                _uploader.renamed(
                  state.photos,
                  (p) => mediaId == null || p.mediaId == mediaId,
                ),
              _ => null,
            },
            failure: failure,
          );
          if (ref.mounted && isOutdated(result)) {
            ref
              ..invalidate(penaltyOfProvider(uid, penaltyId))
              ..invalidate(challengeOfProvider(uid, penalty.challengeId));
          }
      }
    });
    return outcome;
  }

  /// Whether [saved] holds what was sent: only the answer got lost, not the
  /// request. The form is done then.
  bool settle(Penalty saved) {
    if (state.isBusy ||
        state.isSent ||
        !_requests.any((ids) => listEquals(ids, saved.proofMediaIds))) {
      return false;
    }
    _set(isSent: true);
    unawaited(_log(ref.read(analyticsProvider), saved.proofMediaIds.length));
    return true;
  }

  /// §10: no IDs.
  Future<void> _log(Analytics analytics, int count) =>
      analytics.log('penalty_proof_submitted', {'photo_count': count});

  NewPhoto _named(PreparedPhoto photo) =>
      NewPhoto(ref.read(proofPhotoRepositoryProvider).newId(), photo);

  /// Idle and without a failure unless told otherwise; the photos stay.
  void _set({
    List<ProofPhoto>? photos,
    PhotoFormPhase phase = PhotoFormPhase.idle,
    double progress = 0,
    Failure? failure,
    bool isSent = false,
  }) {
    if (!ref.mounted) return;
    state = PenaltyProofState(
      photos: photos ?? state.photos,
      phase: phase,
      progress: progress,
      failure: failure,
      isSent: isSent,
    );
  }

  /// One operation at a time. The form stays alive until it ends, so leaving
  /// the screen does not break it off halfway.
  Future<void> _run(Future<void> Function() operation) async {
    if (state.isBusy || state.isSent) return;
    final link = ref.keepAlive();
    try {
      await operation();
    } finally {
      link.close();
    }
  }
}
