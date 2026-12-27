import 'package:vow/core/errors/firebase_failure_mapper.dart';
import 'package:vow/features/profile/data/datasources/streak_firestore_data_source.dart';
import 'package:vow/features/profile/domain/entities/global_streak.dart';
import 'package:vow/features/profile/domain/repositories/streak_repository.dart';

class StreakRepositoryImpl implements StreakRepository {
  const new(this._store);

  final StreakFirestoreDataSource _store;

  @override
  Stream<GlobalStreak> watchGlobal(String uid) => _store
      .watchGlobal(uid)
      .map(
        (found) => found.firstOrNull ?? (current: 0, longest: 0, lastDay: null),
      )
      // ignore: only_throw_errors, the presentation layer expects a Failure
      .handleError((Object e) => throw mapFirebaseFailure(e));
}
