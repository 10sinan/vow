import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';

import '../../../helpers/pump_app.dart';
import '../challenge_samples.dart';
import 'challenge_app.dart';

void main() {
  late Fakes fakes;
  setUp(() => fakes = fakesWithFriends());

  final members = [
    participant('u1', name: 'Ayşe'),
    participant('u2', name: 'Bora'),
    participant('mod', name: 'Hakan', role: ChallengeRole.moderator),
  ];

  Future<void> menu(WidgetTester tester, String action) async {
    await tester.tapKey('challenge-menu');
    await tester.tapKey('challenge-$action');
  }

  testWidgets('pending: conditions, code, terms and people', (tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    addTearDown(tester.view.reset);
    fakes.challenges.put(challenge(), members: members);
    final l10n = await tester.openApp('/challenges/c1', fakes);
    expect(find.text('Sabah koşusu'), findsWidgets);
    expect(find.text(l10n.startConditions), findsOne);
    expect(find.bySemanticsLabel(RegExp(l10n.conditionMet)), findsNWidgets(2));
    expect(find.text('ABC234'), findsOne);
    expect(find.text('Uygulama ekranını göster'), findsOne);
    expect(find.text(l10n.penaltyPoints(5)), findsOne);
    expect(find.text('Hakan'), findsOne);
    expect(find.text(l10n.youLabel('Ayşe')), findsOne);
    expect(find.text(l10n.termsChangedTitle), findsNothing);
    expect(tester.byKey('moderator-needed'), findsNothing);
  });

  testWidgets('copies and shares the code', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    fakes.challenges.put(challenge(), members: members);
    final l10n = await tester.openApp('/challenges/c1', fakes);
    await tester.tapKey('invite-code-copy');
    expect(copied, 'ABC234');
    expect(find.text(l10n.inviteCodeCopied), findsOne);
    await tester.tapKey('invite-code-share');
    expect(fakes.shared, [l10n.inviteCodeMessage('Sabah koşusu', 'ABC234')]);
  });

  testWidgets('says what is missing and asks for a new moderator', (
    tester,
  ) async {
    fakes.challenges.put(
      challenge(moderatorAccepted: false, memberIds: ['u1']),
      members: [members.first],
      sent: [
        invite(
          'mod',
          role: ChallengeRole.moderator,
          status: InviteStatus.declined,
        ),
      ],
    );
    final l10n = await tester.openApp('/challenges/c1', fakes);
    expect(tester.byKey('moderator-needed'), findsOne);
    expect(find.text(l10n.moderatorWaiting), findsNothing);
    await tester.tap(find.text(l10n.moderatorNeededTitle).last);
    await tester.settle();
    // Straight to the step with the moderator.
    expect(
      find.text(l10n.wizardStepOf(4, 4, l10n.wizardStepModerator)),
      findsOne,
    );
  });

  testWidgets('a member with older terms sees that they changed', (
    tester,
  ) async {
    fakes.challenges.put(
      challenge(ownerId: 'u2', termsVersion: 2),
      members: members,
    );
    await tester.openApp('/challenges/c1', fakes);
    expect(tester.byKey('terms-changed'), findsOne);
  });

  testWidgets('cancelled: why, and nothing to do', (tester) async {
    for (final reason in [null, ...CancelReason.values]) {
      fakes.challenges.put(
        challenge(status: ChallengeStatus.cancelled, cancelReason: reason),
        members: members,
      );
      final l10n = await tester.openApp('/challenges/c1', fakes);
      expect(
        find.text(switch (reason) {
          null => l10n.cancelReasonOther,
          CancelReason.moderatorMissing => l10n.cancelReasonModerator,
          CancelReason.notEnoughPlayers => l10n.cancelReasonPlayers,
          CancelReason.ownerDeleted => l10n.cancelReasonOwner,
          CancelReason.moderation => l10n.cancelReasonModeration,
        }),
        findsOne,
      );
      expect(tester.byKey('challenge-menu'), findsNothing);
      expect(tester.byKey('invite-code'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('between the start and the scheduler', (tester) async {
    final started = sampleSettings.copyWith(
      firstDay: sampleSettings.firstDay.addDays(-3),
    );
    fakes.challenges.put(challenge(settings: started), members: members);
    final l10n = await tester.openApp('/challenges/c1', fakes);
    expect(find.text(l10n.startingSoon), findsOne);
    expect(tester.byKey('invite-code'), findsNothing);
    await tester.tapKey('challenge-menu');
    expect(tester.byKey('challenge-cancel'), findsOne);
    expect(tester.byKey('challenge-edit'), findsNothing);
  });

  testWidgets('cancelling asks first and is logged', (tester) async {
    fakes.challenges.put(challenge(), members: members);
    final l10n = await tester.openApp('/challenges/c1', fakes);
    await menu(tester, 'cancel');
    expect(find.text(l10n.challengeCancelTitle), findsOne);
    await tester.tap(find.text(l10n.cancel));
    await tester.settle();
    expect(fakes.challenges.calls, isNot(contains('cancel:c1')));

    await menu(tester, 'cancel');
    await tester.tapKey('confirm-action');
    expect(fakes.challenges.calls, contains('cancel:c1'));
    expect(fakes.analytics.events, contains('challenge_cancelled'));
    expect(find.text(l10n.challengeCancelled), findsOne);
  });

  testWidgets('deleting a draft closes it and is not a cancellation', (
    tester,
  ) async {
    fakes.challenges
      ..put(challenge(status: ChallengeStatus.draft, inviteCode: null))
          // Drafts have no members to load.
          ..participants['c1']!
          .clear();
    final l10n = await tester.openApp('/challenges/c1', fakes);
    expect(find.text(l10n.draftBody), findsOne);
    await menu(tester, 'deleteDraft');
    expect(find.text(l10n.draftDeleteTitle), findsOne);
    await tester.tapKey('confirm-action');
    expect(fakes.challenges.calls, contains('cancel:c1'));
    expect(fakes.analytics.events, isNot(contains('challenge_cancelled')));
    expect(tester.byKey('challenges'), findsOne);
  });

  testWidgets('a draft closes even if its new status arrives first', (
    tester,
  ) async {
    fakes.challenges.put(challenge(status: ChallengeStatus.draft));
    await tester.openApp('/challenges/c1', fakes);
    await menu(tester, 'deleteDraft');
    fakes.challenges.pending = Completer();
    await tester.tapKey('confirm-action');
    fakes.challenges.participants['c1']!.clear();
    fakes.challenges
        .live('c1')
        .emit(challenge(status: ChallengeStatus.cancelled));
    await tester.settle();
    expect(tester.byKey('challenge-menu'), findsNothing);
    fakes.challenges.pending!.complete();
    await tester.settle();
    expect(tester.byKey('challenges'), findsOne);
  });

  testWidgets('answering from the summary goes back to it, once', (
    tester,
  ) async {
    final asked = invite('u1', inviterId: 'u2', role: ChallengeRole.moderator);
    fakes.challenges
      ..current.emit([challenge(ownerId: 'u2')])
      ..put(challenge(ownerId: 'u2'), members: members)
      ..pendingInvites.emit([asked])
      ..previewResult = Success(
        preview(inviteRole: ChallengeRole.moderator, isMember: true),
      );
    await tester.openApp('/challenges', fakes);
    await tester.tapKey('challenges-pending-tab');
    await tester.tapKey('challenge-c1');
    await tester.tap(
      find.descendant(
        of: tester.byKey('invite-open'),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.settle();
    await tester.tapKey('preview-accept');
    expect(tester.byKey('challenge-preview'), findsNothing);
    expect(tester.byKey('challenge'), findsOne);
    await tester.tap(find.byType(BackButton));
    await tester.settle();
    expect(tester.byKey('challenge'), findsNothing);
    expect(tester.byKey('challenges'), findsOne);
  });

  testWidgets('leaving explains the difference and closes the screen', (
    tester,
  ) async {
    fakes.challenges.put(
      challenge(ownerId: 'u2', status: ChallengeStatus.active),
      members: members,
    );
    final l10n = await tester.openApp('/challenges/c1', fakes);
    await menu(tester, 'leave');
    expect(find.text(l10n.challengeLeaveActiveBody), findsOne);
    await tester.tapKey('confirm-action');
    expect(fakes.challenges.calls, contains('leave:c1'));
    expect(fakes.analytics.events, contains('challenge_left'));
    expect(fakes.analytics.parameters.last, {'status': 'active'});
    expect(tester.byKey('challenges'), findsOne);
  });

  testWidgets('leaving closes the screen even if the access ends first', (
    tester,
  ) async {
    fakes.challenges.put(challenge(ownerId: 'u2'), members: members);
    await tester.openApp('/challenges/c1', fakes);
    await menu(tester, 'leave');
    fakes.challenges.pending = Completer();
    await tester.tapKey('confirm-action');
    fakes.challenges.live('c1').fail(const Failure.permission());
    await tester.settle();
    fakes.challenges.pending!.complete();
    await tester.settle();
    expect(tester.byKey('challenges'), findsOne);
  });

  testWidgets('a failed action keeps the screen and says why', (tester) async {
    fakes.challenges
      ..put(challenge(ownerId: 'u2'), members: members)
      ..failures.add(const Failure.challenge(ChallengeErrorCode.notOpen));
    final l10n = await tester.openApp('/challenges/c1', fakes);
    await menu(tester, 'leave');
    expect(find.text(l10n.challengeLeavePendingBody), findsOne);
    await tester.tapKey('confirm-action');
    expect(find.text(l10n.errorChallengeNotOpen), findsOne);
    expect(tester.byKey('challenge'), findsOne);
  });

  testWidgets('the owner removes a player, but neither moderator nor self', (
    tester,
  ) async {
    fakes.challenges.put(challenge(), members: members);
    final l10n = await tester.openApp('/challenges/c1', fakes);
    await tester.scrollUntilVisible(
      tester.byKey('remove-u2'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(tester.byKey('remove-u1'), findsNothing);
    expect(tester.byKey('remove-mod'), findsNothing);
    await tester.tapKey('remove-u2');
    expect(find.text(l10n.playerRemoveBody('Bora')), findsOne);
    await tester.tapKey('confirm-action');
    expect(fakes.challenges.calls, contains('remove:c1:u2'));
  });

  testWidgets('left and deleted people stay, removed ones do not', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 6000);
    addTearDown(tester.view.reset);
    fakes.challenges.put(
      challenge(status: ChallengeStatus.active),
      members: [
        ...members,
        participant('u3', name: 'Can', status: ParticipantStatus.left),
        participant('u4', name: 'Deniz', status: ParticipantStatus.removed),
        const ChallengeParticipant(
          userId: 'u5',
          role: ChallengeRole.player,
          status: ParticipantStatus.left,
        ),
      ],
    );
    final l10n = await tester.openApp('/challenges/c1', fakes);
    expect(find.text('Can'), findsOne);
    expect(find.text(l10n.participantLeft), findsNWidgets(2));
    expect(find.text('Deniz'), findsNothing);
    expect(find.text(l10n.deletedUser), findsOne);
  });

  testWidgets('losing access while the screen is open', (tester) async {
    fakes.challenges.put(challenge(ownerId: 'u2'), members: members);
    final l10n = await tester.openApp('/challenges/c1', fakes);
    fakes.challenges.participants['c1']!.fail(const Failure.permission());
    fakes.challenges.live('c1').fail(const Failure.permission());
    await tester.settle();
    expect(find.text(l10n.challengeNoAccess), findsOne);
    expect(tester.byKey('challenge-menu'), findsNothing);
    await tester.tap(find.text(l10n.goBack));
    await tester.settle();
    expect(tester.byKey('challenges'), findsOne);
  });

  testWidgets('loading, then an error with retry', (tester) async {
    final l10n = await tester.openApp('/challenges/c1', fakes);
    expect(find.byType(Skeleton), findsWidgets);
    fakes.challenges.live('c1').fail(const Failure.network());
    await tester.settle();
    expect(find.text(l10n.errorNetwork), findsOne);
    fakes.challenges.put(challenge(), members: members);
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(find.text(l10n.startConditions), findsOne);
  });

  testWidgets('fits at 200% text size', (tester) async {
    tester.useLargeText();
    fakes.challenges.put(
      challenge(moderatorAccepted: false, termsVersion: 2),
      members: members,
    );
    await tester.openApp('/challenges/c1', fakes);
    await tester.scrollUntilVisible(
      tester.byKey('challenge-invite'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows times on the own clock too if it differs', (tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    addTearDown(tester.view.reset);
    final berlin = sampleSettings.copyWith(timezone: 'Europe/London');
    fakes.challenges.put(challenge(settings: berlin), members: members);
    final l10n = await tester.openApp('/challenges/c1', fakes);
    expect(
      find.text(l10n.yourTime(l10n.timeRange('08:00', l10n.nextDay('02:59')))),
      findsOne,
    );
    expect(find.textContaining('11 Oca 03:00'), findsOne);
  });
}
