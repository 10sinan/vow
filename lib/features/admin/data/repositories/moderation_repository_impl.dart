import 'package:vow/core/errors/callable_failure_mapper.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/admin/data/datasources/admin_functions_data_source.dart';
import 'package:vow/features/admin/data/datasources/moderation_firestore_data_source.dart';
import 'package:vow/features/admin/data/models/moderation_dtos.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/admin/domain/repositories/moderation_repository.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

class ModerationRepositoryImpl implements ModerationRepository {
  const new(this._store, this._functions);

  final ModerationFirestoreDataSource _store;
  final AdminFunctionsDataSource _functions;

  @override
  Future<Result<int>> count(AdminCount what) => tryModeration(
    () => switch (what) {
      AdminCount.openReports => _store.count('reports', 'open'),
      AdminCount.suspendedUsers => _store.count('users', 'suspended'),
      AdminCount.bannedUsers => _store.count('users', 'banned'),
      AdminCount.activeChallenges => _store.count('challenges', 'active'),
    },
  );

  @override
  Stream<ReportPage> watchReports({required int limit}) => _store
      // One more tells whether there are further ones.
      .watchOpenReports(limit + 1)
      .map(
        (found) => (
          items: [for (final r in found.take(limit)) r.toDomain()],
          hasMore: found.length > limit,
        ),
      )
      .handleError(rethrowModeration);

  @override
  Stream<Report> watchReport(String id) => _store
      .watchReport(id)
      .map((r) => r.toDomain())
      .handleError(rethrowModeration);

  @override
  Stream<List<Report>> watchOpenReportsOf(
    ReportTargetType type,
    String targetId,
  ) => _store
      .watchOpenReportsOf(type.name, targetId)
      .map((found) => [for (final r in found) r.toDomain()])
      .handleError(rethrowModeration);

  @override
  Stream<ModeratedComment> watchComment(String id) => _store
      .watchComment(id)
      .asyncMap(_withCheckIn)
      .handleError(rethrowModeration);

  @override
  Stream<List<ModeratedComment>> watchHiddenComments(String uid) => _store
      .watchHiddenComments(uid)
      .asyncMap((found) => Future.wait(found.map(_withCheckIn)))
      .map((all) => all..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
      .handleError(rethrowModeration);

  Future<ModeratedComment> _withCheckIn(ModeratedCommentDto dto) async {
    final comment = dto.toDomain();
    if (comment.status != CommentStatus.hidden) return comment;
    return comment.copyWith(
      checkInCreatedAt: await _store.checkInCreatedAt(dto.checkInId),
    );
  }

  @override
  Stream<Map<String, DateTime>> watchPhotoTimes(
    String challengeId,
    String checkInId,
  ) => _store
      .watchPhotoTimes(challengeId, checkInId)
      .handleError(rethrowModeration);

  @override
  Stream<List<ModerationAction>> watchHistory(
    String uid, {
    required int limit,
  }) => _store
      .watchHistory(uid, limit)
      .map((found) => [for (final a in found) a.toDomain()])
      .handleError(rethrowModeration);

  @override
  String newActionId() => _store.newActionId();

  @override
  Future<Result<void>> moderate(ModerationRequest request) {
    final decision = request.decision;
    return tryModeration(
      () => _functions.call('moderate', {
        'actionId': request.actionId,
        'targetType': request.targetType.name,
        'targetId': request.targetId,
        'content': decision.content.name,
        'account': decision.account.wire,
        'days': decision.account == AccountAction.suspend
            ? decision.length.days
            : null,
        'reason': decision.doesNothing ? null : decision.reason.trim(),
        'revision': request.revision,
        'reportsUntil': request.reportsUntil?.millisecondsSinceEpoch,
      }),
    );
  }
}

Never rethrowModeration(Object error) {
  // ignore: only_throw_errors, the presentation layer expects a Failure
  throw mapModerationFailure(error);
}

Future<Result<T>> tryModeration<T>(Future<T> Function() run) async {
  try {
    return Success(await run());
  } on Object catch (e) {
    return Err(mapModerationFailure(e));
  }
}
