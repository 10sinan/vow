// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'penalty_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PenaltyDto _$PenaltyDtoFromJson(Map<String, dynamic> json) => _PenaltyDto(
  id: json['id'] as String,
  challengeId: json['challengeId'] as String,
  userId: json['userId'] as String,
  checkInId: json['checkInId'] as String,
  reason: json['reason'] as String,
  type: json['type'] as String,
  status: json['status'] as String,
  points: (json['points'] as num?)?.toInt() ?? 0,
  socialText: json['socialText'] as String?,
  proofMediaIds:
      (json['proofMediaIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  resolvedBy: json['resolvedBy'] as String?,
  resolvedAt: const TimestampConverter().fromJson(json['resolvedAt']),
  waiveReason: json['waiveReason'] as String?,
  createdAt: const TimestampConverter().fromJson(json['createdAt']),
  updatedAt: const TimestampConverter().fromJson(json['updatedAt']),
);

Map<String, dynamic> _$PenaltyDtoToJson(_PenaltyDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'challengeId': instance.challengeId,
      'userId': instance.userId,
      'checkInId': instance.checkInId,
      'reason': instance.reason,
      'type': instance.type,
      'status': instance.status,
      'points': instance.points,
      'socialText': instance.socialText,
      'proofMediaIds': instance.proofMediaIds,
      'resolvedBy': instance.resolvedBy,
      'resolvedAt': const TimestampConverter().toJson(instance.resolvedAt),
      'waiveReason': instance.waiveReason,
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
      'updatedAt': const TimestampConverter().toJson(instance.updatedAt),
    };
