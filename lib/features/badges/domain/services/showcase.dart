import 'package:vow/features/badges/domain/entities/badge.dart';

/// A badge on a profile, however often it was earned.
typedef ShowcaseBadge = ({
  String id,
  LocalizedText name,

  /// `null` once the definition is gone.
  LocalizedText? description,
  String icon,
  BadgeTier tier,
  int count,
  DateTime? lastAwardedAt,
});

extension ShowcaseBadgeState on ShowcaseBadge {
  bool get isEarned => count > 0;
}

/// BR-18: the earned ones, the latest first; on one's own profile ([isMine])
/// also those that are still to be earned, the easiest tier first.
List<ShowcaseBadge> showcase(
  List<Badge> badges,
  List<EarnedBadge> earned, {
  required bool isMine,
}) {
  final definitions = {for (final b in badges) b.id: b};
  final byBadge = <String, List<EarnedBadge>>{};
  for (final e in earned) {
    (byBadge[e.badgeId] ??= []).add(e);
  }
  final mine = <ShowcaseBadge>[];
  for (final MapEntry(key: id, value: awards) in byBadge.entries) {
    awards.sort((a, b) => _latestFirst(a.awardedAt, b.awardedAt));
    final (latest, definition) = (awards.first, definitions[id]);
    mine.add((
      id: id,
      name: definition?.name ?? latest.name,
      description: definition?.description,
      icon: definition?.icon ?? latest.icon,
      tier: definition?.tier ?? latest.tier,
      count: awards.length,
      lastAwardedAt: latest.awardedAt,
    ));
  }
  mine.sort((a, b) {
    final byDate = _latestFirst(a.lastAwardedAt, b.lastAwardedAt);
    return byDate != 0 ? byDate : a.id.compareTo(b.id);
  });
  if (!isMine) return mine;
  final missing =
      [
        for (final b in badges)
          if (!byBadge.containsKey(b.id)) b,
      ]..sort((a, b) {
        final byTier = a.tier.index.compareTo(b.tier.index);
        return byTier != 0 ? byTier : a.id.compareTo(b.id);
      });
  return [
    ...mine,
    for (final b in missing)
      (
        id: b.id,
        name: b.name,
        description: b.description,
        icon: b.icon,
        tier: b.tier,
        count: 0,
        lastAwardedAt: null,
      ),
  ];
}

int _latestFirst(DateTime? a, DateTime? b) =>
    (b?.millisecondsSinceEpoch ?? 0).compareTo(a?.millisecondsSinceEpoch ?? 0);
