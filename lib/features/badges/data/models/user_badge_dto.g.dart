// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_badge_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserBadgeDto _$UserBadgeDtoFromJson(Map<String, dynamic> json) =>
    _UserBadgeDto(
      badgeId: json['badgeId'] as String,
      challengeId: json['challengeId'] as String?,
      awardedAt: const TimestampConverter().fromJson(json['awardedAt']),
      badgeSnapshot: json['badgeSnapshot'] == null
          ? const BadgeSnapshotDto()
          : BadgeSnapshotDto.fromJson(
              json['badgeSnapshot'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$UserBadgeDtoToJson(_UserBadgeDto instance) =>
    <String, dynamic>{
      'badgeId': instance.badgeId,
      'challengeId': instance.challengeId,
      'awardedAt': const TimestampConverter().toJson(instance.awardedAt),
      'badgeSnapshot': instance.badgeSnapshot.toJson(),
    };

_BadgeSnapshotDto _$BadgeSnapshotDtoFromJson(Map<String, dynamic> json) =>
    _BadgeSnapshotDto(
      name: json['name'] == null
          ? const LocalizedTextDto()
          : LocalizedTextDto.fromJson(json['name'] as Map<String, dynamic>),
      icon: json['icon'] as String? ?? '',
      tier: json['tier'] as String?,
    );

Map<String, dynamic> _$BadgeSnapshotDtoToJson(_BadgeSnapshotDto instance) =>
    <String, dynamic>{
      'name': instance.name.toJson(),
      'icon': instance.icon,
      'tier': instance.tier,
    };
