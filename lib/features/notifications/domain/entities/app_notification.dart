import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';

part 'app_notification.freezed.dart';

/// The `type` of a notification as it is stored (modules/notifications BR-11).
enum NotificationType {
  friendRequest('friend_request'),
  friendAccepted('friend_accepted'),
  challengeInvite('challenge_invite'),
  moderatorInvite('moderator_invite'),
  challengeStarted('challenge_started'),
  challengeEnded('challenge_ended'),
  challengeCancelled('challenge_cancelled'),
  termsChanged('terms_changed'),
  reviewPending('review_pending'),
  checkInApproved('checkin_approved'),
  checkInRejected('checkin_rejected'),
  moreProofRequested('more_proof_requested'),
  penaltyCreated('penalty_created'),
  penaltyWaived('penalty_waived'),
  comment('comment'),
  badgeAwarded('badge_awarded'),
  warning('warning'),
  reportReviewed('report_reviewed');

  new(this.wire);

  final String wire;

  /// `null` for a type that only a newer version knows (BR-21).
  static NotificationType? parse(String? wire) =>
      values.where((t) => t.wire == wire).firstOrNull;
}

/// `notifications/{id}` of the signed-in user (docs/04 §3.15).
@freezed
abstract class AppNotification with _$AppNotification {
  const factory({
    required String id,
    required NotificationType type,
    required NotificationEvent event,
    required bool isRead,

    /// Changes when the notification is renewed (BR-01), so it also tells
    /// which state of it somebody saw.
    required DateTime createdAt,
  }) = _AppNotification;
}

/// What happened. There is no text in it: the app writes that in the language
/// it is set to (BR-08). Only the reason of a warning comes from an admin.
@freezed
sealed class NotificationEvent with _$NotificationEvent {
  const factory friendRequest({required String actorId}) = FriendRequestEvent;
  const factory friendAccepted({required String actorId}) = FriendAcceptedEvent;

  const factory challengeInvite({
    required String actorId,
    required String challengeId,
    required String title,
  }) = ChallengeInviteEvent;
  const factory moderatorInvite({
    required String actorId,
    required String challengeId,
    required String title,
  }) = ModeratorInviteEvent;

  const factory challengeStarted({
    required String challengeId,
    required String title,
  }) = ChallengeStartedEvent;
  const factory challengeEnded({
    required String challengeId,
    required String title,
  }) = ChallengeEndedEvent;
  const factory challengeCancelled({
    required String challengeId,
    required String title,

    /// `null` if the owner did it.
    CancelReason? reason,
  }) = ChallengeCancelledEvent;
  const factory termsChanged({
    required String challengeId,
    required String title,
  }) = TermsChangedEvent;

  /// [count] check-ins are waiting for the moderator (BR-14).
  const factory reviewPending({
    required String challengeId,
    required String title,
    required int count,
  }) = ReviewPendingEvent;

  /// The last [decision] on the check-in of [day] (BR-15).
  const factory checkInDecided({
    required String checkInId,
    required String title,
    required CalendarDay day,
    required ReviewDecision decision,
  }) = CheckInDecidedEvent;

  const factory penaltyCreated({
    required String challengeId,
    required String title,
    required CalendarDay day,
    required int points,
    required bool hasTask,
  }) = PenaltyCreatedEvent;
  const factory penaltyWaived({
    required String challengeId,
    required String title,
    required CalendarDay day,
  }) = PenaltyWaivedEvent;

  const factory comment({
    required String actorId,
    required String checkInId,
    required String title,
  }) = CommentEvent;

  const factory badgeAwarded({
    required LocalizedText name,
    required String icon,
  }) = BadgeAwardedEvent;

  /// By an admin, who is not named (BR-22).
  const factory warning({required String reason}) = WarningEvent;

  /// Something the user reported was looked at; not what came of it (BR-22).
  const factory reportReviewed() = ReportReviewedEvent;
}
