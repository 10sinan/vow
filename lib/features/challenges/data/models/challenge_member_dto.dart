import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/core/firebase/timestamp_converter.dart';
import 'package:vow/features/challenges/data/models/challenge_dto.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';

part 'challenge_member_dto.freezed.dart';
part 'challenge_member_dto.g.dart';

PersonSnapshot personFrom(Json map) => PersonSnapshot(
  username: map['username'] as String?,
  displayName: map['displayName'] as String? ?? '',
  photoUrl: map['photoUrl'] as String?,
);

/// Firestore shape of `challengeParticipants` (docs/04 §3.4).
@freezed
abstract class ChallengeParticipantDto with _$ChallengeParticipantDto {
  const factory({
    required String userId,
    required String role,
    required String status,
    @Default(<String, dynamic>{}) Json userSnapshot,
    @Default(1) int acceptedTermsVersion,
    @TimestampConverter() DateTime? joinedAt,
    @Default(0) int score,
    @Default(0) int currentStreak,
    @Default(0) int longestStreak,
    @Default(0) int approvedCount,
    @Default(0) int rejectedCount,
    @Default(0) int missedCount,
    @Default(0) int penaltyCount,
    int? rank,
  }) = _ChallengeParticipantDto;

  const new _();

  factory fromJson(Json json) => _$ChallengeParticipantDtoFromJson(json);

  ChallengeParticipant toDomain() => ChallengeParticipant(
    userId: userId,
    role: ChallengeRole.parse(role),
    status: ParticipantStatus.parse(status),
    person: personFrom(userSnapshot),
    acceptedTermsVersion: acceptedTermsVersion,
    joinedAt: joinedAt,
    score: score,
    currentStreak: currentStreak,
    longestStreak: longestStreak,
    approvedCount: approvedCount,
    rejectedCount: rejectedCount,
    missedCount: missedCount,
    penaltyCount: penaltyCount,
    rank: rank,
  );
}

/// Firestore shape of `challengeInvites` (docs/04 §3.5).
@freezed
abstract class ChallengeInviteDto with _$ChallengeInviteDto {
  const factory({
    required String challengeId,
    required String inviterId,
    required String inviteeId,
    required String role,
    required String status,
    @Default(<String, dynamic>{}) Json challengeSnapshot,
    @Default(1) int sendCount,
    @Default(<String>[]) List<String> declinedRoles,
  }) = _ChallengeInviteDto;

  const new _();

  factory fromJson(Json json) => _$ChallengeInviteDtoFromJson(json);

  ChallengeInvite toDomain() {
    const converter = TimestampConverter();
    final s = challengeSnapshot;
    return ChallengeInvite(
      challengeId: challengeId,
      inviterId: inviterId,
      inviteeId: inviteeId,
      role: ChallengeRole.parse(role),
      status: InviteStatus.parse(status),
      title: s['title'] as String? ?? '',
      startDate: converter.fromJson(s['startDate'])!,
      endDate: converter.fromJson(s['endDate'])!,
      timezone: s['timezone'] as String? ?? '',
      category: categorySnapshotFrom(s['categorySnapshot']),
      sendCount: sendCount,
      declinedRoles: [for (final r in declinedRoles) ChallengeRole.parse(r)],
    );
  }
}
