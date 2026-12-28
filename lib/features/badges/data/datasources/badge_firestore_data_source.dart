import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/firebase/confirmed_query.dart';
import 'package:vow/features/badges/data/models/badge_dto.dart';
import 'package:vow/features/badges/data/models/user_badge_dto.dart';

class BadgeFirestoreDataSource {
  const new(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<List<BadgeDto>> watchBadges() => watchList(
    _firestore.collection('badges').where('isActive', isEqualTo: true),
    (doc) => BadgeDto.fromJson({...doc.data()!, 'id': doc.id}),
  );

  Stream<List<UserBadgeDto>> watchEarned(String uid) => watchList(
    _firestore.collection('userBadges').where('userId', isEqualTo: uid),
    (doc) => UserBadgeDto.fromJson(doc.data()!),
  );
}
