import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/firebase/confirmed_query.dart';
import 'package:vow/features/penalties/data/models/penalty_dto.dart';

class PenaltyFirestoreDataSource {
  const new(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<PenaltyDto> watchById(String id) =>
      watchOne(_firestore.collection('penalties').doc(id), _parse);

  /// The query names the challenge: that is what lets the rules accept it.
  Stream<List<PenaltyDto>> watch(String challengeId) => watchList(
    _firestore
        .collection('penalties')
        .where('challengeId', isEqualTo: challengeId),
    _parse,
  );

  static PenaltyDto _parse(JsonDoc doc) =>
      PenaltyDto.fromJson({...doc.data()!, 'id': doc.id});
}
