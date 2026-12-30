import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/admin/domain/services/moderation_rules.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';

import '../../../helpers/fakes.dart';
import '../../checkins/check_in_samples.dart';
import '../admin_samples.dart';

/// The same tables as in functions/src/domain/moderation.test.ts.
void main() {
  group('accountActions (BR-15, BR-16)', () {
    for (final (status, expected) in [
      (
        UserStatus.active,
        [AccountAction.warn, AccountAction.suspend, AccountAction.ban],
      ),
      (
        UserStatus.suspended,
        [AccountAction.suspend, AccountAction.ban, AccountAction.reinstate],
      ),
      (UserStatus.banned, [AccountAction.reinstate]),
    ]) {
      test('$status', () {
        final subject = appUser(uid: 'u2', status: status);
        expect(accountActions(subject, me: 'u1'), expected);
      });
    }

    test('nothing for oneself, another admin or a deleted account', () {
      expect(accountActions(appUser(), me: 'u1'), isEmpty);
      expect(accountActions(null, me: 'u1'), isEmpty);
      final admin = appUser(uid: 'u2').copyWith(globalRole: GlobalRole.admin);
      expect(accountActions(admin, me: 'u1'), isEmpty);
    });
  });

  group('contentActions (BR-12–BR-14)', () {
    test('a comment', () {
      List<ContentAction> of(CommentStatus status, {DateTime? checkInAt}) =>
          contentActions(
            CommentTarget(
              moderatedComment(status: status, checkInCreatedAt: checkInAt),
            ),
          );
      final written = moderatedComment().createdAt;
      expect(of(CommentStatus.visible), [ContentAction.remove]);
      expect(of(CommentStatus.deleted), isEmpty);
      expect(of(CommentStatus.hidden, checkInAt: written), [
        ContentAction.restore,
      ]);
      // Its check-in is gone, or another one took over the ID.
      expect(of(CommentStatus.hidden), isEmpty);
      expect(
        of(
          CommentStatus.hidden,
          checkInAt: written.add(const Duration(seconds: 1)),
        ),
        isEmpty,
      );
    });

    test('a check-in', () {
      List<ContentAction> of(CheckIn c) => contentActions(CheckInTarget(c));
      expect(of(checkIn()), [ContentAction.remove]);
      expect(of(checkIn(note: null)), [ContentAction.remove]);
      expect(of(checkIn(mediaIds: const [])), [ContentAction.remove]);
      expect(of(checkIn(note: null, mediaIds: const [])), isEmpty);
      expect(of(checkIn(status: CheckInStatus.missed)), isEmpty);
    });

    test('a profile', () {
      List<ContentAction> of({String? bio, String? photo, String? name}) =>
          contentActions(
            UserTarget(
              appUser(
                uid: 'u2',
                username: 'bora',
                displayName: name ?? 'bora',
                bio: bio,
                photoUrl: photo,
              ),
            ),
          );
      expect(of(), isEmpty);
      expect(of(name: 'Bora'), [ContentAction.remove]);
      expect(of(bio: 'x'), [ContentAction.remove]);
      expect(of(photo: 'https://x'), [ContentAction.remove]);
    });

    test('nothing of what is gone', () {
      expect(contentActions(const GoneTarget('u2')), isEmpty);
    });
  });

  test('whom a target is about', () {
    expect(UserTarget(appUser(uid: 'u2')).subjectId, 'u2');
    expect(CheckInTarget(checkIn(userId: 'u3')).subjectId, 'u3');
    expect(CommentTarget(moderatedComment()).subjectId, 'u2');
  });

  group('photosChangedSince (BR-09)', () {
    final c = checkIn(mediaIds: const ['p1', 'p2']);
    final before = reportedAt.subtract(const Duration(minutes: 1));
    final after = reportedAt.add(const Duration(minutes: 1));

    test('only photos that are still shown count', () {
      expect(photosChangedSince(c, {'p1': before}, reportedAt), isFalse);
      expect(
        photosChangedSince(c, {'p1': before, 'old': after}, reportedAt),
        isFalse,
      );
      expect(
        photosChangedSince(c, {'p1': before, 'p2': after}, reportedAt),
        isTrue,
      );
    });
  });

  group('ModerationDecision (BR-06)', () {
    test('a reason of 10 to 500 characters, only if something is done', () {
      const nothing = ModerationDecision();
      expect(nothing.doesNothing, isTrue);
      expect(nothing.isValid, isTrue);
      const warning = ModerationDecision(account: AccountAction.warn);
      expect(warning.doesNothing, isFalse);
      expect(warning.isValid, isFalse);
      expect(warning.copyWith(reason: ' ${'a' * 9}  ').isValid, isFalse);
      expect(warning.copyWith(reason: 'a' * 10).isValid, isTrue);
      expect(warning.copyWith(reason: 'a' * 500).isValid, isTrue);
      expect(warning.copyWith(reason: 'a' * 501).isValid, isFalse);
    });

    test('what cannot be taken back lightly is asked again (§9)', () {
      bool asks({
        ContentAction content = ContentAction.none,
        AccountAction account = AccountAction.none,
      }) => ModerationDecision(
        content: content,
        account: account,
      ).needsConfirmation;
      expect(asks(), isFalse);
      expect(asks(account: AccountAction.warn), isFalse);
      expect(asks(content: ContentAction.restore), isFalse);
      expect(asks(content: ContentAction.remove), isTrue);
      for (final a in [
        AccountAction.suspend,
        AccountAction.ban,
        AccountAction.reinstate,
      ]) {
        expect(asks(account: a), isTrue);
      }
    });
  });

  test('IDs a reporter made up are not looked up (§11)', () {
    for (final id in ['', 'a/b', '.', '..', '__x__', 'a' * 129]) {
      expect(canBeDocumentId(id), isFalse, reason: id);
    }
    expect(canBeDocumentId('c1_u2_20270113'), isTrue);
    expect(uidOfCheckIn('c1_u_2_20270113'), 'u_2');
    expect(uidOfCheckIn('c1_u2'), isNull);
    expect(uidOfCheckIn('c1_a/b_20270113'), isNull);
  });
}
