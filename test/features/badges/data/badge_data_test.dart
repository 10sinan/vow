import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/badges/data/datasources/badge_firestore_data_source.dart';
import 'package:vow/features/badges/data/repositories/badge_repository_impl.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late BadgeRepositoryImpl badges;
  const name = {'tr': 'Şampiyon', 'en': 'Champion'};

  setUp(() {
    firestore = FakeFirebaseFirestore();
    badges = BadgeRepositoryImpl(BadgeFirestoreDataSource(firestore));
  });

  test('active definitions only', () async {
    for (final (id, isActive) in [('champion', true), ('old', false)]) {
      await firestore.doc('badges/$id').set({
        'slug': id,
        'name': name,
        'description': {'tr': 'Bir düello kazan.', 'en': 'Win a challenge.'},
        'icon': 'emoji_events',
        'criteria': {'type': 'wins', 'threshold': 1},
        'tier': 'gold',
        'isActive': isActive,
      });
    }
    final [badge] = await badges.watchBadges().first;
    expect(badge.id, 'champion');
    expect(badge.description.of('en'), 'Win a challenge.');
    expect(badge.tier, BadgeTier.gold);
  });

  test('those of one person, with what they looked like', () async {
    for (final uid in ['u1', 'u2']) {
      await firestore.doc('userBadges/${uid}_champion_c1').set({
        'userId': uid,
        'badgeId': 'champion',
        'challengeId': 'c1',
        'awardedAt': Timestamp.fromDate(DateTime.utc(2027, 1, 14)),
        'badgeSnapshot': {'name': name, 'icon': 'emoji_events', 'tier': 'gold'},
      });
    }
    final [earned] = await badges.watchEarned('u1').first;
    expect(earned.badgeId, 'champion');
    expect(earned.name.of('tr'), 'Şampiyon');
    expect(earned.awardedAt?.toUtc(), DateTime.utc(2027, 1, 14));
  });

  test('nothing there', () async {
    expect(await badges.watchBadges().first, isEmpty);
    expect(await badges.watchEarned('u1').first, isEmpty);
  });
}
