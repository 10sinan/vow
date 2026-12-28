import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/comments/domain/entities/comment.dart';
import 'package:vow/features/comments/domain/services/comment_rules.dart';

import '../../checkins/check_in_samples.dart';

void main() {
  const theirs = Comment(id: 'k1', authorId: 'u2', text: 'Harika');

  test('BR-01: 1 to 300 characters, not only spaces', () {
    expect(CommentText.isValid(''), isFalse);
    expect(CommentText.isValid('  \n '), isFalse);
    expect(CommentText.isValid(' a '), isTrue);
    expect(CommentText.isValid(' ${'a' * 300} '), isTrue);
    expect(CommentText.isValid('a' * 301), isFalse);
    expect(CommentText.normalize(' a '), 'a');
  });

  group('commentActions (§6.3)', () {
    for (final status in ChallengeStatus.values) {
      test('are open while the challenge is ${status.name}', () {
        final challenge = activeChallenge(status: status);
        expect(commentActions(theirs, challenge, me: 'u2'), {
          CommentAction.delete,
        });
        expect(commentActions(theirs, challenge, me: 'u1'), {
          CommentAction.report,
        });
        expect(commentActions(theirs, challenge, me: 'mod'), {
          CommentAction.hide,
          CommentAction.report,
        });
      });
    }

    test('a moderator who has not accepted hides nothing', () {
      final challenge = activeChallenge(moderatorAccepted: false);
      expect(
        commentActions(theirs, challenge, me: 'mod'),
        isNot(contains(CommentAction.hide)),
      );
    });

    test('the moderator deletes their own, and does not hide it', () {
      const own = Comment(id: 'k2', authorId: 'mod', text: 'x');
      expect(commentActions(own, activeChallenge(), me: 'mod'), {
        CommentAction.delete,
      });
    });

    test('nothing for somebody else', () {
      expect(commentActions(theirs, activeChallenge(), me: 'zed'), isEmpty);
    });
  });

  test('canComment: members, active or completed (BR-02)', () {
    for (final status in ChallengeStatus.values) {
      final challenge = activeChallenge(status: status);
      expect(
        canComment(challenge, me: 'u1'),
        status == ChallengeStatus.active || status == ChallengeStatus.completed,
      );
      expect(canComment(challenge, me: 'zed'), isFalse);
    }
  });
}
