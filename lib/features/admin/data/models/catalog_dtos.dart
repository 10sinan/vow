import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/admin/domain/entities/catalog.dart';
import 'package:vow/features/badges/data/models/badge_dto.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';

part 'catalog_dtos.freezed.dart';
part 'catalog_dtos.g.dart';

/// `challengeCategories/{slug}` as admins edit it (docs/04 §3.2).
@freezed
abstract class CategoryRecordDto with _$CategoryRecordDto {
  const factory({
    required String id,
    @Default(LocalizedTextDto()) LocalizedTextDto name,
    @Default('') String icon,
    @Default('') String color,
    @Default(0) int order,
    @Default(false) bool isActive,
  }) = _CategoryRecordDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) =>
      _$CategoryRecordDtoFromJson(json);

  CategoryDraft toDomain() => CategoryDraft(
    slug: id,
    name: name.toDomain(),
    icon: icon,
    color: color,
    order: order,
    isActive: isActive,
  );
}

/// `badges/{slug}` as admins edit it (docs/04 §3.12).
@freezed
abstract class BadgeRecordDto with _$BadgeRecordDto {
  const factory({
    required String id,
    @Default(LocalizedTextDto()) LocalizedTextDto name,
    @Default(LocalizedTextDto()) LocalizedTextDto description,
    @Default('') String icon,
    String? tier,
    @Default(CriteriaDto()) CriteriaDto criteria,
    @Default(false) bool isActive,
  }) = _BadgeRecordDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$BadgeRecordDtoFromJson(json);

  BadgeDraft toDomain() => BadgeDraft(
    slug: id,
    name: name.toDomain(),
    description: description.toDomain(),
    icon: icon,
    tier: BadgeTier.parse(tier),
    criteria: BadgeCriteriaType.parse(criteria.type),
    threshold: criteria.threshold,
    isActive: isActive,
  );
}

@freezed
abstract class CriteriaDto with _$CriteriaDto {
  const factory({String? type, @Default(1) int threshold}) = _CriteriaDto;

  factory fromJson(Map<String, dynamic> json) => _$CriteriaDtoFromJson(json);
}
