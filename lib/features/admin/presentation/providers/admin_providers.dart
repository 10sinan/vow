import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/features/admin/data/admin_data_providers.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/admin/domain/repositories/moderation_repository.dart';
import 'package:vow/features/admin/domain/services/moderation_rules.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/providers/session_value.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';
import 'package:vow/features/profile/presentation/providers/user_providers.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

part 'admin_providers.g.dart';

/// Whether the profile says so. The token may not know yet, see [adminAccess].
@Riverpod(keepAlive: true)
bool isAdmin(Ref ref) => ref.watch(
  activeUserProvider.select((user) => user?.globalRole == GlobalRole.admin),
);

/// Done once the token says it as well (modules/admin §8.2). Every admin
/// screen waits for it: a listener that was refused does not come back.
@Riverpod(retry: noRetry)
Future<void> adminAccess(Ref ref) async {
  ref.watch(activeUidProvider);
  // ignore: only_throw_errors, the screen turns a Failure into a message
  if (!ref.watch(isAdminProvider)) throw const Failure.permission();
  valueOrThrow(await ref.watch(roleRepositoryProvider).prepareAccess());
}

/// Closes the listener as soon as the role is gone.
Stream<T> _forAdmins<T>(
  Ref ref,
  Stream<T> Function(ModerationRepository repository) watch,
) => ref.watch(isAdminProvider)
    ? watch(ref.watch(moderationRepositoryProvider))
    : const Stream.empty();

@Riverpod(retry: noRetry)
Future<int> adminCount(Ref ref, AdminCount what) async {
  final repository = ref.watch(moderationRepositoryProvider);
  final count = valueOrThrow(await repository.count(what));
  return count;
}

@Riverpod(retry: noRetry)
Stream<ReportPage> reportQueue(Ref ref, int limit) =>
    _forAdmins(ref, (r) => r.watchReports(limit: limit));

@Riverpod(retry: noRetry)
Stream<Report> adminReport(Ref ref, String id) =>
    _forAdmins(ref, (r) => r.watchReport(id));

@Riverpod(retry: noRetry)
Stream<List<Report>> openReportsOf(
  Ref ref,
  ReportTargetType type,
  String targetId,
) => _forAdmins(ref, (r) => r.watchOpenReportsOf(type, targetId));

@Riverpod(retry: noRetry)
Stream<ModeratedComment> moderatedComment(Ref ref, String id) =>
    _forAdmins(ref, (r) => r.watchComment(id));

@Riverpod(retry: noRetry)
Stream<Map<String, DateTime>> photoTimes(
  Ref ref,
  String challengeId,
  String checkInId,
) => _forAdmins(ref, (r) => r.watchPhotoTimes(challengeId, checkInId));

@Riverpod(retry: noRetry)
Stream<List<ModeratedComment>> hiddenComments(Ref ref, String uid) =>
    _forAdmins(ref, (r) => r.watchHiddenComments(uid));

@Riverpod(retry: noRetry)
Stream<List<ModerationAction>> moderationHistory(
  Ref ref,
  String uid,
  int limit,
) => _forAdmins(ref, (r) => r.watchHistory(uid, limit: limit));

/// What a report is about, as it is now (BR-08).
@riverpod
AsyncValue<ReportTarget> reportTarget(
  Ref ref,
  ReportTargetType type,
  String targetId,
) {
  // Whoever reports writes the ID, and Firestore refuses to look some up.
  if (!canBeDocumentId(targetId)) return const AsyncData(GoneTarget());
  return switch (type) {
    ReportTargetType.user =>
      ref
          .watch(userProfileProvider(targetId))
          .whenData(
            (user) => user == null ? const GoneTarget() : UserTarget(user),
          ),
    ReportTargetType.checkin => _orGone(
      ref.watch(checkInProvider(targetId)).whenData(CheckInTarget.new),
      GoneTarget(uidOfCheckIn(targetId)),
    ),
    ReportTargetType.comment => _orGone(
      ref.watch(moderatedCommentProvider(targetId)).whenData(CommentTarget.new),
      const GoneTarget(),
    ),
  };
}

AsyncValue<ReportTarget> _orGone(
  AsyncValue<ReportTarget> target,
  GoneTarget gone,
) => !target.isLoading && target.error is NotFoundFailure
    ? AsyncData(gone)
    : target;
