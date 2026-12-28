import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/core/firebase/timestamp_converter.dart';
import 'package:vow/features/badges/data/models/badge_dto.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';

part 'user_badge_dto.freezed.dart';
part 'user_badge_dto.g.dart';

/// Firestore shape of `userBadges/{id}` (docs/04 §3.13).
@freezed
abstract class UserBadgeDto with _$UserBadgeDto {
  const factory({
    required String badgeId,
    String? challengeId,
    @TimestampConverter() DateTime? awardedAt,
    @Default(BadgeSnapshotDto()) BadgeSnapshotDto badgeSnapshot,
  }) = _UserBadgeDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$UserBadgeDtoFromJson(json);

  EarnedBadge toDomain() => EarnedBadge(
    badgeId: badgeId,
    name: badgeSnapshot.name.toDomain(),
    icon: badgeSnapshot.icon,
    tier: BadgeTier.parse(badgeSnapshot.tier),
    challengeId: challengeId,
    awardedAt: awardedAt,
  );
}

@freezed
abstract class BadgeSnapshotDto with _$BadgeSnapshotDto {
  const factory({
    @Default(LocalizedTextDto()) LocalizedTextDto name,
    @Default('') String icon,
    String? tier,
  }) = _BadgeSnapshotDto;

  factory fromJson(Map<String, dynamic> json) =>
      _$BadgeSnapshotDtoFromJson(json);
}
