import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/features/badges/presentation/widgets/badge_showcase.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';
import 'package:vow/features/notifications/domain/entities/app_notification.dart';

/// Who did it, for the kinds that name somebody.
String? notificationActor(NotificationEvent event) => switch (event) {
  FriendRequestEvent(:final actorId) ||
  FriendAcceptedEvent(:final actorId) ||
  ChallengeInviteEvent(:final actorId) ||
  ModeratorInviteEvent(:final actorId) ||
  CommentEvent(:final actorId) => actorId,
  ChallengeStartedEvent() ||
  ChallengeEndedEvent() ||
  ChallengeCancelledEvent() ||
  TermsChangedEvent() ||
  ReviewPendingEvent() ||
  CheckInDecidedEvent() ||
  PenaltyCreatedEvent() ||
  PenaltyWaivedEvent() ||
  BadgeAwardedEvent() ||
  WarningEvent() ||
  ReportReviewedEvent() => null,
};

/// The text in the language of the app (modules/notifications BR-08, BR-11).
/// [actor] is the name that belongs to [notificationActor].
String notificationText(
  AppLocalizations l10n,
  ChallengeFormat format,
  NotificationEvent event, {
  String actor = '',
}) => switch (event) {
  FriendRequestEvent() => l10n.notificationFriendRequest(actor),
  FriendAcceptedEvent() => l10n.notificationFriendAccepted(actor),
  ChallengeInviteEvent(:final title) => l10n.notificationChallengeInvite(
    actor,
    title,
  ),
  ModeratorInviteEvent(:final title) => l10n.notificationModeratorInvite(
    actor,
    title,
  ),
  ChallengeStartedEvent(:final title) => l10n.notificationStarted(title),
  ChallengeEndedEvent(:final title) => l10n.notificationEnded(title),
  ChallengeCancelledEvent(:final title, :final reason) => switch (reason) {
    CancelReason.moderatorMissing => l10n.notificationCancelledModerator(title),
    CancelReason.notEnoughPlayers => l10n.notificationCancelledPlayers(title),
    CancelReason.ownerDeleted => l10n.notificationCancelledOwner(title),
    CancelReason.moderation => l10n.notificationCancelledModeration(title),
    null => l10n.notificationCancelled(title),
  },
  TermsChangedEvent(:final title) => l10n.notificationTermsChanged(title),
  ReviewPendingEvent(:final title, :final count) =>
    l10n.notificationReviewPending(title, count),
  CheckInDecidedEvent(:final day, :final decision) => _decision(
    l10n,
    decision,
    format.shortDay(day),
  ),
  PenaltyCreatedEvent(
    :final title,
    :final day,
    :final points,
    :final hasTask,
  ) =>
    l10n.notificationPenalty(
      title,
      format.shortDay(day),
      points == 0
          ? l10n.notificationPenaltyTask
          : hasTask
          ? l10n.notificationPenaltyBoth(points)
          : l10n.notificationPenaltyPoints(points),
    ),
  PenaltyWaivedEvent(:final title, :final day) =>
    l10n.notificationPenaltyWaived(title, format.shortDay(day)),
  CommentEvent() => l10n.notificationComment(actor),
  BadgeAwardedEvent(:final name) => l10n.notificationBadge(
    name.of(l10n.localeName),
  ),
  WarningEvent(:final reason) => l10n.notificationWarning(reason),
  ReportReviewedEvent() => l10n.notificationReportReviewed,
};

String _decision(AppLocalizations l10n, ReviewDecision decision, String day) =>
    switch (decision) {
      ReviewDecision.approve => l10n.notificationApproved(day),
      ReviewDecision.autoApprove => l10n.notificationAutoApproved(day),
      ReviewDecision.appealApprove => l10n.notificationAppealApproved(day),
      ReviewDecision.reject => l10n.notificationRejected(day),
      ReviewDecision.autoReject => l10n.notificationAutoRejected(day),
      ReviewDecision.appealReject => l10n.notificationAppealRejected(day),
      ReviewDecision.requestMoreProof => l10n.notificationMoreProof(day),
      ReviewDecision.remove => l10n.notificationRemoved(day),
      // Not a decision on the check-in; the server reports none for it.
      ReviewDecision.appeal => l10n.decisionAppeal,
    };

/// The challenge, for texts that do not name it.
String? notificationContext(NotificationEvent event) => switch (event) {
  CheckInDecidedEvent(:final title) || CommentEvent(:final title) => title,
  _ => null,
};

IconData notificationIcon(NotificationEvent event) => switch (event) {
  FriendRequestEvent() => Icons.person_add_rounded,
  FriendAcceptedEvent() => Icons.how_to_reg_rounded,
  ChallengeInviteEvent() => Icons.mail_rounded,
  ModeratorInviteEvent() => Icons.gavel_rounded,
  ChallengeStartedEvent() => Icons.flag_rounded,
  ChallengeEndedEvent() => Icons.emoji_events_rounded,
  ChallengeCancelledEvent() => Icons.event_busy_rounded,
  TermsChangedEvent() => Icons.edit_note_rounded,
  ReviewPendingEvent() => Icons.rate_review_rounded,
  CheckInDecidedEvent(:final decision) => switch (decision) {
    ReviewDecision.approve ||
    ReviewDecision.autoApprove ||
    ReviewDecision.appealApprove => Icons.check_circle_rounded,
    ReviewDecision.reject ||
    ReviewDecision.autoReject ||
    ReviewDecision.appealReject ||
    ReviewDecision.remove => Icons.cancel_rounded,
    ReviewDecision.requestMoreProof => Icons.add_a_photo_rounded,
    ReviewDecision.appeal => Icons.balance_rounded,
  },
  PenaltyCreatedEvent() => Icons.warning_amber_rounded,
  PenaltyWaivedEvent() => Icons.volunteer_activism_rounded,
  CommentEvent() => Icons.chat_bubble_rounded,
  BadgeAwardedEvent(:final icon) => badgeIcon(icon),
  WarningEvent() => Icons.report_rounded,
  ReportReviewedEvent() => Icons.fact_check_rounded,
};

/// How long ago something was; a date after a week. The clocks of the phone
/// and the server may differ, so what seems to come from the future is new.
String timeAgo(
  AppLocalizations l10n,
  ChallengeFormat format,
  DateTime at, {
  required DateTime now,
  required String timezone,
}) {
  final past = now.difference(at);
  if (past.inMinutes < 1) return l10n.timeJustNow;
  if (past.inHours < 1) return l10n.timeMinutesAgo(past.inMinutes);
  if (past.inDays < 1) return l10n.timeHoursAgo(past.inHours);
  if (past.inDays < 7) return l10n.timeDaysAgo(past.inDays);
  return format.day(CalendarDay.at(at, timezone));
}
