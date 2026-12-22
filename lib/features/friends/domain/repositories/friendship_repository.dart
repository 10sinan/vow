import 'package:vow/core/result/result.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/domain/entities/friendship.dart';

/// `friendships` access (modules/profile-friends §8.1).
abstract interface class FriendshipRepository {
  /// Every record [uid] is part of, whatever its status.
  Stream<List<Friendship>> watchAll(String uid);

  /// Carries out [action] towards [other]. Fails with `Failure.conflict` when
  /// the record has changed so that the action no longer applies (BR-09), and
  /// with `Failure.network` instead of queueing while offline (BR-08).
  Future<Result<void>> perform(
    FriendAction action, {
    required String me,
    required String other,
  });
}
