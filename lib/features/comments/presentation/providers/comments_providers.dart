import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/presentation/providers/action_state.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/providers/session_value.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/comments/data/comments_data_providers.dart';
import 'package:vow/features/comments/domain/entities/comment.dart';
import 'package:vow/features/comments/domain/repositories/comment_repository.dart';

part 'comments_providers.g.dart';

@Riverpod(retry: noRetry)
Stream<CommentPage> commentsOf(
  Ref ref,
  String uid,
  String challengeId,
  String checkInId,
  int limit,
) => ref
    .watch(commentRepositoryProvider)
    .watch(challengeId, checkInId, limit: limit);

/// The latest [limit] comments below a check-in, live. All of them, so that
/// one that is taken away disappears wherever it was.
@riverpod
AsyncValue<CommentPage> comments(
  Ref ref,
  String challengeId,
  String checkInId,
  int limit,
) => forSession(
  ref,
  (uid) => ref.watch(commentsOfProvider(uid, challengeId, checkInId, limit)),
);

/// Sends a comment. Returns the outcome, or `null` if it was ignored because
/// another one is on its way or nobody is signed in.
@riverpod
class CommentSender extends _$CommentSender {
  @override
  AsyncValue<void> build(String checkInId) => const AsyncData(null);

  Future<Result<void>?> send(CheckIn checkIn, String text) async {
    final uid = ref.read(activeUidProvider);
    if (state.isLoading || uid == null) return null;
    final analytics = ref.read(analyticsProvider);
    // The screen may be left meanwhile.
    final link = ref.keepAlive();
    state = const AsyncLoading();
    final result = await ref
        .read(commentRepositoryProvider)
        .add(checkIn.challengeId, checkIn.id, authorId: uid, text: text);
    if (ref.mounted) state = asyncFromResult(result);
    link.close();
    if (result.isSuccess) await analytics.log('comment_added');
    return result;
  }
}

/// Takes comments of one check-in away, one at a time.
@riverpod
class CommentRemover extends _$CommentRemover {
  @override
  AsyncValue<void> build(String checkInId) => const AsyncData(null);

  Future<Result<void>?> delete(Comment comment) =>
      _run('delete', (repository, _) => repository.delete(comment.id));

  Future<Result<void>?> hide(Comment comment) =>
      _run('hide', (repository, me) => repository.hide(comment.id, by: me));

  Future<Result<void>?> _run(
    String action,
    Future<Result<void>> Function(CommentRepository repository, String me) run,
  ) async {
    final uid = ref.read(activeUidProvider);
    if (state.isLoading || uid == null) return null;
    final analytics = ref.read(analyticsProvider);
    final link = ref.keepAlive();
    state = const AsyncLoading();
    final result = await run(ref.read(commentRepositoryProvider), uid);
    if (ref.mounted) state = asyncFromResult(result);
    link.close();
    if (result.isSuccess) {
      await analytics.log('comment_removed', {'action': action});
    }
    return result;
  }
}
