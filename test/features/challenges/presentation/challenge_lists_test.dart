import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/home/presentation/home_screen.dart';

import '../../../helpers/pump_app.dart';
import '../challenge_samples.dart';
import 'challenge_app.dart';

void main() {
  late Fakes fakes;
  setUp(() => fakes = fakesWithFriends());

  final active = challenge(id: 'a1', status: ChallengeStatus.active);
  final frozen = challenge(id: 'f1', status: ChallengeStatus.frozen);
  final pending = challenge(id: 'p1');
  final draft = challenge(id: 'd1', status: ChallengeStatus.draft);

  group('S08', () {
    testWidgets('the tabs split what the streams deliver', (tester) async {
      fakes.challenges
        ..current.emit([active, frozen, pending])
        ..drafts.emit([draft])
        ..pendingInvites.emit([
          invite(
            'u1',
            inviterId: 'u2',
            challengeId: 'i1',
            role: ChallengeRole.moderator,
          ),
        ])
        ..finishedPages = [
          Success([challenge(id: 'x1', status: ChallengeStatus.cancelled)]),
        ];
      final l10n = await tester.openApp('/challenges', fakes);
      expect(tester.byKey('challenge-a1'), findsOne);
      expect(tester.byKey('challenge-f1'), findsOne);
      expect(tester.byKey('challenge-p1'), findsNothing);

      await tester.tapKey('challenges-pending-tab');
      expect(tester.byKey('challenge-p1'), findsOne);
      expect(tester.byKey('challenge-d1'), findsOne);
      expect(tester.byKey('invite-i1'), findsOne);
      expect(find.text(l10n.inviteAsModerator), findsOne);
      expect(find.text(l10n.inviteFrom('Bora')), findsOne);

      await tester.tapKey('challenges-finished-tab');
      expect(tester.byKey('challenge-x1'), findsOne);
      expect(find.text(l10n.statusCancelled), findsOne);
      expect(find.text(l10n.challengesEnd), findsOne);
    });

    testWidgets('empty: every tab says so', (tester) async {
      final l10n = await tester.openApp('/challenges', fakes);
      expect(find.text(l10n.challengesActiveEmptyTitle), findsOne);
      await tester.tapKey('challenges-pending-tab');
      expect(find.text(l10n.challengesPendingEmptyTitle), findsOne);
      expect(find.text(l10n.challengeCreate), findsOne);
      await tester.tapKey('challenges-finished-tab');
      expect(find.text(l10n.challengesFinishedEmptyTitle), findsOne);
    });

    testWidgets('an error can be retried', (tester) async {
      fakes.challenges.current.fail(const Failure.network());
      final l10n = await tester.openApp('/challenges', fakes);
      expect(find.text(l10n.errorNetwork), findsOne);
      fakes.challenges.current.emit([active]);
      await tester.tap(find.text(l10n.retry));
      await tester.settle();
      expect(tester.byKey('challenge-a1'), findsOne);
    });

    testWidgets('finished challenges load page by page', (tester) async {
      List<Challenge> page(String prefix) => [
        for (var i = 0; i < 20; i++)
          challenge(id: '$prefix$i', status: ChallengeStatus.completed),
      ];
      fakes.challenges.finishedPages = [
        Success(page('a')),
        const Err(Failure.network()),
      ];
      final l10n = await tester.openApp('/challenges', fakes);
      await tester.tapKey('challenges-finished-tab');
      expect(fakes.challenges.calls, isNot(contains('finished:1')));

      final list = find.descendant(
        of: find.byKey(const PageStorageKey('challenges-finished')),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('finished-retry')),
        500,
        scrollable: list,
      );
      // The rows that are there stay.
      expect(tester.byKey('challenge-a19'), findsOne);
      expect(find.text(l10n.errorNetwork), findsOne);

      fakes.challenges.finishedPages[1] = Success([
        challenge(id: 'last', status: ChallengeStatus.completed),
      ]);
      await tester.tapKey('finished-retry');
      await tester.scrollUntilVisible(
        find.text(l10n.challengesEnd),
        300,
        scrollable: list,
      );
      expect(tester.byKey('challenge-last'), findsOne);
    });

    testWidgets('a failed refresh says so and keeps the list', (tester) async {
      fakes.challenges.finishedPages = [
        Success([challenge(id: 'x1', status: ChallengeStatus.completed)]),
      ];
      final l10n = await tester.openApp('/challenges', fakes);
      await tester.tapKey('challenges-finished-tab');
      fakes.challenges.finishedPages = [const Err(Failure.network())];
      await tester.fling(
        tester.byKey('challenge-x1'),
        const Offset(0, 400),
        1000,
      );
      await tester.settle();
      expect(tester.takeException(), isNull);
      expect(find.text(l10n.errorNetwork), findsOne);
      expect(tester.byKey('challenge-x1'), findsOne);
    });

    testWidgets('large tab labels are not cut off', (tester) async {
      tester.useLargeText();
      final l10n = await tester.openApp('/challenges', fakes);
      final label = tester.renderObject<RenderBox>(
        find.text(l10n.challengesTabPending),
      );
      expect(
        label.size.width,
        greaterThanOrEqualTo(label.getMaxIntrinsicWidth(double.infinity)),
      );
    });

    testWidgets('fits at 200% text size', (tester) async {
      tester.useLargeText();
      fakes.challenges
        ..current.emit([active, pending])
        ..pendingInvites.emit([invite('u1', inviterId: 'u2')]);
      await tester.openApp('/challenges', fakes);
      await tester.tapKey('challenges-pending-tab');
      expect(tester.takeException(), isNull);
    });
  });

  group('S07', () {
    testWidgets('invites, active and the next three to start', (tester) async {
      fakes.challenges
        ..current.emit([
          active,
          for (var i = 1; i <= 4; i++) challenge(id: 'p$i'),
        ])
        ..pendingInvites.emit([
          invite('u1', inviterId: 'u2', challengeId: 'i1'),
        ]);
      tester.view.physicalSize = const Size(1200, 4000);
      addTearDown(tester.view.reset);
      final l10n = await tester.openApp('/home', fakes);
      expect(find.text(l10n.sectionInvitesCount(1)), findsOne);
      expect(tester.byKey('challenge-a1'), findsOne);
      expect(tester.byKey('challenge-p3'), findsOne);
      expect(tester.byKey('challenge-p4'), findsNothing);
    });

    testWidgets('empty: both ways to a first challenge', (tester) async {
      final l10n = await tester.openApp('/home', fakes);
      expect(find.text(l10n.homeEmptyTitle), findsOne);
      await tester.tap(find.text(l10n.challengeJoinWithCode));
      await tester.settle();
      expect(tester.byKey('join'), findsOne);
    });

    testWidgets('an error instead of a half list', (tester) async {
      fakes.challenges.current.fail(const Failure.network());
      final l10n = await tester.openApp('/home', fakes);
      expect(find.text(l10n.errorNetwork), findsOne);
    });

    testWidgets('a skeleton while loading', (tester) async {
      fakes.challenges.current.clear();
      final (auth, users) = signedIn();
      await tester.pumpScreen(
        const HomeScreen(),
        auth: auth,
        users: users,
        fakes: fakes,
      );
      await tester.settle();
      expect(find.byType(Skeleton), findsWidgets);
    });
  });

  testWidgets('S19 lists challenges together, and nothing without them', (
    tester,
  ) async {
    fakes.challenges.current.emit([active]);
    final l10n = await tester.openApp('/users/u2', fakes);
    await tester.scrollUntilVisible(
      tester.byKey('challenge-a1'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text(l10n.sectionShared), findsOne);

    goTo(tester, '/users/u3');
    await tester.settle();
    expect(find.text(l10n.sectionShared), findsNothing);
  });
}
