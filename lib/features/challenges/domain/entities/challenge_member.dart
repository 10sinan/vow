import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/challenges/domain/entities/challenge_category.dart';
import 'package:vow/features/challenges/domain/value_objects/challenge_schedule.dart';

part 'challenge_member.freezed.dart';

enum ChallengeRole {
  player,
  moderator;

  static ChallengeRole parse(String? value) =>
      value == 'moderator' ? moderator : player;
}

enum ParticipantStatus {
  active,
  left,
  removed;

  /// Unknown values allow nothing.
  static ParticipantStatus parse(String? value) => switch (value) {
    'active' => active,
    'left' => left,
    _ => removed,
  };
}

/// Name and photo as copied into a record. Without a username the account has
/// been deleted (BR-20).
@freezed
abstract class PersonSnapshot with _$PersonSnapshot {
  const factory({
    String? username,
    @Default('') String displayName,
    String? photoUrl,
  }) = _PersonSnapshot;

  const new _();

  bool get isDeleted => username == null;
}

/// `challengeParticipants/{challengeId}_{userId}`.
@freezed
abstract class ChallengeParticipant with _$ChallengeParticipant {
  const factory({
    required String userId,
    required ChallengeRole role,
    required ParticipantStatus status,
    @Default(PersonSnapshot()) PersonSnapshot person,
    @Default(1) int acceptedTermsVersion,
    DateTime? joinedAt,

    /// Computed by the server only (modules/leaderboard-penalties BR-01).
    @Default(0) int score,

    /// Days, or weeks in a weekly challenge.
    @Default(0) int currentStreak,
    @Default(0) int longestStreak,
    @Default(0) int approvedCount,
    @Default(0) int rejectedCount,
    @Default(0) int missedCount,
    @Default(0) int penaltyCount,

    /// Only once the challenge is completed.
    int? rank,
  }) = _ChallengeParticipant;

  const new _();

  bool get isActive => status == ParticipantStatus.active;
  bool get isPlaying => isActive && role == ChallengeRole.player;
}

enum InviteStatus {
  pending,
  accepted,
  declined,
  expired;

  static InviteStatus parse(String? value) =>
      values.asNameMap()[value] ?? expired;
}

/// `challengeInvites/{challengeId}_{inviteeId}`.
@freezed
abstract class ChallengeInvite with _$ChallengeInvite {
  const factory({
    required String challengeId,
    required String inviterId,
    required String inviteeId,
    required ChallengeRole role,
    required InviteStatus status,
    required String title,
    required DateTime startDate,
    required DateTime endDate,
    required String timezone,
    @Default(CategorySnapshot()) CategorySnapshot category,
    @Default(1) int sendCount,

    /// Roles this person said no to; they stay refused (BR-11).
    @Default(<ChallengeRole>[]) List<ChallengeRole> declinedRoles,
  }) = _ChallengeInvite;

  const new _();

  /// At most this often in total (BR-11).
  static const maxSends = 3;

  bool get isPending => status == InviteStatus.pending;

  ChallengeSchedule get schedule =>
      ChallengeSchedule.fromInstants(startDate, endDate, timezone);
}
