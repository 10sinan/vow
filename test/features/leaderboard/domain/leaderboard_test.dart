import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/leaderboard/domain/services/leaderboard.dart';

/// Also run by the server (functions/src/domain/result.test.ts).
final List<Map<String, dynamic>> samples = (jsonDecode(
  File('test/fixtures/rankings.json').readAsStringSync(),
) as List).cast<Map<String, dynamic>>();

ChallengeParticipant player(
  String uid, {
  int score = 0,
  int streak = 0,
  int approved = 0,
  int? rank,
  int joined = 0,
  ChallengeRole role = ChallengeRole.player,
  ParticipantStatus status = ParticipantStatus.active,
}) => ChallengeParticipant(
  userId: uid,
  role: role,
  status: status,
  score: score,
  longestStreak: streak,
  approvedCount: approved,
  rank: rank,
  joinedAt: DateTime.utc(2027, 1, 1, joined),
);

List<(String, int?)> table(Iterable<ChallengeParticipant> all) => [
  for (final row in leaderboard(all)) (row.player.userId, row.rank),
];

void main() {
  for (final s in samples) {
    test('${s['why']}', () {
      final players = [
        for (final p in (s['players'] as List).cast<Map<String, dynamic>>())
          ChallengeParticipant(
            userId: p['uid'] as String,
            role: ChallengeRole.player,
            status: ParticipantStatus.active,
            score: p['score'] as int,
            longestStreak: p['longestStreak'] as int,
            approvedCount: p['approvedCount'] as int,
            joinedAt: DateTime.parse(p['joinedAt'] as String),
          ),
      ];
      final expected = [
        for (final e in (s['expected'] as List).cast<Map<String, dynamic>>())
          (e['uid'] as String, e['rank'] as int),
      ];
      // In whatever order the records arrive.
      expect(table(players), expected);
      expect(table(players.reversed), expected);
    });
  }

  test('a finished challenge keeps the stored ranks', () {
    final all = [
      // Scores that would order them the other way round.
      player('b', score: 50, rank: 2),
      player('a', score: 10, rank: 1),
      player('c', score: 5, rank: 2, joined: 1),
    ];
    expect(table(all), [('a', 1), ('b', 2), ('c', 2)]);
  });

  test('who left is last and without a rank', () {
    final gone = player('gone', score: 100, status: ParticipantStatus.left);
    expect(table([gone, player('a'), player('b', score: 1)]), [
      ('b', 1),
      ('a', 2),
      ('gone', null),
    ]);
    expect(table([gone, player('a', rank: 1)]), [('a', 1), ('gone', null)]);
  });

  test('neither a moderator who does not play nor removed people', () {
    expect(
      table([
        player('a'),
        player('mod', role: ChallengeRole.moderator),
        player('out', status: ParticipantStatus.removed),
      ]),
      [('a', 1)],
    );
  });

  test('nobody, nothing', () => expect(leaderboard(const []), isEmpty));
}
