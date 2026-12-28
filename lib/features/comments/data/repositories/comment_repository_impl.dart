import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/firebase_failure_mapper.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/comments/data/datasources/comment_firestore_data_source.dart';
import 'package:vow/features/comments/domain/entities/comment.dart';
import 'package:vow/features/comments/domain/repositories/comment_repository.dart';

class CommentRepositoryImpl implements CommentRepository {
  const new(this._store);

  final CommentFirestoreDataSource _store;

  @override
  Stream<CommentPage> watch(
    String challengeId,
    String checkInId, {
    required int limit,
  }) => _store
      // One more tells whether there are older ones.
      .watch(challengeId, checkInId, limit + 1)
      .map(
        (found) => (
          items: [for (final c in found.take(limit)) c.toDomain()],
          hasMore: found.length > limit,
        ),
      )
      // ignore: only_throw_errors, the presentation layer expects a Failure
      .handleError((Object e) => throw mapFirebaseFailure(e));

  @override
  Future<Result<void>> add(
    String challengeId,
    String checkInId, {
    required String authorId,
    required String text,
  }) => _write(
    () => _store.add(
      challengeId,
      checkInId,
      authorId,
      CommentText.normalize(text),
    ),
  );

  @override
  Future<Result<void>> delete(String id) =>
      _write(() => _store.remove(id, {'status': 'deleted'}));

  @override
  Future<Result<void>> hide(String id, {required String by}) =>
      _write(() => _store.remove(id, {'status': 'hidden', 'hiddenBy': by}));

  Future<Result<void>> _write(Future<void> Function() run) async {
    try {
      await run();
      return const Success(null);
    } on Object catch (e) {
      return Err(switch (mapFirebaseFailure(e)) {
        PermissionFailure(:final message) => Failure.conflict(message: message),
        final failure => failure,
      });
    }
  }
}
