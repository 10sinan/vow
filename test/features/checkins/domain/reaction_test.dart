import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/checkins/data/models/check_in_dto.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/reaction.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';

import '../check_in_samples.dart';

void main() {
  group('canReact (badges-comments §6.3)', () {
    final theirs = checkIn(userId: 'u2');
    for (final status in ChallengeStatus.values) {
      final isOpen =
          status == ChallengeStatus.active ||
          status == ChallengeStatus.completed;
      test('${status.name}: $isOpen', () {
        final challenge = activeChallenge(status: status);
        expect(canReact(theirs, challenge, me: 'u1'), isOpen);
        expect(canReact(theirs, challenge, me: 'mod'), isOpen);
      });
    }

    test('also a missed day, not my own, not from outside', () {
      final challenge = activeChallenge();
      final missed = checkIn(userId: 'u2', status: CheckInStatus.missed);
      expect(canReact(missed, challenge, me: 'u1'), isTrue);
      expect(canReact(checkIn(), challenge, me: 'u1'), isFalse);
      expect(canReact(theirs, challenge, me: 'zed'), isFalse);
    });
  });

  group('counting', () {
    const all = {
      'u2': Reaction.clap,
      'u3': Reaction.fire,
      'mod': Reaction.clap,
    };

    test('per emoji, in a fixed order, without the ones nobody chose', () {
      expect(countReactions(all), {Reaction.fire: 1, Reaction.clap: 2});
      expect(countReactions(all).keys, [Reaction.fire, Reaction.clap]);
    });

    test('with mine set, changed and taken back', () {
      expect(withReaction(all, 'u1', Reaction.wow), {
        ...all,
        'u1': Reaction.wow,
      });
      expect(withReaction(all, 'u2', Reaction.fire)['u2'], Reaction.fire);
      expect(withReaction(all, 'u2', null).keys, ['u3', 'mod']);
    });
  });

  group('CheckInDto', () {
    const record = {
      'id': 'c1_u1_20270113',
      'challengeId': 'c1',
      'userId': 'u1',
      'dayKey': '20270113',
      'status': 'approved',
    };

    test('a record without reactions and comments', () {
      final c = CheckInDto.fromJson(record).toDomain();
      expect(c.reactions, isEmpty);
      expect(c.commentCount, 0);
    });

    test('leaves out reactions this version does not know', () {
      final c = CheckInDto.fromJson(const {
        ...record,
        'reactions': {'u2': 'fire', 'u3': 'heart'},
        'commentCount': 2,
      }).toDomain();
      expect(c.reactions, {'u2': Reaction.fire});
      expect(c.commentCount, 2);
    });
  });
}
