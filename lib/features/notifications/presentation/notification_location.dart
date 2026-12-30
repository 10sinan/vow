import 'package:vow/app/router/app_routes.dart';
import 'package:vow/features/notifications/domain/entities/app_notification.dart';

/// The screen a notification leads to (modules/notifications BR-11); `null` if
/// everything there is to know is in the text (BR-22). Not
/// stored, so old notifications survive a change of the routes (D11).
///
/// No default: a new kind has to be thought of here.
String? notificationLocation(NotificationEvent event) => switch (event) {
  FriendRequestEvent(:final actorId) ||
  FriendAcceptedEvent(:final actorId) => AppRoutes.user(actorId),
  ChallengeInviteEvent(:final challengeId) ||
  ModeratorInviteEvent(:final challengeId) => AppRoutes.invite(challengeId),
  ChallengeStartedEvent(:final challengeId) ||
  ChallengeCancelledEvent(:final challengeId) ||
  TermsChangedEvent(:final challengeId) => AppRoutes.challenge(challengeId),
  ChallengeEndedEvent(:final challengeId) => AppRoutes.leaderboard(challengeId),
  ReviewPendingEvent(:final challengeId) => AppRoutes.reviewQueue(challengeId),
  CheckInDecidedEvent(:final checkInId) ||
  CommentEvent(:final checkInId) => AppRoutes.checkIn(checkInId),
  PenaltyCreatedEvent(:final challengeId) ||
  PenaltyWaivedEvent(:final challengeId) => AppRoutes.penalties(challengeId),
  BadgeAwardedEvent() => AppRoutes.profile,
  WarningEvent() || ReportReviewedEvent() => null,
};
