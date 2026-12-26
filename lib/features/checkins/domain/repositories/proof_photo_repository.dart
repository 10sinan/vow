import 'dart:typed_data';

import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';

/// One running upload.
abstract interface class ProofUpload {
  /// 0–1.
  Stream<double> get progress;

  Future<Result<void>> get result;

  Future<void> cancel();
}

abstract interface class ProofPhotoRepository {
  /// Random, so nobody can guess the address of a photo (§5).
  String newId();

  ProofUpload upload(String path, Uint8List jpeg);

  /// The bytes of a stored photo. Never a download URL: whoever knows one
  /// could open the photo for ever (D15).
  Future<Result<Uint8List>> load(String path);

  Stream<List<ProofMedia>> watchMedia(String challengeId, String checkInId);
}
