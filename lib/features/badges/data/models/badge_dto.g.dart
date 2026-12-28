// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badge_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LocalizedTextDto _$LocalizedTextDtoFromJson(Map<String, dynamic> json) =>
    _LocalizedTextDto(
      tr: json['tr'] as String? ?? '',
      en: json['en'] as String? ?? '',
    );

Map<String, dynamic> _$LocalizedTextDtoToJson(_LocalizedTextDto instance) =>
    <String, dynamic>{'tr': instance.tr, 'en': instance.en};

_BadgeDto _$BadgeDtoFromJson(Map<String, dynamic> json) => _BadgeDto(
  id: json['id'] as String,
  name: json['name'] == null
      ? const LocalizedTextDto()
      : LocalizedTextDto.fromJson(json['name'] as Map<String, dynamic>),
  description: json['description'] == null
      ? const LocalizedTextDto()
      : LocalizedTextDto.fromJson(json['description'] as Map<String, dynamic>),
  icon: json['icon'] as String? ?? '',
  tier: json['tier'] as String?,
);

Map<String, dynamic> _$BadgeDtoToJson(_BadgeDto instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name.toJson(),
  'description': instance.description.toJson(),
  'icon': instance.icon,
  'tier': instance.tier,
};
