import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';
import 'package:vow/features/penalties/domain/services/penalty_rules.dart';

import '../../challenges/challenge_samples.dart';

/// Also run by the server (functions/src/domain/penalty.test.ts).
final List<Map<String, dynamic>> samples = (jsonDecode(
  File('test/fixtures/penalty_actions.json').readAsStringSync(),
) as List).cast<Map<String, dynamic>>();

const Map<PenaltyAction, String> _wire = {
  PenaltyAction.submitProof: 'submit_proof',
  PenaltyAction.complete: 'complete',
  PenaltyAction.waive: 'waive',
};

void main() {
  for (final s in samples) {
    test('${s['why']}', () {
      final p = s['penalty'] as Map<String, dynamic>;
      final c = s['challenge'] as Map<String, dynamic>;
      final me = s['me'] as Map<String, dynamic>;
      final uid = me['uid'] as String;
      final moderator = c['moderatorId'] as String;
      // The app tells who plays from the members of the challenge.
      final isPlayer = me['isPlayer'] as bool;
      final target = challenge(
        status: ChallengeStatus.parse(c['status'] as String),
        settings: sampleSettings.copyWith(
          moderatorId: moderator,
          allowModeratorAsPlayer: isPlayer && uid == moderator,
        ),
        moderatorAccepted: c['moderatorAccepted'] as bool,
        memberIds: [if (isPlayer || uid == moderator) uid],
      );
      final penalty = Penalty(
        id: 'x',
        challengeId: 'c1',
        userId: p['userId'] as String,
        checkInId: 'x',
        reason: PenaltyReason.missed,
        type: PenaltyType.values.byName(p['type'] as String),
        points: 5,
        status: PenaltyStatus.parse(p['status'] as String),
      );
      final actions = penaltyActions(
        penalty,
        target,
        me: uid,
        isAdmin: me['isAdmin'] as bool,
      );
      expect({for (final a in actions) _wire[a]}, {...s['actions'] as List});
    });
  }

  Penalty penalty({
    PenaltyStatus status = PenaltyStatus.pending,
    String checkInId = 'c1_u_1_20270112',
  }) => Penalty(
    id: checkInId,
    challengeId: 'c1',
    userId: 'u_1',
    checkInId: checkInId,
    reason: PenaltyReason.missed,
    type: PenaltyType.social,
    points: 0,
    status: status,
  );

  test('the day is that of the check-in', () {
    expect(penalty().day, CalendarDay(2027, 1, 12));
  });

  test('where a proof photo is stored', () {
    expect(
      penalty().photoPath('m1'),
      'penalties/c1/u_1/c1_u_1_20270112/m1.jpg',
    );
  });

  test('a state the app does not know allows nothing', () {
    expect(
      penaltyActions(
        penalty(status: PenaltyStatus.parse('new')),
        challenge(status: ChallengeStatus.active),
        me: 'mod',
      ),
      isEmpty,
    );
  });

  test('the last day on top, on one day by name (§8.3)', () {
    Penalty p(String userId, String day) => Penalty(
      id: 'c1_${userId}_$day',
      challengeId: 'c1',
      userId: userId,
      checkInId: 'c1_${userId}_$day',
      reason: PenaltyReason.missed,
      type: PenaltyType.points,
      points: 5,
      status: PenaltyStatus.applied,
    );
    const names = {'u1': 'Zeynep', 'u2': 'ayşe', 'u3': 'Bora'};
    final sorted = sortedPenalties([
      p('u1', '20270111'),
      p('u1', '20270112'),
      p('u3', '20270112'),
      p('u2', '20270112'),
    ], (uid) => names[uid]!);
    expect(sorted.map((p) => p.id), [
      'c1_u2_20270112',
      'c1_u3_20270112',
      'c1_u1_20270112',
      'c1_u1_20270111',
    ]);
  });
}
