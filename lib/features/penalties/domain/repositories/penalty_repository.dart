import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';

/// Penalties are only read; Functions write them.
abstract interface class PenaltyRepository {
  /// Every penalty of one challenge, in no particular order.
  Stream<List<Penalty>> watch(String challengeId);

  /// The photos have to be uploaded to [Penalty.photoPath] first.
  Future<Result<void>> submitProof(String id, List<NewPhoto> photos);

  Future<Result<void>> complete(String id);

  Future<Result<void>> waive(String id, String reason);
}
