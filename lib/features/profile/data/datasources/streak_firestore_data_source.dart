import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/firebase/confirmed_query.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/profile/domain/entities/global_streak.dart';

class StreakFirestoreDataSource {
  const new(this._firestore);

  final FirebaseFirestore _firestore;

  /// A query, not the document: the rules refuse to read one that does not
  /// exist, and there is none before the first approval.
  Stream<List<GlobalStreak>> watchGlobal(String uid) => watchList(
    _firestore
        .collection('streaks')
        .where('userId', isEqualTo: uid)
        .where('scope', isEqualTo: 'global'),
    (doc) {
      final data = doc.data()!;
      return (
        current: data['current'] as int? ?? 0,
        longest: data['longest'] as int? ?? 0,
        lastDay: CalendarDay.tryParse(data['lastDayKey'] as String? ?? ''),
      );
    },
  );
}
