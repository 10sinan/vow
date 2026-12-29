import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';

/// What the admin [me] may do to [subject], who is `null` if the account is
/// gone (BR-15, BR-16). The server has the same table in
/// functions/src/domain/moderation.ts.
List<AccountAction> accountActions(AppUser? subject, {required String me}) {
  if (subject == null ||
      subject.uid == me ||
      subject.globalRole == GlobalRole.admin) {
    return const [];
  }
  return switch (subject.status) {
    UserStatus.active => const [
      AccountAction.warn,
      AccountAction.suspend,
      AccountAction.ban,
    ],
    UserStatus.suspended => const [
      AccountAction.suspend,
      AccountAction.ban,
      AccountAction.reinstate,
    ],
    UserStatus.banned => const [AccountAction.reinstate],
  };
}

/// What may be done to the content (BR-12–BR-14).
List<ContentAction> contentActions(ReportTarget target) {
  const remove = [ContentAction.remove];
  return switch (target) {
    UserTarget(:final user) => _isClean(user) ? const [] : remove,
    CheckInTarget(:final checkIn) =>
      checkIn.status == CheckInStatus.missed ||
              (checkIn.mediaIds.isEmpty && checkIn.note == null)
          ? const []
          : remove,
    CommentTarget(:final comment) => switch (comment.status) {
      CommentStatus.visible => remove,
      CommentStatus.hidden when _belongsToCheckIn(comment) => const [
        ContentAction.restore,
      ],
      _ => const [],
    },
    GoneTarget() => const [],
  };
}

bool _isClean(AppUser user) =>
    user.photoUrl == null &&
    user.bio == null &&
    user.displayName == (user.username ?? '');

/// The ID of a check-in is used again after it was deleted (BR-12).
bool _belongsToCheckIn(ModeratedComment comment) =>
    switch (comment.checkInCreatedAt) {
      final at? => !at.isAfter(comment.createdAt),
      null => false,
    };

/// Whether a photo of [checkIn] came after the report, so that it may not show
/// what was reported (BR-09). [addedAt] also has photos that were replaced.
bool photosChangedSince(
  CheckIn checkIn,
  Map<String, DateTime> addedAt,
  DateTime reportedAt,
) => checkIn.mediaIds.any((id) => addedAt[id]?.isAfter(reportedAt) ?? false);

/// Whether Firestore can look [id] up. Whoever reports writes the target, and
/// the rules let any text through (§11).
bool canBeDocumentId(String id) =>
    id.isNotEmpty &&
    id.length <= 128 &&
    !id.contains('/') &&
    id != '.' &&
    id != '..' &&
    !(id.startsWith('__') && id.endsWith('__'));

/// Whose check-in [id] is, even if it is gone (BR-08); `null` if it is none.
String? uidOfCheckIn(String id) {
  final uid = RegExp(r'^([A-Za-z0-9]+)_(.+)_[0-9]{8}$')
      .firstMatch(id)
      ?.group(2);
  return uid != null && canBeDocumentId(uid) ? uid : null;
}
