// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_in_review_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CheckInReviewDto _$CheckInReviewDtoFromJson(Map<String, dynamic> json) =>
    _CheckInReviewDto(
      id: json['id'] as String,
      reviewerId: json['reviewerId'] as String,
      decision: json['decision'] as String,
      reason: json['reason'] as String?,
      createdAt: const TimestampConverter().fromJson(json['createdAt']),
    );

Map<String, dynamic> _$CheckInReviewDtoToJson(_CheckInReviewDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reviewerId': instance.reviewerId,
      'decision': instance.decision,
      'reason': instance.reason,
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
    };
