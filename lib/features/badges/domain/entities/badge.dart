import 'package:freezed_annotation/freezed_annotation.dart';

part 'badge.freezed.dart';

/// A text that is stored in both languages of the app.
@freezed
abstract class LocalizedText with _$LocalizedText {
  const factory({@Default('') String tr, @Default('') String en}) =
      _LocalizedText;

  const new _();

  String of(String languageCode) => languageCode == 'tr' ? tr : en;
}

enum BadgeTier {
  bronze,
  silver,
  gold;

  static BadgeTier parse(String? value) => values.asNameMap()[value] ?? bronze;
}

/// An active `badges/{slug}`. What it takes to earn it is up to the server;
/// here it is only told ([description]).
@freezed
abstract class Badge with _$Badge {
  const factory({
    required String id,
    required LocalizedText name,
    required LocalizedText description,
    required String icon,
    required BadgeTier tier,
  }) = _Badge;
}

/// One `userBadges/{id}`: name, icon and tier as they were when it was awarded
/// (modules/badges-comments BR-17).
@freezed
abstract class EarnedBadge with _$EarnedBadge {
  const factory({
    required String badgeId,
    required LocalizedText name,
    required String icon,
    required BadgeTier tier,

    /// Only for badges that are earned in every challenge anew (BR-15).
    String? challengeId,
    DateTime? awardedAt,
  }) = _EarnedBadge;
}
