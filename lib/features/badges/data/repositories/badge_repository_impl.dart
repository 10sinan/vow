import 'package:vow/core/errors/firebase_failure_mapper.dart';
import 'package:vow/features/badges/data/datasources/badge_firestore_data_source.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';
import 'package:vow/features/badges/domain/repositories/badge_repository.dart';

class BadgeRepositoryImpl implements BadgeRepository {
  const new(this._store);

  final BadgeFirestoreDataSource _store;

  @override
  Stream<List<Badge>> watchBadges() => _store
      .watchBadges()
      .map((all) => [for (final b in all) b.toDomain()])
      .handleError(_rethrow);

  @override
  Stream<List<EarnedBadge>> watchEarned(String uid) => _store
      .watchEarned(uid)
      .map((all) => [for (final b in all) b.toDomain()])
      .handleError(_rethrow);

  static Never _rethrow(Object error) {
    // ignore: only_throw_errors, the presentation layer expects a Failure
    throw mapFirebaseFailure(error);
  }
}
