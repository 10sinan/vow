import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/core/widgets/stamp.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/real_fonts.dart';
import '../challenges/challenge_samples.dart';
import '../challenges/presentation/challenge_app.dart';
import '../checkins/check_in_samples.dart';
import '../checkins/presentation/check_in_app.dart';

void main() {
  setUpAll(loadRealFonts);

  late Fakes fakes;
  setUp(() => fakes = runningFakes());

  void standing({required int score, int streak = 2, int other = 50}) =>
      fakes.challenges.participants['c1']!.emit([
        participant(
          'u1',
          name: 'Ayşe',
        ).copyWith(score: score, currentStreak: streak),
        participant('u2', name: 'Bora').copyWith(score: other),
        participant('mod', name: 'Hakan', role: ChallengeRole.moderator),
      ]);

  /// `c1` closes at midnight, `c2` earlier.
  final urgent = activeChallenge(
    id: 'c2',
    settings: sampleSettings.copyWith(
      title: 'Kitap',
      checkInWindow: const CheckInWindow(endMinute: 15 * 60),
    ),
  );

  double top(WidgetTester tester, String key) =>
      tester.getTopLeft(tester.byKey(key)).dy;

  void decide(CheckInStatus status, {int? points}) => fakes.checkIns.put([
    checkIn(
      status: status,
      left: status == CheckInStatus.rejected ? const Duration(hours: 5) : null,
    ).copyWith(pointsAwarded: points),
  ]);

  group('big ticket', () {
    testWidgets('is the one with the least time left (D4)', (tester) async {
      tester.useTallScreen();
      fakes.challenges.current.emit([activeChallenge(), urgent]);
      await tester.openApp('/home', fakes);
      await tester.settle();
      expect(top(tester, 'today-c2'), lessThan(top(tester, 'today-c1')));
      expect(tester.byKey('standing-c2'), findsOne);
      expect(tester.byKey('standing-c1'), findsNothing);
      // The other one can still be handed in from here, too.
      await tester.tapKey('check-in-c1');
      expect(tester.byKey('check-in-send'), findsOne);
    });

    testWidgets('stays where it is when its proof is decided', (tester) async {
      tester.useTallScreen();
      fakes.checkIns.put([checkIn()]);
      fakes.challenges.current.emit([
        activeChallenge(),
        activeChallenge(id: 'c2'),
      ]);
      fakes.checkIns.own('c2').emit([checkIn(challengeId: 'c2')]);
      await tester.openApp('/home', fakes);
      for (final status in [CheckInStatus.rejected, CheckInStatus.approved]) {
        decide(status);
        await tester.settle();
        expect(tester.byKey('standing-c1'), findsOne, reason: status.name);
      }
    });

    testWidgets('tells rank, points and streak (D6)', (tester) async {
      standing(score: 40);
      final l10n = await tester.openApp('/home', fakes);
      final numbers = tester.byKey('standing-c1');
      Finder shown(String text) =>
          find.descendant(of: numbers, matching: find.text(text));
      expect(shown(l10n.ticketRank('2')), findsOne);
      expect(shown('40'), findsOne);
      expect(shown(l10n.challengeDays(2)), findsOne);
      expect(
        find.bySemanticsLabel(
          [
            l10n.challengeTabLeaderboard,
            l10n.rankLabel(2),
            l10n.scorePoints(40),
            l10n.streakDays(2),
          ].join(', '),
        ),
        findsOne,
      );
      standing(score: -5);
      await tester.settle();
      await tester.settle();
      expect(shown('−5'), findsOne);
      await tester.tapKey('standing-c1');
      expect(tester.byKey('leaderboard-u1'), findsOne);
    });

    testWidgets('keeps room for the numbers while they load', (tester) async {
      fakes.challenges.participants['c1']!.clear();
      await tester.openApp('/home', fakes);
      final before = tester.getSize(tester.byKey('standing-c1'));
      standing(score: 40);
      await tester.settle();
      expect(tester.getSize(tester.byKey('standing-c1')), before);
    });

    testWidgets('its own error is on the stub', (tester) async {
      fakes.challenges.current.emit([]);
      final l10n = await tester.openApp('/home', fakes);
      fakes.checkIns.own('c1').clear();
      fakes.challenges.current.emit([activeChallenge()]);
      await tester.settle();
      expect(find.text(activeChallenge().title), findsOne);
      expect(find.byType(Skeleton), findsOne);
      fakes.checkIns.own('c1').fail(const Failure.network());
      await tester.settle();
      expect(find.text(l10n.errorNetwork), findsOne);
      fakes.checkIns.own('c1').emit([]);
      await tester.tap(find.text(l10n.retry));
      await tester.settle();
      expect(tester.byKey('check-in-c1'), findsOne);
    });

    testWidgets('points only as the server wrote them', (tester) async {
      final l10n = await tester.openApp('/home', fakes);
      decide(CheckInStatus.approved);
      await tester.settle();
      expect(find.textContaining('+'), findsNothing);
      decide(CheckInStatus.approved, points: 17);
      await tester.settle();
      expect(find.text(l10n.ticketGain('+17')), findsOne);
    });

    testWidgets('a rejection leads to the appeal', (tester) async {
      tester.useTallScreen();
      decide(CheckInStatus.rejected);
      final l10n = await tester.openApp('/home', fakes);
      expect(
        find.text(l10n.appealTimeLeft(l10n.durationHours(5, 0))),
        findsOne,
      );
      await tester.tapKey('appeal-c1');
      expect(find.text(l10n.checkInAppeal), findsWidgets);
      expect(tester.byKey('appeal-c1').hitTestable(), findsNothing);
    });
  });

  group('motion', () {
    /// How far the big ticket still has to come down.
    double above(WidgetTester tester) => -tester
        .widget<FractionalTranslation>(
          find
              .ancestor(
                of: tester.byKey('standing-c1'),
                matching: find.byType(FractionalTranslation),
              )
              .first,
        )
        .translation
        .dy;

    testWidgets('the ticket comes down once, without a jump', (tester) async {
      final (auth, users) = signedIn();
      await pumpFirstFrame(tester, auth: auth, users: users, fakes: fakes);
      var last = above(tester);
      expect(last, greaterThan(1));
      for (var i = 0; i < 130; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = above(tester);
        // Never more than a small part of its height in one frame.
        expect((now - last).abs(), lessThan(0.05), reason: 'frame $i');
        last = now;
      }
      expect(last, 0);

      // Neither new data nor another tab plays it again.
      standing(score: 40);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(above(tester), 0);
      await tester.tapKey('nav-friends');
      await tester.tap(tester.byKey('nav-home'));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(above(tester), 0);
      }
    });

    testWidgets('the stub fades from one state to the next, and what is below '
        'does not move', (tester) async {
      tester.view
        ..physicalSize = const Size(390, 1600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      fakes.challenges.current.emit([activeChallenge(), challenge(id: 'c9')]);
      final l10n = await tester.openApp('/home', fakes);
      await tester.settle();
      final below = top(tester, 'challenge-c9');
      fakes.checkIns.put([checkIn()]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      // Still going, while the next one is about to come.
      expect(find.text(l10n.checkInAdd), findsOne);
      expect(find.text(l10n.checkInStatusInReview), findsOne);
      await tester.settle();
      expect(find.text(l10n.checkInAdd), findsNothing);
      expect(top(tester, 'challenge-c9'), below);
      for (final status in [CheckInStatus.rejected, CheckInStatus.approved]) {
        decide(status, points: 17);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        expect(top(tester, 'challenge-c9'), below, reason: status.name);
        await tester.settle();
        await tester.settle();
        expect(top(tester, 'challenge-c9'), below, reason: status.name);
      }
    });

    testWidgets('it can be used while it moves', (tester) async {
      final (auth, users) = signedIn();
      await pumpFirstFrame(tester, auth: auth, users: users, fakes: fakes);
      for (var i = 0; i < 55; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(above(tester), greaterThan(0));
      await tester.tap(tester.byKey('check-in-c1'));
      await tester.settle();
      expect(tester.byKey('check-in-send'), findsOne);
    });

    testWidgets('nothing moves with reduced motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      standing(score: 40);
      fakes.checkIns.put([checkIn()]);
      final (auth, users) = signedIn();
      await pumpFirstFrame(tester, auth: auth, users: users, fakes: fakes);
      expect(above(tester), 0);
      decide(CheckInStatus.approved, points: 17);
      standing(score: 57);
      await tester.pump();
      await tester.pump();
      // All of it is there at once, the stamp in its corner.
      expect(find.text('57'), findsOne);
      expect(find.byType(Stamp), findsOne);
      expect(tester.byKey('approval-celebration'), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('the points count up after an approval', (tester) async {
      standing(score: 40);
      fakes.checkIns.put([checkIn()]);
      await tester.openApp('/home', fakes);
      await tester.settle();
      decide(CheckInStatus.approved, points: 17);
      standing(score: 57);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.text('40'), findsOne);
      await tester.pump(const Duration(milliseconds: 750));
      expect(find.text('40'), findsNothing);
      expect(find.text('57'), findsNothing);
      await tester.settle();
      expect(find.text('57'), findsOne);
    });

    testWidgets('a third digit does not push the streak aside', (tester) async {
      standing(score: 94);
      final l10n = await tester.openApp('/home', fakes);
      await tester.settle();
      double streak() => tester.getTopLeft(find.text(l10n.challengeDays(2))).dx;
      final before = streak();
      standing(score: 111);
      await tester.settle();
      await tester.settle();
      expect(find.text('111'), findsOne);
      expect(streak(), before);
    });

    testWidgets('a rejection is stamped once, an appeal won afterwards too', (
      tester,
    ) async {
      fakes.checkIns.put([checkIn()]);
      final l10n = await tester.openApp('/home', fakes);
      await tester.settle();
      decide(CheckInStatus.rejected);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text(l10n.stampRejected), findsOne);
      expect(tester.byKey('approval-celebration'), findsNothing);
      expect(tester.hasRunningAnimations, isTrue);
      // At most a second (§5).
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      // It rests in the corner.
      expect(find.byType(Stamp), findsOne);

      fakes.checkIns.put([checkIn(status: CheckInStatus.appealed)]);
      await tester.settle();
      expect(find.byType(Stamp), findsNothing);
      decide(CheckInStatus.approved, points: 17);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.byKey('approval-celebration'), findsOne);
      await tester.settle();
      await tester.settle();
    });

    testWidgets('a challenge in the pile is stamped too', (tester) async {
      tester.useTallScreen();
      fakes.checkIns.put([checkIn()]);
      fakes.challenges.current.emit([activeChallenge(), urgent]);
      await tester.openApp('/home', fakes);
      expect(tester.byKey('standing-c2'), findsOne);
      decide(CheckInStatus.approved);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.byKey('approval-celebration'), findsOne);
      await tester.settle();
      await tester.settle();
      expect(find.byType(Stamp), findsNothing);
    });

    testWidgets('leaving while a stamp comes down', (tester) async {
      fakes.checkIns.put([checkIn()]);
      await tester.openApp('/home', fakes);
      decide(CheckInStatus.approved);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push<void>('/settings')
          .ignore();
      await tester.settle();
      expect(tester.takeException(), isNull);
      await tester.binding.handlePopRoute();
      await tester.settle();
      expect(tester.byKey('approval-celebration'), findsNothing);
      expect(find.byType(Stamp), findsOne);
    });
  });

  group('fits', () {
    /// As much as can be on the screen: a long title, a weekly challenge, a
    /// long one, a frozen one, one to come, an invite and a question.
    void fill(CheckInStatus? status) {
      final long = activeChallenge(
        settings: sampleSettings.copyWith(
          title:
              'Her sabah güneş doğmadan önce sahilde en az beş kilometre koş',
          lastDay: CalendarDay(2027, 4, 10),
          frequency: const Frequency(timesPerWeek: 3),
        ),
      );
      fakes = runningFakes(long);
      fakes.challenges
        ..current.emit([
          long,
          activeChallenge(id: 'c2', settings: long.settings),
          activeChallenge(id: 'c3', status: ChallengeStatus.frozen),
          challenge(id: 'c4', settings: long.settings),
        ])
        ..pendingInvites.emit([
          invite('u1', inviterId: 'u2', challengeId: 'i1'),
        ]);
      standing(score: -1250, streak: 13);
      fakes.checkIns
        ..put([
          if (status != null)
            checkIn(
              status: status,
              left: status.isApproved ? null : const Duration(hours: 9),
            ).copyWith(pointsAwarded: status.isApproved ? 117 : null),
          checkIn(
            day: activeDay.addDays(-1),
            status: CheckInStatus.rejected,
            left: const Duration(hours: 3),
          ),
        ])
        ..own('c2').emit([
          checkIn(challengeId: 'c2', status: CheckInStatus.needsMoreProof),
        ]);
    }

    for (final locale in ['tr', 'en']) {
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final brightness in Brightness.values) {
          testWidgets('320 dp, $locale, $scale, ${brightness.name}', (
            tester,
          ) async {
            tester.view
              ..physicalSize = const Size(320, 3600)
              ..devicePixelRatio = 1;
            tester.platformDispatcher
              ..textScaleFactorTestValue = scale
              ..platformBrightnessTestValue = brightness;
            addTearDown(() {
              tester.view.reset();
              tester.platformDispatcher.clearAllTestValues();
            });
            for (final status in [
              null,
              CheckInStatus.pendingReview,
              CheckInStatus.needsMoreProof,
              CheckInStatus.approved,
              CheckInStatus.rejected,
              CheckInStatus.appealed,
            ]) {
              fill(status);
              await tester.pumpWidget(const SizedBox());
              await tester.openApp('/home', fakes);
              tester.platformDispatcher.localesTestValue = [Locale(locale)];
              await tester.settle();
              await tester.settle();
              final l10n = AppLocalizations.of(
                tester.element(tester.byKey('home')),
              );
              expect(l10n.localeName, locale);
              expect(tester.takeException(), isNull, reason: '$status');
              // All of it was built.
              expect(tester.byKey('invite-i1'), findsOne);
              for (final key in ['nav-home', 'notification-bell']) {
                expect(
                  tester.getSize(tester.byKey(key)).shortestSide,
                  greaterThanOrEqualTo(48),
                );
              }
            }
          });
        }
      }
    }
  });
}

/// The whole app up to the first frame of the home screen with data.
Future<void> pumpFirstFrame(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  required FakeUserRepository users,
  required Fakes fakes,
}) async {
  await pumpVowApp(
    tester,
    auth: auth,
    users: users,
    fakes: fakes,
    settles: false,
  );
  for (var i = 0; i < 60; i++) {
    if (tester.byKey('standing-c1').evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 16));
  }
  fail('no ticket');
}
