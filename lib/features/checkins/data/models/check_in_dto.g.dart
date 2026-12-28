// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_in_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CheckInDto _$CheckInDtoFromJson(Map<String, dynamic> json) => _CheckInDto(
  id: json['id'] as String,
  challengeId: json['challengeId'] as String,
  userId: json['userId'] as String,
  dayKey: json['dayKey'] as String,
  status: json['status'] as String,
  revision: json['revision'] as String? ?? '',
  note: json['note'] as String?,
  mediaIds:
      (json['mediaIds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  statusDeadline: const TimestampConverter().fromJson(json['statusDeadline']),
  extraProofUsed: json['extraProofUsed'] as bool? ?? false,
  appealUsed: json['appealUsed'] as bool? ?? false,
  appealReason: json['appealReason'] as String?,
  lastReviewId: json['lastReviewId'] as String?,
  submittedAt: const TimestampConverter().fromJson(json['submittedAt']),
  pointsAwarded: (json['pointsAwarded'] as num?)?.toInt(),
  reactions:
      (json['reactions'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
  commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$CheckInDtoToJson(
  _CheckInDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'challengeId': instance.challengeId,
  'userId': instance.userId,
  'dayKey': instance.dayKey,
  'status': instance.status,
  'revision': instance.revision,
  'note': instance.note,
  'mediaIds': instance.mediaIds,
  'statusDeadline': const TimestampConverter().toJson(instance.statusDeadline),
  'extraProofUsed': instance.extraProofUsed,
  'appealUsed': instance.appealUsed,
  'appealReason': instance.appealReason,
  'lastReviewId': instance.lastReviewId,
  'submittedAt': const TimestampConverter().toJson(instance.submittedAt),
  'pointsAwarded': instance.pointsAwarded,
  'reactions': instance.reactions,
  'commentCount': instance.commentCount,
};
