import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/data/repositories/check_in_repository_impl.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/penalties/data/datasources/penalty_firestore_data_source.dart';
import 'package:vow/features/penalties/data/datasources/penalty_functions_data_source.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';
import 'package:vow/features/penalties/domain/repositories/penalty_repository.dart';

class PenaltyRepositoryImpl implements PenaltyRepository {
  const new(this._store, this._functions);

  final PenaltyFirestoreDataSource _store;
  final PenaltyFunctionsDataSource _functions;

  @override
  Stream<List<Penalty>> watch(String challengeId) => _store
      .watch(challengeId)
      .map((items) => [for (final p in items) p.toDomain()])
      .handleError(rethrowAsFailure);

  @override
  Stream<Penalty> watchOne(String id) => _store
      .watchById(id)
      .map((p) => p.toDomain())
      .handleError(rethrowAsFailure);

  @override
  Future<Result<void>> submitProof(String id, List<NewPhoto> photos) => _call(
    'submitPenaltyProof',
    {'penaltyId': id, 'photos': photosToCallable(photos)},
  );

  @override
  Future<Result<void>> complete(String id) =>
      _call('resolvePenalty', {'penaltyId': id, 'decision': 'complete'});

  @override
  Future<Result<void>> waive(String id, String reason) => _call(
    'resolvePenalty',
    {'penaltyId': id, 'decision': 'waive', 'reason': reason},
  );

  Future<Result<void>> _call(String name, Map<String, Object?> input) =>
      tryCheckIn(() => _functions.call(name, input));
}
