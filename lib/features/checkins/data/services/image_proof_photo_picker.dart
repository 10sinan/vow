import 'dart:typed_data';

import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/photos/photo_desk.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/data/services/proof_photo_processor.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/services/proof_photo_picker.dart';

class ImageProofPhotoPicker implements ProofPhotoPicker {
  const new(
    this._desk,
    this._now, [
    this._processor = const ProofPhotoProcessor(),
  ]);

  final PhotoDesk _desk;
  final DateTime Function() _now;
  final ProofPhotoProcessor _processor;

  @override
  Future<Result<PreparedPhoto?>> pick(
    ProofSource source, {
    required String uid,
    required String checkInId,
  }) async {
    try {
      final file = await _desk.pick((
        purpose: PhotoPurpose.proof,
        uid: uid,
        target: checkInId,
        source: switch (source) {
          ProofSource.camera => ImageSource.camera,
          ProofSource.gallery => ImageSource.gallery,
        },
      ));
      if (file == null) return const Success(null);
      final takenAt = source == ProofSource.camera ? _now() : null;
      return Success(await _prepare(await file.readAsBytes(), source, takenAt));
    } on PlatformException catch (e) {
      return Err(
        e.code.contains('access_denied') || e.code.contains('access_restricted')
            ? Failure.photoAccess(message: e.code)
            : Failure.unknown(message: e.code),
      );
    } on Object catch (e) {
      // Not an image, or a format the device cannot decode.
      return Err(Failure.validation(message: '${e.runtimeType}'));
    }
  }

  @override
  Future<PreparedPhoto?> takeLost({
    required String uid,
    required String checkInId,
  }) async {
    final lost = await _desk.takeLost(
      PhotoPurpose.proof,
      uid: uid,
      target: checkInId,
    );
    if (lost == null) return null;
    try {
      return await _prepare(
        lost.bytes,
        lost.request.source == ImageSource.camera
            ? ProofSource.camera
            : ProofSource.gallery,
        // When it was taken is not known any more.
        null,
      );
    } on Object {
      return null;
    }
  }

  Future<PreparedPhoto> _prepare(
    Uint8List original,
    ProofSource source,
    DateTime? capturedAt,
  ) async {
    final (:jpeg, :width, :height) = await _processor.process(original);
    return PreparedPhoto(
      jpeg: jpeg,
      width: width,
      height: height,
      source: source,
      capturedAt: capturedAt,
    );
  }
}
