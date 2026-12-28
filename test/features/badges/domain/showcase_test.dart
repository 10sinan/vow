import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';
import 'package:vow/features/badges/domain/services/showcase.dart';

import '../badge_samples.dart';

void main() {
  List<(String, int)> of(List<ShowcaseBadge> all) => [
    for (final b in all) (b.id, b.count),
  ];

  test('my own: earned first, the latest on top, then the others by tier', () {
    final all = showcase(
      [champion, firstChallenge, streak30, fairModerator],
      [
        earned(firstChallenge),
        earned(champion, day: 2, challengeId: 'c1'),
        earned(champion, day: 5, challengeId: 'c2'),
      ],
      isMine: true,
    );
    expect(of(all), [
      ('champion', 2),
      ('first-challenge', 1),
      ('fair-moderator', 0),
      ('streak-30', 0),
    ]);
    expect(all.first.lastAwardedAt, DateTime.utc(2027, 1, 5));
    expect(all.last.isEarned, isFalse);
  });

  test("somebody else's: only what they have earned", () {
    expect(
      of(
        showcase(
          [champion, firstChallenge],
          [earned(firstChallenge)],
          isMine: false,
        ),
      ),
      [('first-challenge', 1)],
    );
    expect(showcase([champion], const [], isMine: false), isEmpty);
  });

  test('BR-17: one whose definition is gone stays, as it was awarded', () {
    final [badge] = showcase(const [], [earned(champion)], isMine: true);
    expect(badge.name.of('tr'), 'Şampiyon');
    expect(badge.description, isNull);
    expect(badge.tier, BadgeTier.gold);
  });

  test('unknown tiers and languages have a fallback', () {
    expect(BadgeTier.parse('platinum'), BadgeTier.bronze);
    expect(champion.name.of('en'), 'Champion');
    expect(champion.name.of('de'), 'Champion');
  });
}
