import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/admin/data/repositories/catalog_repository_impl.dart';
import 'package:vow/features/admin/domain/entities/catalog.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';

import '../admin_samples.dart';

/// The fake database does not enforce the Security Rules, so these tests pin
/// the exact set of fields that firestore.rules accepts.
void main() {
  late FakeFirebaseFirestore firestore;
  late CatalogRepositoryImpl repo;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repo = CatalogRepositoryImpl(firestore);
  });

  Future<Map<String, dynamic>> stored(String path) async =>
      (await firestore.doc(path).get()).data()!;

  final before = Timestamp.fromDate(reportedAt);

  test('a new category has exactly the fields of the rules', () async {
    final result = await repo.saveCategory(
      readingCategory.copyWith(
        name: const LocalizedText(tr: ' Okuma ', en: 'Reading'),
      ),
      isNew: true,
    );
    expect(result.isSuccess, isTrue);
    final data = await stored('challengeCategories/reading');
    expect(data.remove('createdAt'), isA<Timestamp>());
    expect(data.remove('updatedAt'), isA<Timestamp>());
    expect(data, {
      'slug': 'reading',
      'name': {'tr': 'Okuma', 'en': 'Reading'},
      'icon': 'menu_book',
      'color': '#3F6FB5',
      'suggestedRules': <String>[],
      'order': 2,
      'isActive': true,
    });
  });

  test('a slug that is taken does not overwrite', () async {
    await firestore.doc('challengeCategories/reading').set({'slug': 'reading'});
    final result = await repo.saveCategory(readingCategory, isNew: true);
    expect((result as Err<void>).failure, isA<ConflictFailure>());
    expect(await stored('challengeCategories/reading'), {'slug': 'reading'});
  });

  test('editing leaves suggestedRules and createdAt alone (BR-24)', () async {
    await firestore.doc('challengeCategories/reading').set({
      'slug': 'reading',
      'name': {'tr': 'x', 'en': 'y'},
      'icon': 'something_new',
      'color': '#11223344',
      'suggestedRules': ['20 sayfa'],
      'order': 5,
      'isActive': true,
      'createdAt': before,
      'updatedAt': before,
    });
    final loaded = (await repo.watchCategories().first).single;
    expect(loaded.icon, 'something_new');
    await repo.saveCategory(loaded.copyWith(isActive: false), isNew: false);
    final data = await stored('challengeCategories/reading');
    expect(data['suggestedRules'], ['20 sayfa']);
    expect(data['createdAt'], before);
    expect(data['updatedAt'], isNot(before));
    expect(data['isActive'], isFalse);
    expect(
      (data['icon'], data['color'], data['order']),
      ('something_new', '#11223344', 5),
    );
  });

  test('lists all of them, by order, those switched off included', () async {
    for (final (slug, order, isActive) in [('b', 2, false), ('a', 1, true)]) {
      await repo.saveCategory(
        readingCategory.copyWith(slug: slug, order: order, isActive: isActive),
        isNew: true,
      );
    }
    final all = await repo.watchCategories().first;
    expect(all.map((c) => (c.slug, c.isActive)), [('a', true), ('b', false)]);
  });

  test('a new badge has exactly the fields of the rules', () async {
    await repo.saveBadge(streakBadge, isNew: true);
    final data = await stored('badges/streak-7');
    expect(data.remove('createdAt'), isA<Timestamp>());
    expect(data.remove('updatedAt'), isA<Timestamp>());
    expect(data, {
      'slug': 'streak-7',
      'name': {'tr': '7 Gün Seri', 'en': '7-Day Streak'},
      'description': {'tr': '7 gün üst üste.', 'en': '7 days in a row.'},
      'icon': 'whatshot',
      'criteria': {'type': 'streak', 'threshold': 7},
      'tier': 'bronze',
      'isActive': true,
    });
    final again = await repo.saveBadge(streakBadge, isNew: true);
    expect((again as Err<void>).failure, isA<ConflictFailure>());
  });

  test('the condition of a badge is never sent again (BR-23)', () async {
    await firestore.doc('badges/odd').set({
      'slug': 'odd',
      'name': {'tr': 'Eski', 'en': 'Old'},
      'description': {'tr': 'a', 'en': 'b'},
      'icon': 'star',
      'criteria': {'type': 'from_the_future', 'threshold': 3},
      'tier': 'gold',
      'isActive': true,
      'createdAt': before,
      'updatedAt': before,
    });
    final loaded = (await repo.watchBadges().first).single;
    expect((loaded.criteria, loaded.threshold), (null, 3));
    await repo.saveBadge(
      loaded.copyWith(
        tier: BadgeTier.silver,
        criteria: BadgeCriteriaType.wins,
        threshold: 9,
      ),
      isNew: false,
    );
    final data = await stored('badges/odd');
    expect(data['criteria'], {'type': 'from_the_future', 'threshold': 3});
    expect(data['tier'], 'silver');
  });
}
