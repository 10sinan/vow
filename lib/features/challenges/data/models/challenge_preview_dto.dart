import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/challenges/data/models/challenge_dto.dart';
import 'package:vow/features/challenges/data/models/challenge_member_dto.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_preview.dart';
import 'package:vow/features/challenges/domain/value_objects/challenge_schedule.dart';

part 'challenge_preview_dto.freezed.dart';
part 'challenge_preview_dto.g.dart';

/// Result of the `previewChallenge` callable. Instants are milliseconds,
/// because timestamps do not survive the callable protocol.
@freezed
abstract class ChallengePreviewDto with _$ChallengePreviewDto {
  const factory({
    required String challengeId,
    required String title,
    required String rules,
    required int startMs,
    required int endMs,
    required String timezone,
    required Json frequency,
    required Json checkInWindow,
    required Json proofRequirements,
    required Json penaltyRule,
    required int maxParticipants,
    required int participantCount,
    required int termsVersion,
    required Json owner,
    required Json moderator,
    required bool isMember,
    String? description,
    Json? categorySnapshot,
    @Default(false) bool allowModeratorAsPlayer,
    @Default(false) bool moderatorAccepted,
    String? inviteRole,
  }) = _ChallengePreviewDto;

  const new _();

  factory fromJson(Json json) => _$ChallengePreviewDtoFromJson(json);

  ChallengePreview toDomain() {
    final start = DateTime.fromMillisecondsSinceEpoch(startMs, isUtc: true);
    final end = DateTime.fromMillisecondsSinceEpoch(endMs, isUtc: true);
    return ChallengePreview(
      challengeId: challengeId,
      settings: settingsFrom(
        schedule: ChallengeSchedule.fromInstants(start, end, timezone),
        title: title,
        description: description,
        rules: rules,
        allowModeratorAsPlayer: allowModeratorAsPlayer,
        frequency: frequency,
        checkInWindow: checkInWindow,
        proofRequirements: proofRequirements,
        penaltyRule: penaltyRule,
        maxParticipants: maxParticipants,
      ),
      startDate: start,
      endDate: end,
      category: categorySnapshotFrom(categorySnapshot),
      participantCount: participantCount,
      moderatorAccepted: moderatorAccepted,
      termsVersion: termsVersion,
      owner: personFrom(owner),
      moderator: personFrom(moderator),
      isMember: isMember,
      inviteRole: inviteRole == null ? null : ChallengeRole.parse(inviteRole),
    );
  }
}
