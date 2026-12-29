import 'package:vow/core/result/result.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

/// The queue, the oldest first (BR-05).
typedef ReportPage = ({List<Report> items, bool hasMore});

/// The numbers on the panel (S23).
enum AdminCount { openReports, suspendedUsers, bannedUsers, activeChallenges }

/// Reports and what was decided about them. Reads go to Firestore, decisions
/// through the `moderate` Function. Streams are live and fail with a `Failure`.
abstract interface class ModerationRepository {
  Future<Result<int>> count(AdminCount what);

  Stream<ReportPage> watchReports({required int limit});

  Stream<Report> watchReport(String id);

  /// Every open report about the same thing, in no particular order.
  Stream<List<Report>> watchOpenReportsOf(
    ReportTargetType type,
    String targetId,
  );

  /// Also a hidden or deleted one. Fails with a `NotFoundFailure` if there is
  /// none.
  Stream<ModeratedComment> watchComment(String id);

  /// When each photo of the check-in was added, also those replaced since.
  Stream<Map<String, DateTime>> watchPhotoTimes(
    String challengeId,
    String checkInId,
  );

  /// Comments of [uid] that somebody hid, newest first (BR-12).
  Stream<List<ModeratedComment>> watchHiddenComments(String uid);

  /// What was done to [uid], newest first.
  Stream<List<ModerationAction>> watchHistory(String uid, {required int limit});

  /// Names the next call; see [ModerationRequest.actionId].
  String newActionId();

  Future<Result<void>> moderate(ModerationRequest request);
}
