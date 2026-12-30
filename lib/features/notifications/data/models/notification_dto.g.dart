// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationDto _$NotificationDtoFromJson(Map<String, dynamic> json) =>
    _NotificationDto(
      id: json['id'] as String,
      type: json['type'] as String,
      actorId: json['actorId'] as String?,
      challengeId: json['challengeId'] as String?,
      checkInId: json['checkInId'] as String?,
      params: json['params'] == null
          ? const NotificationParamsDto()
          : NotificationParamsDto.fromJson(
              json['params'] as Map<String, dynamic>,
            ),
      isRead: json['isRead'] as bool? ?? false,
      createdAt: const TimestampConverter().fromJson(json['createdAt']),
    );

Map<String, dynamic> _$NotificationDtoToJson(_NotificationDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'actorId': instance.actorId,
      'challengeId': instance.challengeId,
      'checkInId': instance.checkInId,
      'params': instance.params.toJson(),
      'isRead': instance.isRead,
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
    };

_NotificationParamsDto _$NotificationParamsDtoFromJson(
  Map<String, dynamic> json,
) => _NotificationParamsDto(
  challengeTitle: json['challengeTitle'] as String?,
  cancelReason: json['cancelReason'] as String?,
  count: (json['count'] as num?)?.toInt(),
  dayKey: json['dayKey'] as String?,
  decision: json['decision'] as String?,
  points: (json['points'] as num?)?.toInt(),
  hasTask: json['hasTask'] as bool?,
  badgeName: json['badgeName'] == null
      ? null
      : LocalizedTextDto.fromJson(json['badgeName'] as Map<String, dynamic>),
  icon: json['icon'] as String?,
  reason: json['reason'] as String?,
);

Map<String, dynamic> _$NotificationParamsDtoToJson(
  _NotificationParamsDto instance,
) => <String, dynamic>{
  'challengeTitle': instance.challengeTitle,
  'cancelReason': instance.cancelReason,
  'count': instance.count,
  'dayKey': instance.dayKey,
  'decision': instance.decision,
  'points': instance.points,
  'hasTask': instance.hasTask,
  'badgeName': instance.badgeName?.toJson(),
  'icon': instance.icon,
  'reason': instance.reason,
};
