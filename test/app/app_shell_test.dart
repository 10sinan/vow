import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/router/app_shell.dart';
import 'package:vow/features/auth/domain/entities/auth_user.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';

import '../features/challenges/challenge_samples.dart';
import '../features/challenges/presentation/challenge_app.dart';
import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

void main() {
  test('five items, four tabs', () {
    expect([for (var i = 0; i < 5; i++) branchOfItem(i)], [0, 1, null, 2, 3]);
    for (var branch = 0; branch < 4; branch++) {
      expect(branchOfItem(itemOfBranch(branch)), branch);
    }
  });

  testWidgets('every item opens its own tab', (tester) async {
    await tester.openApp('/home', Fakes());
    for (final (item, screen) in [
      ('nav-challenges', 'challenges'),
      ('nav-friends', 'friends'),
      ('nav-profile', 'profile'),
      ('nav-home', 'home'),
    ]) {
      await tester.tapKey(item);
      expect(tester.byKey(screen).hitTestable(), findsOne, reason: item);
    }
  });

  testWidgets('(+) opens a sheet and leaves the tab alone', (tester) async {
    await tester.openApp('/friends', Fakes());
    int selected() =>
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
    expect(selected(), 3);
    await tester.tapKey('nav-create');
    expect(tester.byKey('create-challenge'), findsOne);
    expect(selected(), 3);
    await tester.tapKey('join-with-code');
    expect(tester.byKey('join'), findsOne);
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(selected(), 3);

    await tester.tapKey('nav-create');
    await tester.tapKey('create-challenge');
    expect(tester.byKey('wizard'), findsOne);
  });

  testWidgets('open invites are counted on the tab', (tester) async {
    final fakes = Fakes();
    final l10n = await tester.openApp('/home', fakes);
    expect(find.bySemanticsLabel(RegExp('bekleyen davet')), findsNothing);
    fakes.challenges.pendingInvites.emit([
      invite('u1'),
      invite('u1', challengeId: 'c2'),
    ]);
    await tester.settle();
    expect(
      find.bySemanticsLabel(RegExp(l10n.pendingInvitesLabel(2))),
      findsWidgets,
    );
  });

  testWidgets('tabs keep their state', (tester) async {
    final fakes = Fakes();
    final l10n = await tester.openApp('/challenges', fakes);
    await tester.tapKey('challenges-pending-tab');
    await tester.tapKey('nav-home');
    await tester.tapKey('nav-challenges');
    expect(find.text(l10n.challengesPendingEmptyTitle).hitTestable(), findsOne);
  });

  testWidgets('signing out closes every challenge stream', (tester) async {
    final auth = FakeAuthRepository(initial: verifiedUser);
    final fakes = fakesWithFriends();
    fakes.challenges
      ..current.emit([challenge()])
      ..put(challenge(), members: [participant('u1')]);
    await tester.openApp('/home', fakes, auth: auth);
    await tester.tapKey('challenge-c1');
    expect(tester.byKey('challenge'), findsOne);
    await tester.tapKey('challenge-menu');
    await tester.tapKey('challenge-edit');
    expect(fakes.challenges.hasListeners, isTrue);
    expect(fakes.categories.live.hasListener, isTrue);

    auth.emit(null);
    await tester.settle();
    expect(fakes.challenges.hasListeners, isFalse);
    expect(fakes.categories.live.hasListener, isFalse);
    expect(find.text('Sabah koşusu'), findsNothing);
  });

  testWidgets('another account never sees the challenges of the last one', (
    tester,
  ) async {
    final auth = FakeAuthRepository(initial: verifiedUser);
    final fakes = fakesWithFriends();
    fakes.challenges.current.emit([challenge(status: ChallengeStatus.active)]);
    await tester.openApp('/challenges', fakes, auth: auth);
    expect(find.text('Sabah koşusu'), findsOne);

    auth.emit(const AuthUser(uid: 'u2', email: 'b@b.co', emailVerified: true));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Sabah koşusu'), findsNothing, reason: 'frame $i');
    }
    fakes.challenges.othersCurrent.emit(const []);
    await tester.settle();
    expect(find.text('Sabah koşusu'), findsNothing);
  });
}
