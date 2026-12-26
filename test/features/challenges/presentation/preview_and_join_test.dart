import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';

import '../../../helpers/pump_app.dart';
import '../challenge_samples.dart';
import 'challenge_app.dart';

void main() {
  late Fakes fakes;
  setUp(() => fakes = fakesWithFriends());

  void challengeExists() => fakes.challenges.put(
    challenge(ownerId: 'u2'),
    members: [participant('u1'), participant('u2')],
  );

  testWidgets('a code is checked, cleaned up and previewed', (tester) async {
    fakes.challenges.previewResult = Success(preview());
    final l10n = await tester.openApp('/join', fakes);
    await tester.enterText(tester.byKey('join-code'), 'ab');
    await tester.tapKey('join-submit');
    expect(find.text(l10n.joinCodeInvalid), findsOne);

    await tester.enterText(tester.byKey('join-code'), ' abc 234 ');
    await tester.tapKey('join-submit');
    expect(fakes.challenges.calls, contains('previewCode:ABC234'));
    expect(tester.byKey('challenge-preview'), findsOne);
  });

  testWidgets('shows what one agrees to, then joins', (tester) async {
    fakes.challenges.previewResult = Success(preview(termsVersion: 3));
    challengeExists();
    final l10n = await tester.openApp('/join/ABC234', fakes);
    expect(find.text('Sabah koşusu'), findsOne);
    expect(find.text(l10n.challengePlayersOf(2, 10)), findsOne);
    expect(tester.byKey('preview-decline'), findsNothing);
    await tester.tapKey('preview-accept');
    expect(fakes.challenges.calls, contains('join:ABC234:3'));
    expect(tester.byKey('challenge'), findsOne);
    expect(fakes.analytics.events, contains('challenge_joined'));
    expect(fakes.analytics.parameters.last, {
      'method': 'code',
      'role': 'player',
    });
  });

  testWidgets('changed terms are shown again before joining', (tester) async {
    fakes.challenges
      ..previewResult = Success(preview())
      ..failures.add(const Failure.challenge(ChallengeErrorCode.termsChanged));
    final l10n = await tester.openApp('/invites/c1', fakes);
    fakes.challenges.previewResult = Success(
      preview(
        termsVersion: 2,
        settings: sampleSettings.copyWith(rules: 'Yeni kural'),
      ),
    );
    await tester.tapKey('preview-accept');
    expect(find.text(l10n.errorTermsChanged), findsOne);
    expect(find.text('Yeni kural'), findsOne);
    challengeExists();
    await tester.tapKey('preview-accept');
    expect(fakes.challenges.calls, contains('accept:c1:2'));
    expect(tester.byKey('challenge'), findsOne);
  });

  testWidgets('a full challenge says so', (tester) async {
    fakes.challenges.previewResult = Success(
      preview(participantCount: 10, inviteRole: ChallengeRole.player),
    );
    final l10n = await tester.openApp('/invites/c1', fakes);
    expect(find.text(l10n.errorChallengeFull), findsOne);
    await tester.tapKey('preview-accept');
    expect(
      fakes.challenges.calls.where((c) => c.startsWith('accept')),
      isEmpty,
    );
  });

  testWidgets('moderating takes no seat', (tester) async {
    fakes.challenges.previewResult = Success(
      preview(participantCount: 10, inviteRole: ChallengeRole.moderator),
    );
    final l10n = await tester.openApp('/invites/c1', fakes);
    expect(find.text(l10n.errorChallengeFull), findsNothing);
    expect(find.text(l10n.previewAcceptModerator), findsOne);
    challengeExists();
    await tester.tapKey('preview-accept');
    expect(fakes.analytics.parameters.last, {
      'method': 'invite',
      'role': 'moderator',
    });
  });

  testWidgets('declining asks first', (tester) async {
    fakes.challenges.previewResult = Success(
      preview(inviteRole: ChallengeRole.player),
    );
    final l10n = await tester.openApp('/invites/c1', fakes);
    await tester.tapKey('preview-decline');
    expect(find.text(l10n.previewDeclineTitle), findsOne);
    await tester.tapKey('confirm-action');
    expect(fakes.challenges.calls, contains('decline:c1:player'));
    expect(fakes.analytics.events, contains('challenge_invite_declined'));
    expect(tester.byKey('challenges'), findsOne);
  });

  testWidgets('an invite to moderate can be declined after the end', (
    tester,
  ) async {
    fakes.challenges
      ..pendingInvites.emit([invite('u1', role: ChallengeRole.moderator)])
      ..previewResult = const Err(
        Failure.challenge(ChallengeErrorCode.notOpen),
      );
    final l10n = await tester.openApp('/invites/c1', fakes);
    expect(find.text(l10n.errorChallengeNotOpen), findsOne);
    await tester.tap(find.text(l10n.previewDecline));
    await tester.settle();
    await tester.tapKey('confirm-action');
    expect(fakes.challenges.calls, contains('decline:c1:moderator'));
    expect(tester.byKey('challenges'), findsOne);
  });

  testWidgets('a member goes to the summary', (tester) async {
    fakes.challenges.previewResult = Success(preview(isMember: true));
    challengeExists();
    await tester.openApp('/join/ABC234', fakes);
    expect(tester.byKey('challenge'), findsOne);
    expect(tester.byKey('challenge-preview'), findsNothing);
  });

  testWidgets('an answer that got lost opens the summary without a word', (
    tester,
  ) async {
    fakes.challenges
      ..previewResult = Success(preview())
      ..failures.add(const Failure.challenge(ChallengeErrorCode.alreadyMember));
    challengeExists();
    final l10n = await tester.openApp('/join/ABC234', fakes);
    await tester.tapKey('preview-accept');
    expect(tester.byKey('challenge'), findsOne);
    expect(find.text(l10n.errorAlreadyMember), findsNothing);
  });

  testWidgets('whoever is asked to moderate gets that invite', (tester) async {
    fakes.challenges.previewResult = Success(
      preview(inviteRole: ChallengeRole.moderator),
    );
    await tester.openApp('/join/ABC234', fakes);
    expect(fakes.challenges.calls, contains('previewInvite:c1'));
    expect(tester.byKey('preview-decline'), findsOne);
  });

  testWidgets('the server sends a code user to the moderator invite', (
    tester,
  ) async {
    fakes.challenges
      ..previewResult = Success(preview())
      ..failures.add(
        const Failure.challenge(ChallengeErrorCode.useModeratorInvite),
      );
    await tester.openApp('/join/ABC234', fakes);
    fakes.challenges.previewResult = Success(
      preview(inviteRole: ChallengeRole.moderator),
    );
    await tester.tapKey('preview-accept');
    expect(fakes.challenges.calls, contains('previewInvite:c1'));
  });

  testWidgets('no such code: the reason and the way back', (tester) async {
    fakes.challenges.previewResult = const Err(
      Failure.challenge(ChallengeErrorCode.invalidCode),
    );
    final l10n = await tester.openApp('/join/ABC234', fakes);
    expect(find.text(l10n.errorInvalidCode), findsOne);
    expect(find.text(l10n.retry), findsNothing);
    await tester.tap(find.text(l10n.goBack));
    await tester.settle();
    expect(tester.byKey('challenges'), findsOne);
  });

  testWidgets('loading, then offline with retry', (tester) async {
    final l10n = await tester.openApp('/join/ABC234', fakes);
    expect(find.byType(Skeleton), findsWidgets);
    fakes.challenges.previewResult = const Err(Failure.network());
    goTo(tester, '/invites/c1');
    await tester.settle();
    expect(find.text(l10n.errorNetwork), findsOne);
    fakes.challenges.previewResult = Success(preview());
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(find.text('Sabah koşusu'), findsOne);
  });

  testWidgets('the button works once', (tester) async {
    fakes.challenges
      ..previewResult = Success(preview())
      ..pending = Completer();
    challengeExists();
    await tester.openApp('/join/ABC234', fakes);
    await tester.tapKey('preview-accept');
    await tester.tapKey('preview-accept');
    fakes.challenges.pending!.complete();
    await tester.settle();
    expect(
      fakes.challenges.calls.where((c) => c.startsWith('join')),
      hasLength(1),
    );
  });

  testWidgets('fits at 200% text size', (tester) async {
    tester.useLargeText();
    fakes.challenges.previewResult = Success(
      preview(
        inviteRole: ChallengeRole.moderator,
        settings: sampleSettings.copyWith(allowModeratorAsPlayer: true),
        participantCount: 10,
      ),
    );
    await tester.openApp('/invites/c1', fakes);
    expect(tester.byKey('preview-accept'), findsOne);
    expect(tester.takeException(), isNull);
  });
}
