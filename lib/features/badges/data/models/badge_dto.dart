import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';

part 'badge_dto.freezed.dart';
part 'badge_dto.g.dart';

/// `{ tr, en }`.
@freezed
abstract class LocalizedTextDto with _$LocalizedTextDto {
  const factory({@Default('') String tr, @Default('') String en}) =
      _LocalizedTextDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) =>
      _$LocalizedTextDtoFromJson(json);

  LocalizedText toDomain() => LocalizedText(tr: tr, en: en);
}

/// Firestore shape of `badges/{slug}` (docs/04 §3.12).
@freezed
abstract class BadgeDto with _$BadgeDto {
  const factory({
    required String id,
    @Default(LocalizedTextDto()) LocalizedTextDto name,
    @Default(LocalizedTextDto()) LocalizedTextDto description,
    @Default('') String icon,
    String? tier,
  }) = _BadgeDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$BadgeDtoFromJson(json);

  Badge toDomain() => Badge(
    id: id,
    name: name.toDomain(),
    description: description.toDomain(),
    icon: icon,
    tier: BadgeTier.parse(tier),
  );
}
