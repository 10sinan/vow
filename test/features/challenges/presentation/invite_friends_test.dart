import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../challenge_samples.dart';
import 'challenge_app.dart';

void main() {
  late Fakes fakes;
  setUp(() => fakes = fakesWithFriends());

  final owner = [participant('u1')];

  testWidgets('invites a friend and withdraws an invite', (tester) async {
    fakes.challenges.put(
      challenge(memberIds: ['u1']),
      members: owner,
      sent: [
        invite('u3'),
        invite('mod', role: ChallengeRole.moderator),
      ],
    );
    final l10n = await tester.openApp('/challenges/c1/invite', fakes);
    expect(find.text(l10n.inviteStatePending), findsOne);
    expect(find.text(l10n.inviteStateModerator), findsOne);
    // The moderator is replaced, not withdrawn.
    expect(tester.byKey('withdraw-mod'), findsNothing);

    await tester.tapKey('invite-u2');
    expect(fakes.challenges.calls, contains('invite:c1:u2'));
    expect(find.text(l10n.inviteSent), findsOne);
    await tester.tapKey('withdraw-u3');
    expect(fakes.challenges.calls, contains('withdraw:c1:u3'));
  });

  testWidgets('a refusal is explained in the row', (tester) async {
    fakes.challenges
      ..put(challenge(memberIds: ['u1']), members: owner)
      ..inviteOutcome = {'u2': ChallengeErrorCode.notFriends};
    final l10n = await tester.openApp('/challenges/c1/invite', fakes);
    await tester.tapKey('invite-u2');
    expect(find.text(l10n.errorNotFriends), findsOne);
    expect(find.text(l10n.inviteSent), findsNothing);
  });

  testWidgets('no button for those who declined or were asked three times', (
    tester,
  ) async {
    fakes.challenges.put(
      challenge(memberIds: ['mod', 'u1']),
      members: [
        ...owner,
        participant('mod', role: ChallengeRole.moderator),
      ],
      sent: [
        invite(
          'u2',
          status: InviteStatus.declined,
          declinedRoles: [ChallengeRole.player],
        ),
        invite('u3', status: InviteStatus.expired, sendCount: 3),
      ],
    );
    final l10n = await tester.openApp('/challenges/c1/invite', fakes);
    expect(find.text(l10n.inviteStateDeclined), findsOne);
    expect(find.text(l10n.inviteStateLimit), findsOne);
    expect(find.text(l10n.inviteStateJoined), findsOne);
    expect(tester.byKey('invite-u2'), findsNothing);
    expect(tester.byKey('invite-u3'), findsNothing);
  });

  testWidgets('declining to moderate leaves room to play', (tester) async {
    fakes.challenges.put(
      challenge(memberIds: ['u1']),
      members: owner,
      sent: [
        invite(
          'u2',
          status: InviteStatus.declined,
          declinedRoles: [ChallengeRole.moderator],
        ),
      ],
    );
    await tester.openApp('/challenges/c1/invite', fakes);
    expect(tester.byKey('invite-u2'), findsOne);
  });

  testWidgets('nobody left: the code remains', (tester) async {
    fakes.friendships.records = [friendshipWith('u2')];
    fakes.challenges.put(challenge(), members: [...owner, participant('u2')]);
    final l10n = await tester.openApp('/challenges/c1/invite', fakes);
    expect(find.text(l10n.inviteEmptyTitle), findsOne);
    expect(tester.byKey('invite-code'), findsOne);
  });

  testWidgets('loading, then an error with retry', (tester) async {
    final l10n = await tester.openApp('/challenges/c1/invite', fakes);
    expect(find.byType(Skeleton), findsWidgets);
    fakes.challenges.live('c1').emit(challenge());
    fakes.challenges.participants['c1']!.emit(owner);
    fakes.challenges.invites['c1']!.fail(const Failure.network());
    await tester.settle();
    expect(find.text(l10n.errorNetwork), findsOne);
    fakes.challenges.put(challenge(), members: owner);
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(tester.byKey('invite-u2'), findsOne);
  });

  testWidgets('only the owner of a pending challenge', (tester) async {
    fakes.challenges.put(
      challenge(status: ChallengeStatus.active),
      members: owner,
    );
    final l10n = await tester.openApp('/challenges/c1/invite', fakes);
    expect(find.text(l10n.errorChallengeNotOpen), findsOne);
    fakes.challenges.live('c1').fail(const Failure.permission());
    await tester.settle();
    expect(find.text(l10n.challengeNoAccess), findsOne);
  });

  testWidgets('fits at 200% text size', (tester) async {
    tester.useLargeText();
    fakes.challenges.put(challenge(), members: owner, sent: [invite('u3')]);
    await tester.openApp('/challenges/c1/invite', fakes);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nobody left fits at 200% text size too', (tester) async {
    tester.useLargeText();
    fakes.friendships.records = const [];
    fakes.challenges.put(challenge(), members: owner);
    await tester.openApp('/challenges/c1/invite', fakes);
    expect(tester.takeException(), isNull);
  });
}
