import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/core/firebase/timestamp_converter.dart';
import 'package:vow/features/badges/data/models/badge_dto.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';
import 'package:vow/features/notifications/domain/entities/app_notification.dart';

part 'notification_dto.freezed.dart';
part 'notification_dto.g.dart';

/// Firestore shape of `notifications/{id}` (docs/04 §3.15).
@freezed
abstract class NotificationDto with _$NotificationDto {
  const factory({
    required String id,
    required String type,
    String? actorId,
    String? challengeId,
    String? checkInId,
    @Default(NotificationParamsDto()) NotificationParamsDto params,
    @Default(false) bool isRead,
    @TimestampConverter() DateTime? createdAt,
  }) = _NotificationDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) =>
      _$NotificationDtoFromJson(json);

  /// `null` for a type of a newer version. Its other fields may look different,
  /// too, so they are not even read (BR-21).
  static NotificationDto? tryParse(Map<String, dynamic> json) =>
      switch (json['type']) {
        final String type when NotificationType.parse(type) != null =>
          NotificationDto.fromJson(json),
        _ => null,
      };

  /// `null` if something is missing that the text or the target needs.
  AppNotification? toDomain() {
    final type = NotificationType.parse(this.type);
    final (event, at) = (type == null ? null : _eventOf(type), createdAt);
    if (type == null || event == null || at == null) return null;
    return AppNotification(
      id: id,
      type: type,
      event: event,
      isRead: isRead,
      createdAt: at,
    );
  }

  NotificationEvent? _eventOf(NotificationType type) {
    final (actor, challenge, checkIn) = (actorId, challengeId, checkInId);
    final title = params.challengeTitle;
    final day = CalendarDay.tryParse(params.dayKey ?? '');
    return switch (type) {
      NotificationType.friendRequest =>
        actor == null ? null : NotificationEvent.friendRequest(actorId: actor),
      NotificationType.friendAccepted =>
        actor == null ? null : NotificationEvent.friendAccepted(actorId: actor),
      NotificationType.challengeInvite =>
        actor == null || challenge == null || title == null
            ? null
            : NotificationEvent.challengeInvite(
                actorId: actor,
                challengeId: challenge,
                title: title,
              ),
      NotificationType.moderatorInvite =>
        actor == null || challenge == null || title == null
            ? null
            : NotificationEvent.moderatorInvite(
                actorId: actor,
                challengeId: challenge,
                title: title,
              ),
      NotificationType.challengeStarted =>
        challenge == null || title == null
            ? null
            : NotificationEvent.challengeStarted(
                challengeId: challenge,
                title: title,
              ),
      NotificationType.challengeEnded =>
        challenge == null || title == null
            ? null
            : NotificationEvent.challengeEnded(
                challengeId: challenge,
                title: title,
              ),
      NotificationType.challengeCancelled =>
        challenge == null || title == null
            ? null
            : NotificationEvent.challengeCancelled(
                challengeId: challenge,
                title: title,
                reason: CancelReason.parse(params.cancelReason),
              ),
      NotificationType.termsChanged =>
        challenge == null || title == null
            ? null
            : NotificationEvent.termsChanged(
                challengeId: challenge,
                title: title,
              ),
      NotificationType.reviewPending => switch (params.count) {
        final count? when challenge != null && title != null =>
          NotificationEvent.reviewPending(
            challengeId: challenge,
            title: title,
            count: count,
          ),
        _ => null,
      },
      NotificationType.checkInApproved ||
      NotificationType.checkInRejected ||
      NotificationType.moreProofRequested => switch (ReviewDecision.parse(
        params.decision,
      )) {
        final decision?
            when decision != ReviewDecision.appeal &&
                checkIn != null &&
                title != null &&
                day != null =>
          NotificationEvent.checkInDecided(
            checkInId: checkIn,
            title: title,
            day: day,
            decision: decision,
          ),
        _ => null,
      },
      NotificationType.penaltyCreated => switch (params.points) {
        final points? when challenge != null && title != null && day != null =>
          NotificationEvent.penaltyCreated(
            challengeId: challenge,
            title: title,
            day: day,
            points: points,
            hasTask: params.hasTask ?? false,
          ),
        _ => null,
      },
      NotificationType.penaltyWaived =>
        challenge == null || title == null || day == null
            ? null
            : NotificationEvent.penaltyWaived(
                challengeId: challenge,
                title: title,
                day: day,
              ),
      NotificationType.comment =>
        actor == null || checkIn == null || title == null
            ? null
            : NotificationEvent.comment(
                actorId: actor,
                checkInId: checkIn,
                title: title,
              ),
      NotificationType.badgeAwarded => switch (params.badgeName) {
        final name? => NotificationEvent.badgeAwarded(
          name: name.toDomain(),
          icon: params.icon ?? '',
        ),
        null => null,
      },
      NotificationType.warning => switch (params.reason) {
        final reason? => NotificationEvent.warning(reason: reason),
        null => null,
      },
      NotificationType.reportReviewed =>
        const NotificationEvent.reportReviewed(),
    };
  }
}

/// The variables of the text; which ones there are depends on the type
/// (modules/notifications §5).
@freezed
abstract class NotificationParamsDto with _$NotificationParamsDto {
  const factory({
    String? challengeTitle,
    String? cancelReason,
    int? count,
    String? dayKey,
    String? decision,
    int? points,
    bool? hasTask,
    LocalizedTextDto? badgeName,
    String? icon,
    String? reason,
  }) = _NotificationParamsDto;

  factory fromJson(Map<String, dynamic> json) =>
      _$NotificationParamsDtoFromJson(json);
}
