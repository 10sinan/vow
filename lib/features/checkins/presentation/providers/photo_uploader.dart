import 'dart:async';

import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/repositories/proof_photo_repository.dart';

/// What a form with photos is busy with.
enum PhotoFormPhase { idle, preparing, uploading, sending }

/// Uploads the photos of one form, one after the other.
class PhotoUploader {
  new(this._repository);

  final ProofPhotoRepository _repository;
  ProofUpload? _upload;
  bool _isCancelled = false;

  /// Whether the last [run] was stopped.
  bool get isCancelled => _isCancelled;

  /// Stops [run]; what was uploaded completely is not sent again.
  Future<void> cancel() async {
    _isCancelled = true;
    await _upload?.cancel();
  }

  /// Uploads those of [photos] that are not stored yet to [pathOf] them.
  /// [onProgress] gets 0–1 over all of them and the photos as they are now.
  /// Returns why it stopped, or `null` if all are stored or it was cancelled.
  Future<Failure?> run(
    List<ProofPhoto> photos, {
    required String Function(String mediaId) pathOf,
    required void Function(double progress, List<ProofPhoto> photos) onProgress,
  }) async {
    _isCancelled = false;
    var all = photos;
    final waiting = [
      for (final p in photos)
        if (p is NewPhoto && !p.isUploaded) p,
    ];
    for (final (index, photo) in waiting.indexed) {
      if (_isCancelled) return null;
      void show(double progress) =>
          onProgress((index + progress) / waiting.length, all);
      show(0);
      final upload = _upload = _repository.upload(
        pathOf(photo.mediaId),
        photo.photo.jpeg,
      );
      final progress = upload.progress.listen(show);
      final result = await upload.result;
      // Not awaited: some streams only finish cancelling once they are done.
      unawaited(progress.cancel());
      _upload = null;
      switch (result) {
        case Success():
          all = [
            for (final p in all)
              if (p == photo) photo.uploaded() else p,
          ];
          show(1);
        case Err(:final failure):
          // The file may be there all the same, and cannot be replaced.
          all = renamed(all, (p) => p == photo);
          show(0);
          if (failure is CancelledFailure) {
            _isCancelled = true;
            return null;
          }
          return failure;
      }
    }
    return null;
  }

  /// Gives the new photos [which] applies to another name, so that they are
  /// uploaded again.
  List<ProofPhoto> renamed(
    List<ProofPhoto> photos,
    bool Function(NewPhoto photo) which,
  ) => [
    for (final p in photos)
      if (p is NewPhoto && which(p)) p.renamed(_repository.newId()) else p,
  ];
}
