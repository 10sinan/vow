import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';

part 'catalog.freezed.dart';

/// The ID of a category or badge, for good (BR-23).
abstract final class Slug {
  static const maxLength = 40;

  static final _pattern = RegExp(r'^[a-z0-9-]{2,40}$');

  /// "new" is the route of the form for a new one.
  static bool isValid(String slug) => _pattern.hasMatch(slug) && slug != 'new';
}

/// What can be wrong in the form of a category or badge.
enum CatalogField {
  slug,
  nameTr,
  nameEn,
  descriptionTr,
  descriptionEn,
  icon,
  color,
  order,
  threshold,
}

/// Same limits as in firestore.rules.
abstract final class CatalogLimits {
  static const maxName = 60;
  static const maxDescription = 500;
  static const maxThreshold = 100000;

  static bool _isText(String text, int max) =>
      text.trim().isNotEmpty && text.length <= max;
}

/// A category as it is stored or about to be (BR-24). `suggestedRules` is not
/// part of it: no screen reads them, and editing leaves them as they are.
@freezed
abstract class CategoryDraft with _$CategoryDraft {
  const factory({
    @Default('') String slug,
    @Default(LocalizedText()) LocalizedText name,
    @Default('') String icon,

    /// `#RRGGBB`.
    @Default('') String color,
    @Default(0) int order,
    @Default(true) bool isActive,
  }) = _CategoryDraft;

  const new _();

  Set<CatalogField> get problems => {
    if (!Slug.isValid(slug)) CatalogField.slug,
    ..._nameProblems(name),
    if (icon.isEmpty) CatalogField.icon,
    if (color.isEmpty) CatalogField.color,
    if (order < 0) CatalogField.order,
  };
}

/// What a badge is awarded for (docs/04 §3.12).
enum BadgeCriteriaType {
  streak('streak'),
  challengesCompleted('challenges_completed'),
  perfectChallenge('perfect_challenge'),
  wins('wins'),
  moderated('moderated');

  new(this.wire);

  final String wire;

  static BadgeCriteriaType? parse(String? wire) =>
      values.where((t) => t.wire == wire).firstOrNull;
}

/// A badge as it is stored or about to be. The condition is fixed once it
/// exists (BR-23).
@freezed
abstract class BadgeDraft with _$BadgeDraft {
  const factory({
    @Default('') String slug,
    @Default(LocalizedText()) LocalizedText name,
    @Default(LocalizedText()) LocalizedText description,
    @Default('') String icon,
    @Default(BadgeTier.bronze) BadgeTier tier,

    /// `null` for one that this version does not know.
    @Default(BadgeCriteriaType.streak) BadgeCriteriaType? criteria,
    @Default(1) int threshold,
    @Default(true) bool isActive,
  }) = _BadgeDraft;

  const new _();

  Set<CatalogField> get problems => {
    if (!Slug.isValid(slug)) CatalogField.slug,
    ..._nameProblems(name),
    if (!CatalogLimits._isText(description.tr, CatalogLimits.maxDescription))
      CatalogField.descriptionTr,
    if (!CatalogLimits._isText(description.en, CatalogLimits.maxDescription))
      CatalogField.descriptionEn,
    if (icon.isEmpty) CatalogField.icon,
    if (threshold < 1 || threshold > CatalogLimits.maxThreshold)
      CatalogField.threshold,
  };
}

Set<CatalogField> _nameProblems(LocalizedText name) => {
  if (!CatalogLimits._isText(name.tr, CatalogLimits.maxName))
    CatalogField.nameTr,
  if (!CatalogLimits._isText(name.en, CatalogLimits.maxName))
    CatalogField.nameEn,
};
