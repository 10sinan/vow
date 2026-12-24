import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/firebase_failure_mapper.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/friends/data/datasources/friendship_firestore_data_source.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/domain/entities/friendship.dart';
import 'package:vow/features/friends/domain/repositories/friendship_repository.dart';

class FriendshipRepositoryImpl implements FriendshipRepository {
  const new(this._source);

  final FriendshipFirestoreDataSource _source;

  @override
  Stream<List<Friendship>> watchAll(String uid) => _source
      .watchAll(uid)
      .map((records) => [for (final r in records) r.toDomain()])
      // ignore: only_throw_errors, the UI expects a Failure
      .handleError((Object e) => throw mapFirebaseFailure(e));

  @override
  Future<Result<void>> perform(
    FriendAction action, {
    required String me,
    required String other,
  }) async {
    try {
      await _source.perform(action, me, other);
      return const Success(null);
    } on FriendshipConflict {
      return const Err(Failure.conflict());
    } on Object catch (e) {
      final failure = mapFirebaseFailure(e);
      // The record was checked first, so a denial means that it changed in
      // between (or that the other account is gone).
      return Err(
        failure is PermissionFailure
            ? Failure.conflict(message: failure.message)
            : failure,
      );
    }
  }
}
