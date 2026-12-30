// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moderation_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReportDto _$ReportDtoFromJson(Map<String, dynamic> json) => _ReportDto(
  id: json['id'] as String,
  targetType: json['targetType'] as String,
  targetId: json['targetId'] as String,
  reason: json['reason'] as String? ?? '',
  status: json['status'] as String? ?? '',
  createdAt: const TimestampConverter().fromJson(json['createdAt']),
);

Map<String, dynamic> _$ReportDtoToJson(_ReportDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'targetType': instance.targetType,
      'targetId': instance.targetId,
      'reason': instance.reason,
      'status': instance.status,
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
    };

_ModeratedCommentDto _$ModeratedCommentDtoFromJson(Map<String, dynamic> json) =>
    _ModeratedCommentDto(
      id: json['id'] as String,
      authorId: json['authorId'] as String,
      checkInId: json['checkInId'] as String,
      text: json['text'] as String? ?? '',
      status: json['status'] as String?,
      createdAt: const TimestampConverter().fromJson(json['createdAt']),
    );

Map<String, dynamic> _$ModeratedCommentDtoToJson(
  _ModeratedCommentDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'authorId': instance.authorId,
  'checkInId': instance.checkInId,
  'text': instance.text,
  'status': instance.status,
  'createdAt': const TimestampConverter().toJson(instance.createdAt),
};

_ModerationActionDto _$ModerationActionDtoFromJson(Map<String, dynamic> json) =>
    _ModerationActionDto(
      id: json['id'] as String,
      targetType: json['targetType'] as String? ?? '',
      content: json['content'] as String?,
      account: json['account'] as String?,
      days: (json['days'] as num?)?.toInt(),
      reason: json['reason'] as String?,
      createdAt: const TimestampConverter().fromJson(json['createdAt']),
    );

Map<String, dynamic> _$ModerationActionDtoToJson(
  _ModerationActionDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'targetType': instance.targetType,
  'content': instance.content,
  'account': instance.account,
  'days': instance.days,
  'reason': instance.reason,
  'createdAt': const TimestampConverter().toJson(instance.createdAt),
};
