// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CategoryRecordDto _$CategoryRecordDtoFromJson(Map<String, dynamic> json) =>
    _CategoryRecordDto(
      id: json['id'] as String,
      name: json['name'] == null
          ? const LocalizedTextDto()
          : LocalizedTextDto.fromJson(json['name'] as Map<String, dynamic>),
      icon: json['icon'] as String? ?? '',
      color: json['color'] as String? ?? '',
      order: (json['order'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? false,
    );

Map<String, dynamic> _$CategoryRecordDtoToJson(_CategoryRecordDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name.toJson(),
      'icon': instance.icon,
      'color': instance.color,
      'order': instance.order,
      'isActive': instance.isActive,
    };

_BadgeRecordDto _$BadgeRecordDtoFromJson(Map<String, dynamic> json) =>
    _BadgeRecordDto(
      id: json['id'] as String,
      name: json['name'] == null
          ? const LocalizedTextDto()
          : LocalizedTextDto.fromJson(json['name'] as Map<String, dynamic>),
      description: json['description'] == null
          ? const LocalizedTextDto()
          : LocalizedTextDto.fromJson(
              json['description'] as Map<String, dynamic>,
            ),
      icon: json['icon'] as String? ?? '',
      tier: json['tier'] as String?,
      criteria: json['criteria'] == null
          ? const CriteriaDto()
          : CriteriaDto.fromJson(json['criteria'] as Map<String, dynamic>),
      isActive: json['isActive'] as bool? ?? false,
    );

Map<String, dynamic> _$BadgeRecordDtoToJson(_BadgeRecordDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name.toJson(),
      'description': instance.description.toJson(),
      'icon': instance.icon,
      'tier': instance.tier,
      'criteria': instance.criteria.toJson(),
      'isActive': instance.isActive,
    };

_CriteriaDto _$CriteriaDtoFromJson(Map<String, dynamic> json) => _CriteriaDto(
  type: json['type'] as String?,
  threshold: (json['threshold'] as num?)?.toInt() ?? 1,
);

Map<String, dynamic> _$CriteriaDtoToJson(_CriteriaDto instance) =>
    <String, dynamic>{'type': instance.type, 'threshold': instance.threshold};
