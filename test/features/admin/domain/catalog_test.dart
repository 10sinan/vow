import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/admin/domain/entities/catalog.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';

import '../admin_samples.dart';

/// The same limits as in firestore.rules (modules/admin BR-23, BR-24).
void main() {
  test('slugs', () {
    for (final slug in ['ab', 'early-rise', 'streak-7', 'a' * 40]) {
      expect(Slug.isValid(slug), isTrue, reason: slug);
    }
    // "new" is the route of the form for a new one.
    for (final slug in ['', 'a', 'a' * 41, 'Ab', 'a b', 'çay', 'a_b', 'new']) {
      expect(Slug.isValid(slug), isFalse, reason: slug);
    }
  });

  test('a category', () {
    expect(readingCategory.problems, isEmpty);
    expect(const CategoryDraft().problems, {
      CatalogField.slug,
      CatalogField.nameTr,
      CatalogField.nameEn,
      CatalogField.icon,
      CatalogField.color,
    });
    expect(
      readingCategory
          .copyWith(
            name: LocalizedText(tr: '  ', en: 'a' * 61),
            order: -1,
          )
          .problems,
      {CatalogField.nameTr, CatalogField.nameEn, CatalogField.order},
    );
  });

  test('a badge', () {
    expect(streakBadge.problems, isEmpty);
    expect(const BadgeDraft().problems, {
      CatalogField.slug,
      CatalogField.nameTr,
      CatalogField.nameEn,
      CatalogField.descriptionTr,
      CatalogField.descriptionEn,
      CatalogField.icon,
    });
    expect(
      streakBadge
          .copyWith(
            description: LocalizedText(tr: 'a' * 500, en: 'a' * 501),
            threshold: 0,
          )
          .problems,
      {CatalogField.descriptionEn, CatalogField.threshold},
    );
    expect(streakBadge.copyWith(threshold: 100000).problems, isEmpty);
    expect(streakBadge.copyWith(threshold: 100001).problems, {
      CatalogField.threshold,
    });
  });
}
