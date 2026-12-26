import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/data/check_ins_data_providers.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/repositories/proof_photo_repository.dart';
import 'package:vow/features/checkins/domain/services/check_in_limits.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';

part 'check_in_form.g.dart';

enum CheckInFormPhase { idle, preparing, uploading, sending }

@immutable
class CheckInFormState {
  const new({
    required this.photos,
    this.phase = CheckInFormPhase.idle,
    this.progress = 0,
    this.failure,
    this.hasNewContent = false,
    this.isSent = false,
  });

  /// In the order they are shown.
  final List<ProofPhoto> photos;
  final CheckInFormPhase phase;

  /// 0–1 over all photos while uploading.
  final double progress;
  final Failure? failure;

  /// Whether leaving would lose photos.
  final bool hasNewContent;

  /// The server has it; only the screen is left to close.
  final bool isSent;

  bool get isBusy => phase != CheckInFormPhase.idle;
}

/// The photos of a check-in that is being written, and sending it (S12).
///
/// Without [original] it is today's check-in of the challenge. Otherwise it
/// changes [original], or adds the proof the moderator asked for; [original]
/// is the version the form was opened with, so its revision is the one the
/// changes are based on (BR-11).
@riverpod
class CheckInForm extends _$CheckInForm {
  ProofUpload? _upload;
  bool _isCancelled = false;

  /// The day the files uploaded so far are named after.
  CalendarDay? _day;

  /// What was sent so far. The server may have saved any of it although no
  /// answer came (§11).
  final _requests = <({List<String> mediaIds, String? note})>[];

  @override
  CheckInFormState build(String challengeId, CheckIn? original) =>
      CheckInFormState(photos: _initial);

  /// Extra proof only adds to what is there (BR-12).
  bool get _isExtraProof => original?.status == CheckInStatus.needsMoreProof;

  List<ProofPhoto> get _initial => [
    if (original case final original? when !_isExtraProof)
      for (final id in original.mediaIds) SavedPhoto(id),
  ];

  /// Takes or chooses a photo. [day] is today in the challenge.
  Future<void> pick(ProofSource source, CalendarDay day) => _run(() async {
    final uid = ref.read(activeUidProvider);
    if (uid == null || state.photos.length >= CheckInLimits.maxPhotos) return;
    _set(phase: CheckInFormPhase.preparing);
    final result = await ref
        .read(proofPhotoPickerProvider)
        .pick(source, uid: uid, checkInId: _idOf(uid, day));
    switch (result) {
      case Success(value: final photo):
        _set(photos: [...state.photos, if (photo != null) _named(photo)]);
      case Err(:final failure):
        _set(failure: failure);
    }
  });

  /// Adds the photo that was taken when Android closed the app (§11).
  Future<void> recover(CalendarDay day) => _run(() async {
    final uid = ref.read(activeUidProvider);
    if (uid == null) return;
    // Nothing can be sent before it is in the list.
    _set(phase: CheckInFormPhase.preparing);
    final photo = await ref
        .read(proofPhotoPickerProvider)
        .takeLost(uid: uid, checkInId: _idOf(uid, day));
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
  Future<void> cancel() async {
    _isCancelled = true;
    await _upload?.cancel();
  }

  /// Uploads the photos that are not stored yet, then sends the check-in.
  /// `null` if nothing was sent: busy, signed out or cancelled.
  ///
  /// Trying again after a failure continues where it stopped. The same photos
  /// keep their names then, so the server recognises a check-in it has saved
  /// although the answer was lost (§11). [current] is the check-in as it is
  /// now, if there is one.
  Future<Result<void>?> send(
    CalendarDay day,
    String? note, {
    CheckIn? current,
  }) async {
    Result<void>? outcome;
    await _run(() async {
      final uid = ref.read(activeUidProvider);
      if (uid == null) return;
      _isCancelled = false;
      if (original == null && _day != day) {
        // The files belong to the check-in of another day.
        if (_day != null) _set(photos: _renamed((_) => true));
        _day = day;
      }
      final failure = await _uploadAll(uid, day);
      if (failure != null || _isCancelled) {
        if (failure != null) outcome = Err(failure);
        return _set(failure: failure);
      }
      // Leaving the screen no longer stops it, signing out does.
      if (ref.read(activeUidProvider) != uid) return _set();
      _set(phase: CheckInFormPhase.sending);
      final photos = state.photos;
      // An own change that was saved without an answer is no reason to refuse
      // the next one; anybody else's still is (BR-11).
      final base = current != null && _requests.any((r) => _holds(current, r))
          ? current
          : original;
      _requests.add((mediaIds: _idsOf(photos), note: note));
      final analytics = ref.read(analyticsProvider);
      final result = outcome = await _submit(day, note, photos, base);
      switch (result) {
        case Success():
          _finish(uid, day);
          await _log(analytics, note, photos);
        case Err(:final failure):
          _set(
            photos: switch (failure) {
              // Its name is used up, whatever is stored there.
              CheckInFailure(
                code: CheckInErrorCode.photoMissing,
                :final mediaId,
              ) =>
                _renamed((p) => mediaId == null || p.mediaId == mediaId),
              _ => null,
            },
            failure: failure,
          );
      }
    });
    return outcome;
  }

  /// Whether [saved] is what the form would send again: only the answer got
  /// lost, not the request. The form is done then.
  bool settle(CheckIn saved, String? note) {
    final photos = state.photos;
    if (state.isBusy ||
        state.isSent ||
        // Changed since it was sent: not the same any more.
        !_requests.any(
          (r) =>
              listEquals(r.mediaIds, _idsOf(photos)) &&
              r.note == note &&
              _holds(saved, r),
        )) {
      return false;
    }
    _finish(saved.userId, saved.day);
    unawaited(_log(ref.read(analyticsProvider), note, photos));
    return true;
  }

  /// Whether [saved] is the result of [request].
  bool _holds(CheckIn saved, ({List<String> mediaIds, String? note}) request) {
    final ids = saved.mediaIds;
    if (!_isExtraProof) {
      return listEquals(ids, request.mediaIds) && saved.note == request.note;
    }
    final before = ids.length - request.mediaIds.length;
    return before >= 0 && listEquals(ids.sublist(before), request.mediaIds);
  }

  void _finish(String uid, CalendarDay day) {
    _set(isSent: true);
    if (!ref.mounted) return;
    ref.invalidate(feedOfProvider(uid, challengeId));
    // It may have been asked for while there was none.
    if (original == null) {
      ref.invalidate(checkInOfProvider(uid, _idOf(uid, day)));
    }
  }

  static List<String> _idsOf(List<ProofPhoto> photos) => [
    for (final p in photos) p.mediaId,
  ];

  Future<Failure?> _uploadAll(String uid, CalendarDay day) async {
    final waiting = [
      for (final p in state.photos)
        if (p is NewPhoto && !p.isUploaded) p,
    ];
    final repository = ref.read(proofPhotoRepositoryProvider);
    for (final (index, photo) in waiting.indexed) {
      if (_isCancelled) return null;
      void show(double progress) => _set(
        phase: CheckInFormPhase.uploading,
        progress: (index + progress) / waiting.length,
      );
      show(0);
      final upload = _upload = repository.upload(
        CheckIn.photoPathOf(challengeId, uid, _idOf(uid, day), photo.mediaId),
        photo.photo.jpeg,
      );
      final progress = upload.progress.listen(show);
      final result = await upload.result;
      // Not awaited: some streams only finish cancelling once they are done.
      unawaited(progress.cancel());
      _upload = null;
      switch (result) {
        case Success():
          _set(
            phase: CheckInFormPhase.uploading,
            progress: (index + 1) / waiting.length,
            photos: [
              for (final p in state.photos)
                if (p == photo) photo.uploaded() else p,
            ],
          );
        case Err(:final failure):
          // The file may be there all the same, and cannot be replaced.
          _set(photos: _renamed((p) => p == photo));
          if (failure is CancelledFailure) {
            _isCancelled = true;
            return null;
          }
          return failure;
      }
    }
    return null;
  }

  Future<Result<void>> _submit(
    CalendarDay day,
    String? note,
    List<ProofPhoto> photos,
    CheckIn? base,
  ) {
    final repository = ref.read(checkInRepositoryProvider);
    final added = photos.whereType<NewPhoto>().toList();
    return original == null || base == null
        ? repository.submit(challengeId, day, note: note, photos: added)
        : _isExtraProof
        ? repository.addProof(base.id, added)
        : repository.edit(
            base.id,
            revision: base.revision,
            note: note,
            photos: [
              for (final p in photos)
                // Added by a request whose answer got lost.
                if (base.mediaIds.contains(p.mediaId))
                  SavedPhoto(p.mediaId)
                else
                  p,
            ],
          );
  }

  /// §10: no IDs and no texts.
  Future<void> _log(Analytics analytics, String? note, List<ProofPhoto> all) {
    if (_isExtraProof) {
      return analytics.log('extra_proof_submitted', {
        'photo_count': all.length,
      });
    }
    if (original != null) return analytics.log('checkin_edited');
    final sources = {for (final p in all.whereType<NewPhoto>()) p.photo.source};
    return analytics.log('checkin_submitted', {
      'photo_count': all.length,
      // Not a bool: Analytics takes only numbers and texts.
      'has_note': note == null ? 0 : 1,
      'source': sources.length == 1 ? sources.single.name : 'mixed',
    });
  }

  String _idOf(String uid, CalendarDay day) =>
      original?.id ?? CheckIn.idOf(challengeId, uid, day);

  NewPhoto _named(PreparedPhoto photo) =>
      NewPhoto(ref.read(proofPhotoRepositoryProvider).newId(), photo);

  /// Gives the new photos [which] applies to another name, so that they are
  /// uploaded again.
  List<ProofPhoto> _renamed(bool Function(NewPhoto photo) which) {
    final repository = ref.read(proofPhotoRepositoryProvider);
    return [
      for (final p in state.photos)
        if (p is NewPhoto && which(p)) p.renamed(repository.newId()) else p,
    ];
  }

  /// Idle and without a failure unless told otherwise; the photos stay.
  void _set({
    List<ProofPhoto>? photos,
    CheckInFormPhase phase = CheckInFormPhase.idle,
    double progress = 0,
    Failure? failure,
    bool isSent = false,
  }) {
    if (!ref.mounted) return;
    final all = photos ?? state.photos;
    state = CheckInFormState(
      photos: all,
      hasNewContent: !listEquals(_idsOf(all), _idsOf(_initial)),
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
