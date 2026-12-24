import 'package:freezed_annotation/freezed_annotation.dart';

part 'challenge_category.freezed.dart';

/// Name and icon of a category as copied into a challenge.
@freezed
abstract class CategorySnapshot with _$CategorySnapshot {
  const factory({
    @Default('') String nameTr,
    @Default('') String nameEn,
    @Default('') String icon,
  }) = _CategorySnapshot;

  const new _();

  String name(String languageCode) => languageCode == 'tr' ? nameTr : nameEn;
}

/// `challengeCategories/{id}`.
@freezed
abstract class ChallengeCategory with _$ChallengeCategory {
  const factory({
    required String id,
    required CategorySnapshot snapshot,
    @Default(0) int order,
  }) = _ChallengeCategory;
}
