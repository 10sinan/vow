import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/widgets/skeleton.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../../checkins/check_in_samples.dart';
import '../badge_samples.dart';

void main() {
  late Fakes fakes;
  setUp(() {
    fakes = fakesWithFriends()..now = activeNow;
    fakes.badges.definitions.emit([champion, firstChallenge, streak30]);
  });

  Finder inBadges(Finder what) =>
      find.descendant(of: find.byKey(const Key('badges')), matching: what);

  testWidgets('mine: earned ones with a count, the others with what it takes', (
    tester,
  ) async {
    tester.useTallScreen();
    fakes.badges.earned('u1').emit([
      earned(champion, challengeId: 'c1'),
      earned(champion, day: 3, challengeId: 'c2'),
    ]);
    final l10n = await tester.openApp('/profile', fakes);
    expect(find.text('Şampiyon ${l10n.badgeTimes(2)}'), findsOne);
    expect(find.textContaining('İlk Düello koşulu'), findsOne);
    expect(find.textContaining(l10n.badgeNotEarned), findsExactly(2));
    expect(
      find.bySemanticsLabel(
        ['Şampiyon', l10n.badgeTierGold, l10n.badgeEarnedTimes(2)].join(', '),
      ),
      findsOne,
    );
    await tester.tapKey('badge-champion');
    expect(find.text('Şampiyon koşulu'), findsOne);
    expect(find.text(l10n.badgeEarnedTimes(2)), findsOne);
    expect(find.text(l10n.badgeLastEarned('3 Oca 2027')), findsOne);
    expect(fakes.analytics.events, contains('badge_viewed'));
    expect(fakes.analytics.parameters.last, {'badge': 'champion'});
    await tester.tap(find.text(l10n.close));
    await tester.settle();
    // One that arrives while the profile is open.
    fakes.badges.earned('u1').emit([earned(firstChallenge)]);
    await tester.settle();
    expect(find.textContaining(l10n.badgeNotEarned), findsExactly(2));
    expect(find.text('Şampiyon'), findsOne);
  });

  testWidgets("somebody else's: only earned ones, or nothing at all", (
    tester,
  ) async {
    tester.useTallScreen();
    final l10n = await tester.openApp('/users/u2', fakes);
    expect(tester.byKey('user-profile'), findsOne);
    expect(tester.byKey('badges'), findsNothing);
    fakes.badges.earned('u2').emit([earned(champion)]);
    await tester.settle();
    expect(inBadges(find.byType(ListTile)), findsOne);
    expect(find.text('Şampiyon'), findsOne);
    expect(find.textContaining(l10n.badgeNotEarned), findsNothing);
  });

  testWidgets('without definitions there is no section', (tester) async {
    tester.useTallScreen();
    fakes.badges.definitions.emit(const []);
    await tester.openApp('/profile', fakes);
    expect(tester.byKey('badges'), findsNothing);
  });

  for (final (uid, location) in [('u1', '/profile'), ('u2', '/users/u2')]) {
    testWidgets('$location: loading and an error leave the profile there', (
      tester,
    ) async {
      tester.useTallScreen();
      fakes.badges.earned(uid).clear();
      final l10n = await tester.openApp(location, fakes);
      expect(inBadges(find.byType(Skeleton)), findsOne);
      expect(find.text(l10n.statWon), findsOne);
      fakes.badges.earned(uid).fail(const Failure.network());
      await tester.settle();
      expect(inBadges(find.text(l10n.errorNetwork)), findsOne);
      expect(find.text(l10n.statWon), findsOne);
      await tester.tap(inBadges(find.text(l10n.retry)));
      fakes.badges.earned(uid).emit([earned(champion)]);
      await tester.settle();
      expect(find.text('Şampiyon'), findsOne);
    });
  }

  for (final language in ['tr', 'en']) {
    testWidgets('fits at 200% text size ($language)', (tester) async {
      tester.useLargeText();
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      fakes.badges.earned('u1').emit([
        for (var i = 0; i < 12; i++) earned(champion, challengeId: 'c$i'),
      ]);
      await pumpVowApp(
        tester,
        auth: FakeAuthRepository(initial: verifiedUser),
        users: usersWithFriends(),
        fakes: fakes,
      );
      goTo(tester, '/profile');
      await tester.settle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('badge-champion')),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
      await tester.tapKey('badge-champion');
      expect(find.byKey(const Key('badge-details')), findsOne);
      expect(tester.takeException(), isNull);
    });
  }
}
