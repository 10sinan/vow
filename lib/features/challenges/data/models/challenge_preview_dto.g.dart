// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'challenge_preview_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChallengePreviewDto _$ChallengePreviewDtoFromJson(Map<String, dynamic> json) =>
    _ChallengePreviewDto(
      challengeId: json['challengeId'] as String,
      title: json['title'] as String,
      rules: json['rules'] as String,
      startMs: (json['startMs'] as num).toInt(),
      endMs: (json['endMs'] as num).toInt(),
      timezone: json['timezone'] as String,
      frequency: json['frequency'] as Map<String, dynamic>,
      checkInWindow: json['checkInWindow'] as Map<String, dynamic>,
      proofRequirements: json['proofRequirements'] as Map<String, dynamic>,
      penaltyRule: json['penaltyRule'] as Map<String, dynamic>,
      maxParticipants: (json['maxParticipants'] as num).toInt(),
      participantCount: (json['participantCount'] as num).toInt(),
      termsVersion: (json['termsVersion'] as num).toInt(),
      owner: json['owner'] as Map<String, dynamic>,
      moderator: json['moderator'] as Map<String, dynamic>,
      isMember: json['isMember'] as bool,
      description: json['description'] as String?,
      categorySnapshot: json['categorySnapshot'] as Map<String, dynamic>?,
      allowModeratorAsPlayer: json['allowModeratorAsPlayer'] as bool? ?? false,
      moderatorAccepted: json['moderatorAccepted'] as bool? ?? false,
      inviteRole: json['inviteRole'] as String?,
    );

Map<String, dynamic> _$ChallengePreviewDtoToJson(
  _ChallengePreviewDto instance,
) => <String, dynamic>{
  'challengeId': instance.challengeId,
  'title': instance.title,
  'rules': instance.rules,
  'startMs': instance.startMs,
  'endMs': instance.endMs,
  'timezone': instance.timezone,
  'frequency': instance.frequency,
  'checkInWindow': instance.checkInWindow,
  'proofRequirements': instance.proofRequirements,
  'penaltyRule': instance.penaltyRule,
  'maxParticipants': instance.maxParticipants,
  'participantCount': instance.participantCount,
  'termsVersion': instance.termsVersion,
  'owner': instance.owner,
  'moderator': instance.moderator,
  'isMember': instance.isMember,
  'description': instance.description,
  'categorySnapshot': instance.categorySnapshot,
  'allowModeratorAsPlayer': instance.allowModeratorAsPlayer,
  'moderatorAccepted': instance.moderatorAccepted,
  'inviteRole': instance.inviteRole,
};
