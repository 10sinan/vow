// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'challenge_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChallengeDto _$ChallengeDtoFromJson(
  Map<String, dynamic> json,
) => _ChallengeDto(
  id: json['id'] as String,
  ownerId: json['ownerId'] as String,
  status: json['status'] as String,
  title: json['title'] as String,
  startDate: const TimestampConverter().fromJson(json['startDate']),
  endDate: const TimestampConverter().fromJson(json['endDate']),
  timezone: json['timezone'] as String,
  description: json['description'] as String?,
  categoryId: json['categoryId'] as String? ?? '',
  categorySnapshot:
      json['categorySnapshot'] as Map<String, dynamic>? ??
      const <String, dynamic>{},
  rules: json['rules'] as String? ?? '',
  moderatorId: json['moderatorId'] as String? ?? '',
  moderatorAccepted: json['moderatorAccepted'] as bool? ?? false,
  allowModeratorAsPlayer: json['allowModeratorAsPlayer'] as bool? ?? false,
  frequency:
      json['frequency'] as Map<String, dynamic>? ?? const <String, dynamic>{},
  checkInWindow:
      json['checkInWindow'] as Map<String, dynamic>? ??
      const <String, dynamic>{},
  proofRequirements:
      json['proofRequirements'] as Map<String, dynamic>? ??
      const <String, dynamic>{},
  penaltyRule:
      json['penaltyRule'] as Map<String, dynamic>? ?? const <String, dynamic>{},
  maxParticipants: (json['maxParticipants'] as num?)?.toInt() ?? 10,
  participantCount: (json['participantCount'] as num?)?.toInt() ?? 0,
  memberIds:
      (json['memberIds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  inviteCode: json['inviteCode'] as String?,
  termsVersion: (json['termsVersion'] as num?)?.toInt() ?? 1,
  startedAt: const TimestampConverter().fromJson(json['startedAt']),
  cancelReason: json['cancelReason'] as String?,
  winnerIds:
      (json['winnerIds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  updatedAt: const TimestampConverter().fromJson(json['updatedAt']),
);

Map<String, dynamic> _$ChallengeDtoToJson(_ChallengeDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ownerId': instance.ownerId,
      'status': instance.status,
      'title': instance.title,
      'startDate': const TimestampConverter().toJson(instance.startDate),
      'endDate': const TimestampConverter().toJson(instance.endDate),
      'timezone': instance.timezone,
      'description': instance.description,
      'categoryId': instance.categoryId,
      'categorySnapshot': instance.categorySnapshot,
      'rules': instance.rules,
      'moderatorId': instance.moderatorId,
      'moderatorAccepted': instance.moderatorAccepted,
      'allowModeratorAsPlayer': instance.allowModeratorAsPlayer,
      'frequency': instance.frequency,
      'checkInWindow': instance.checkInWindow,
      'proofRequirements': instance.proofRequirements,
      'penaltyRule': instance.penaltyRule,
      'maxParticipants': instance.maxParticipants,
      'participantCount': instance.participantCount,
      'memberIds': instance.memberIds,
      'inviteCode': instance.inviteCode,
      'termsVersion': instance.termsVersion,
      'startedAt': const TimestampConverter().toJson(instance.startedAt),
      'cancelReason': instance.cancelReason,
      'winnerIds': instance.winnerIds,
      'updatedAt': const TimestampConverter().toJson(instance.updatedAt),
    };
