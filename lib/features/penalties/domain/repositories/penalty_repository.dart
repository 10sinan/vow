import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';

/// Penalties are only read; Functions write them.
abstract interface class PenaltyRepository {
  /// Every penalty of one challenge, in no particular order.
  Stream<List<Penalty>> watch(String challengeId);

  /// One penalty. Fails with a `NotFoundFailure` or a `PermissionFailure` if
  /// there is none: the rules refuse to read what does not exist.
  Stream<Penalty> watchOne(String id);

  /// The photos have to be uploaded to [Penalty.photoPath] first.
  Future<Result<void>> submitProof(String id, List<NewPhoto> photos);

  Future<Result<void>> complete(String id);

  Future<Result<void>> waive(String id, String reason);
}
