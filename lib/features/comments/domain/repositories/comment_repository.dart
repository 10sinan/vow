import 'package:vow/core/result/result.dart';
import 'package:vow/features/comments/domain/entities/comment.dart';

/// The latest comments of a check-in, newest first.
typedef CommentPage = ({List<Comment> items, bool hasMore});

/// Written directly; the Security Rules decide. A write that is refused is a
/// `ConflictFailure`: the UI only offers what was allowed a moment ago (§11).
abstract interface class CommentRepository {
  /// Live. Fails with a `Failure`.
  Stream<CommentPage> watch(
    String challengeId,
    String checkInId, {
    required int limit,
  });

  Future<Result<void>> add(
    String challengeId,
    String checkInId, {
    required String authorId,
    required String text,
  });

  Future<Result<void>> delete(String id);

  Future<Result<void>> hide(String id, {required String by});
}
