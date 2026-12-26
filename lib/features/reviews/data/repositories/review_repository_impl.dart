import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/firebase/confirmed_query.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/data/datasources/check_in_firestore_data_source.dart';
import 'package:vow/features/checkins/data/datasources/check_in_functions_data_source.dart';
import 'package:vow/features/checkins/data/repositories/check_in_repository_impl.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';
import 'package:vow/features/reviews/data/models/check_in_review_dto.dart';
import 'package:vow/features/reviews/domain/repositories/review_repository.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  const new(this._firestore, this._checkIns, this._functions);

  final FirebaseFirestore _firestore;
  final CheckInFirestoreDataSource _checkIns;
  final CheckInFunctionsDataSource _functions;

  @override
  Stream<List<CheckIn>> watchQueue(String challengeId) => _checkIns
      .watchQueue(challengeId)
      .map((items) => [for (final c in items) c.toDomain()])
      .handleError(rethrowAsFailure);

  @override
  Stream<List<CheckInReview>> watchHistory(
    String challengeId,
    String checkInId,
  ) =>
      watchList(
            _firestore
                .collection('checkInReviews')
                .where('challengeId', isEqualTo: challengeId)
                .where('checkInId', isEqualTo: checkInId),
            (doc) =>
                CheckInReviewDto.fromJson({...doc.data()!, 'id': doc.id})
                    .toDomain(),
          )
          .map((all) => all.nonNulls.toList()..sort(_oldestFirst))
          .handleError(rethrowAsFailure);

  static int _oldestFirst(CheckInReview a, CheckInReview b) =>
      switch ((a.createdAt, b.createdAt)) {
        (final x?, final y?) => x.compareTo(y),
        _ => 0,
      };

  @override
  Future<Result<void>> decide(
    String checkInId, {
    required String revision,
    required ReviewDecision decision,
    String? reason,
  }) => tryCheckIn(
    () => _functions.call('reviewCheckIn', {
      'checkInId': checkInId,
      'revision': revision,
      'decision': decision.wire,
      'reason': reason,
    }),
  );
}
