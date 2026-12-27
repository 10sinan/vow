import 'package:vow/features/challenges/domain/entities/challenge_member.dart';

/// `rank` is `null` for whoever left.
typedef LeaderboardRow = ({int? rank, ChallengeParticipant player});

/// The table from top to bottom (modules/leaderboard-penalties BR-15): a
/// finished challenge keeps its stored ranks, a running one is ranked here
/// the way the server will do it. Who left comes last; removed people and a
/// moderator who does not play are not listed.
List<LeaderboardRow> leaderboard(Iterable<ChallengeParticipant> all) {
  final players = [
    for (final p in all)
      if (p.role == ChallengeRole.player &&
          p.status != ParticipantStatus.removed)
        p,
  ];
  final active = players.where((p) => p.isActive).toList();
  // Only completion writes ranks.
  final isFinal = active.any((p) => p.rank != null);
  int compareResults(ChallengeParticipant a, ChallengeParticipant b) {
    if (isFinal) return (a.rank ?? 0).compareTo(b.rank ?? 0);
    for (final difference in [
      b.score - a.score,
      b.longestStreak - a.longestStreak,
      b.approvedCount - a.approvedCount,
    ]) {
      if (difference != 0) return difference;
    }
    return 0;
  }

  // Who joined first is listed first among equals.
  int compareListed(ChallengeParticipant a, ChallengeParticipant b) {
    final results = compareResults(a, b);
    if (results != 0) return results;
    final joined = switch ((a.joinedAt, b.joinedAt)) {
      (final x?, final y?) => x.compareTo(y),
      (null, null) => 0,
      (null, _) => 1,
      _ => -1,
    };
    return joined != 0 ? joined : a.userId.compareTo(b.userId);
  }

  active.sort(compareListed);
  final rows = <LeaderboardRow>[];
  for (var i = 0; i < active.length; i++) {
    final p = active[i];
    final rank = isFinal
        ? p.rank
        : i > 0 && compareResults(active[i - 1], p) == 0
        ? rows.last.rank
        : i + 1;
    rows.add((rank: rank, player: p));
  }
  return [
    ...rows,
    for (final p
        in players.where((p) => !p.isActive).toList()..sort((a, b) {
          final score = b.score.compareTo(a.score);
          return score != 0 ? score : a.userId.compareTo(b.userId);
        }))
      (rank: null, player: p),
  ];
}
