import 'package:vow/features/badges/domain/entities/badge.dart';

Badge _badge(String id, String tr, String en, BadgeTier tier, String icon) =>
    Badge(
      id: id,
      name: LocalizedText(tr: tr, en: en),
      description: LocalizedText(tr: '$tr koşulu', en: '$en condition'),
      icon: icon,
      tier: tier,
    );

final Badge firstChallenge = _badge(
  'first-challenge',
  'İlk Düello',
  'First Challenge',
  BadgeTier.bronze,
  'flag',
);
final Badge champion = _badge(
  'champion',
  'Şampiyon',
  'Champion',
  BadgeTier.gold,
  'emoji_events',
);
final Badge streak30 = _badge(
  'streak-30',
  '30 Gün Seri',
  '30-Day Streak',
  BadgeTier.gold,
  'whatshot',
);
final Badge fairModerator = _badge(
  'fair-moderator',
  'Adil Hakem',
  'Fair Moderator',
  BadgeTier.silver,
  'gavel',
);

EarnedBadge earned(Badge badge, {int day = 1, String? challengeId}) =>
    EarnedBadge(
      badgeId: badge.id,
      name: badge.name,
      icon: badge.icon,
      tier: badge.tier,
      challengeId: challengeId,
      awardedAt: DateTime.utc(2027, 1, day),
    );
