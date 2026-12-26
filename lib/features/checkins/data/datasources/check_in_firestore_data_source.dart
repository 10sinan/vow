import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/firebase/confirmed_query.dart';
import 'package:vow/features/checkins/data/models/check_in_dto.dart';

/// Reads check-ins and what is known about their photos. Only Functions write
/// them (D12). Every query names the challenge: that is what lets the rules
/// accept it (docs/06 §3.1).
class CheckInFirestoreDataSource {
  const new(this._firestore);

  static const pageSize = 20;

  final FirebaseFirestore _firestore;

  JsonQuery _of(String challengeId) => _firestore
      .collection('dailyCheckIns')
      .where('challengeId', isEqualTo: challengeId);

  Stream<List<CheckInDto>> watchOwn(
    String challengeId,
    String uid, {
    String? fromDayKey,
  }) {
    final own = _of(challengeId).where('userId', isEqualTo: uid);
    return watchList(
      (fromDayKey == null
              ? own
              : own.where('dayKey', isGreaterThanOrEqualTo: fromDayKey))
          .orderBy('dayKey'),
      _parse,
    );
  }

  Stream<CheckInDto> watch(String id) =>
      watchOne(_firestore.collection('dailyCheckIns').doc(id), _parse);

  Future<(List<CheckInDto>, Object?)> feed(String challengeId, Object? after) =>
      readPage(
        _of(challengeId).orderBy('dayKey', descending: true),
        _parse,
        size: pageSize,
        after: after,
      );

  /// What waits for the moderator, the most urgent first.
  Stream<List<CheckInDto>> watchQueue(String challengeId) => watchList(
    _of(challengeId)
        .where('status', whereIn: ['pending_review', 'appealed'])
        .orderBy('statusDeadline'),
    _parse,
  );

  /// ID and source of every photo that was ever part of the check-in.
  Stream<List<(String, String?)>> watchMedia(
    String challengeId,
    String checkInId,
  ) => watchList(
    _firestore
        .collection('proofMedia')
        .where('challengeId', isEqualTo: challengeId)
        .where('checkInId', isEqualTo: checkInId),
    (doc) => (doc.id, doc.data()!['source'] as String?),
  );

  static CheckInDto _parse(JsonDoc doc) =>
      CheckInDto.fromJson({...doc.data()!, 'id': doc.id});

  /// 20 random characters.
  String newMediaId() => _firestore.collection('proofMedia').doc().id;
}
