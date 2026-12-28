import 'dart:async';

import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';
import 'package:vow/features/badges/domain/repositories/badge_repository.dart';
import 'package:vow/features/comments/domain/entities/comment.dart';
import 'package:vow/features/comments/domain/repositories/comment_repository.dart';

import 'fake_challenges.dart';

/// In-memory [CommentRepository]; every check-in has the same comments.
class FakeCommentRepository implements CommentRepository {
  /// All of them, newest first.
  final all = FakeLive<List<Comment>>(const []);

  /// The limits asked for, once per listener.
  final limits = <int>[];

  final calls = <String>[];

  /// The outcome of the next writes; success once used up.
  final failures = <Failure?>[];
  Completer<void>? pending;

  @override
  Stream<CommentPage> watch(
    String challengeId,
    String checkInId, {
    required int limit,
  }) {
    limits.add(limit);
    return all.watch().map(
      (found) =>
          (items: found.take(limit).toList(), hasMore: found.length > limit),
    );
  }

  Future<Result<void>> _do(String call) async {
    calls.add(call);
    await pending?.future;
    final failure = failures.isEmpty ? null : failures.removeAt(0);
    return failure == null ? const Success(null) : Err(failure);
  }

  @override
  Future<Result<void>> add(
    String challengeId,
    String checkInId, {
    required String authorId,
    required String text,
  }) => _do('add $checkInId $authorId $text');

  @override
  Future<Result<void>> delete(String id) => _do('delete $id');

  @override
  Future<Result<void>> hide(String id, {required String by}) =>
      _do('hide $id $by');
}

/// In-memory [BadgeRepository] without any badges.
class FakeBadgeRepository implements BadgeRepository {
  final definitions = FakeLive<List<Badge>>(const []);
  final _earned = <String, FakeLive<List<EarnedBadge>>>{};

  FakeLive<List<EarnedBadge>> earned(String uid) =>
      _earned[uid] ??= FakeLive(const []);

  @override
  Stream<List<Badge>> watchBadges() => definitions.watch();

  @override
  Stream<List<EarnedBadge>> watchEarned(String uid) => earned(uid).watch();
}
