import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/comments/domain/entities/comment.dart';

/// What somebody can do with a comment (modules/badges-comments §6.3).
enum CommentAction { delete, hide, report }

/// Whether [me] can write below the check-ins of [challenge] (BR-01, BR-02).
bool canComment(Challenge challenge, {required String me}) =>
    challenge.memberIds.contains(me) && takesFeedback(challenge);

/// Open in every status of the challenge. The Security Rules say the same; the
/// UI takes its menu from here.
Set<CommentAction> commentActions(
  Comment comment,
  Challenge challenge, {
  required String me,
}) {
  if (comment.authorId == me) return const {CommentAction.delete};
  return {
    if (isModerating(challenge, me)) CommentAction.hide,
    if (challenge.memberIds.contains(me)) CommentAction.report,
  };
}
