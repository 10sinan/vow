import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/profile/domain/entities/global_streak.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../../checkins/check_in_samples.dart';

void main() {
  late Fakes fakes;
  setUp(() => fakes = fakesWithFriends()..now = activeNow);

  GlobalStreak streak(int current, int day) =>
      (current: current, longest: 9, lastDay: CalendarDay(2027, 1, day));

  Finder inCard(String text) => find.descendant(
    of: find.byKey(const Key('global-streak')),
    matching: find.text(text),
  );

  for (final (uid, location) in [('u1', '/profile'), ('u2', '/users/u2')]) {
    group(location, () {
      testWidgets('the streak, hidden after more than three days', (
        tester,
      ) async {
        // Today is 13 January.
        fakes.streaks.of(uid).emit(streak(4, 10));
        final l10n = await tester.openApp(location, fakes);
        expect(inCard('4'), findsOne);
        expect(inCard(l10n.globalStreak), findsOne);
        fakes.streaks.of(uid).emit(streak(4, 9));
        await tester.settle();
        expect(inCard('0'), findsOne);
      });

      testWidgets('today is the day of its owner', (tester) async {
        // Already the 14th in Istanbul, still the 13th in UTC.
        fakes.now = DateTime.utc(2027, 1, 13, 22);
        fakes.streaks.of(uid).emit(streak(4, 10));
        await tester.openApp(location, fakes);
        expect(inCard('0'), findsOne);
      });

      testWidgets('0 without a record', (tester) async {
        await tester.openApp(location, fakes);
        expect(inCard('0'), findsOne);
      });

      testWidgets('loading leaves the profile there', (tester) async {
        fakes.streaks.of(uid).clear();
        final l10n = await tester.openApp(location, fakes);
        expect(
          find.descendant(
            of: find.byKey(const Key('global-streak')),
            matching: find.byType(Skeleton),
          ),
          findsOne,
        );
        expect(find.text(l10n.statWon), findsOne);
      });

      testWidgets('an error with retry leaves the profile there', (
        tester,
      ) async {
        fakes.streaks.of(uid).fail(const Failure.network());
        final l10n = await tester.openApp(location, fakes);
        expect(inCard(l10n.errorNetwork), findsOne);
        expect(find.text(l10n.statWon), findsOne);
        final before = fakes.streaks.watched.length;
        await tester.tapKey('streak-retry');
        expect(fakes.streaks.watched.length, greaterThan(before));
        fakes.streaks.of(uid).emit(streak(2, 13));
        await tester.settle();
        expect(inCard('2'), findsOne);
      });
    });
  }

  for (final language in ['tr', 'en']) {
    testWidgets('fits at 200% text size ($language)', (tester) async {
      tester.useLargeText();
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      fakes.streaks.of('u1').fail(const Failure.network());
      const long = 'Abdurrahmangazi Karamehmetoğulları Uzunisimli';
      await pumpVowApp(
        tester,
        auth: FakeAuthRepository(initial: verifiedUser),
        users: FakeUserRepository()..current = appUser(displayName: long),
        fakes: fakes,
      );
      goTo(tester, '/profile');
      await tester.settle();
      expect(find.text(long), findsOne);
      // The list builds the card only once it comes near.
      await tester.scrollUntilVisible(
        find.byKey(const Key('streak-retry')),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
      final streaks = fakes.streaks.of('u1');
      await tester.tapKey('streak-retry');
      streaks.emit(streak(2, 13));
      await tester.settle();
      // Loaded, it is shorter and may have moved above the screen.
      final label = find.text(
        language == 'tr' ? 'Genel seri (gün)' : 'Overall streak (days)',
        skipOffstage: false,
      );
      await tester.ensureVisible(label);
      await tester.settle();
      expect(label, findsOne);
      expect(tester.takeException(), isNull);
    });
  }
}
