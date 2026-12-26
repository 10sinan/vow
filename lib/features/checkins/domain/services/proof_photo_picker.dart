import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';

/// Picks a photo and makes it ready to be uploaded (BR-06).
abstract interface class ProofPhotoPicker {
  /// `null` when the user backs out. [checkInId] is what the photo is for.
  Future<Result<PreparedPhoto?>> pick(
    ProofSource source, {
    required String uid,
    required String checkInId,
  });

  /// Android may close the app while the camera is open; this returns the
  /// photo that was taken then for the same check-in, once.
  Future<PreparedPhoto?> takeLost({
    required String uid,
    required String checkInId,
  });
}
