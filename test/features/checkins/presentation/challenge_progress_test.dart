import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';

import '../../../helpers/pump_app.dart';
import '../../challenges/challenge_samples.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../check_in_samples.dart';
import 'check_in_app.dart';

void main() {
  late Fakes fakes;
  setUp(() => fakes = runningFakes());

  const screen = '/challenges/c1';

  group('summary', () {
    testWidgets('today and the calendar', (tester) async {
      tester.useTallScreen();
      fakes.checkIns.put([
        checkIn(
          day: activeDay.addDays(-2),
          status: CheckInStatus.approved,
          left: null,
        ),
      ]);
      final l10n = await tester.openApp(screen, fakes);
      expect(find.text(l10n.sectionToday), findsOne);
      expect(tester.byKey('check-in-c1'), findsOne);
      String day(int d, String state) => l10n.dayLabel('$d Oca', state);
      for (final label in [
        day(11, l10n.dayApproved),
        day(12, l10n.checkInStatusNone),
        day(13, l10n.dayToday),
        day(14, l10n.dayUpcoming),
        day(17, l10n.dayUpcoming),
      ]) {
        expect(find.bySemanticsLabel(label), findsOne, reason: label);
      }
      // Only a day with a check-in opens something.
      await tester.tapKey('day-20270112');
      expect(tester.byKey('check-in'), findsNothing);
      await tester.tapKey('day-20270111');
      expect(tester.byKey('check-in'), findsOne);
    });

    testWidgets('the weekly target', (tester) async {
      fakes = runningFakes(
        activeChallenge(
          settings: sampleSettings.copyWith(
            frequency: const Frequency(timesPerWeek: 2),
          ),
        ),
      );
      fakes.checkIns.put([
        checkIn(day: activeDay.addDays(-2)),
        checkIn(day: activeDay.addDays(-1)),
      ]);
      final l10n = await tester.openApp(screen, fakes);
      expect(find.text(l10n.weekProgress(2, 2)), findsOne);
      expect(find.text(l10n.todayWeekComplete), findsOne);
      expect(tester.byKey('check-in-c1'), findsNothing);
    });

    testWidgets('a moderator who does not play', (tester) async {
      fakes = moderatingFakes();
      final l10n = await tester.openApp(screen, fakes);
      expect(tester.byKey('open-queue'), findsOne);
      expect(find.text(l10n.calendarTitle), findsNothing);
      expect(find.text(l10n.sectionToday), findsNothing);
    });

    testWidgets('frozen: the calendar without a card', (tester) async {
      fakes = runningFakes(activeChallenge(status: ChallengeStatus.frozen));
      final l10n = await tester.openApp(screen, fakes);
      expect(find.text(l10n.calendarTitle), findsOne);
      expect(find.text(l10n.sectionToday), findsNothing);
      expect(tester.byKey('challenge-feed-tab'), findsOne);
    });

    testWidgets('pending: neither tabs nor a calendar', (tester) async {
      fakes.challenges.put(challenge());
      final l10n = await tester.openApp(screen, fakes);
      expect(tester.byKey('challenge-feed-tab'), findsNothing);
      expect(find.text(l10n.calendarTitle), findsNothing);
    });

    testWidgets('loading, and an error with retry in its place', (
      tester,
    ) async {
      // Home would show a skeleton too, which never settles.
      fakes.challenges.current.emit([]);
      fakes.checkIns.own('c1').clear();
      final l10n = await tester.openApp(screen, fakes);
      expect(find.byType(Skeleton), findsWidgets);
      expect(find.text(l10n.challengeTabSummary), findsOne);
      fakes.checkIns.own('c1').fail(const Failure.network());
      await tester.settle();
      expect(find.text(l10n.errorNetwork), findsOne);
      expect(find.text('Sabah koşusu'), findsWidgets);
      fakes.checkIns.own('c1').emit([]);
      await tester.tap(find.text(l10n.retry));
      await tester.settle();
      expect(find.text(l10n.calendarTitle), findsOne);
    });

    testWidgets('fits at 200% text size', (tester) async {
      tester.useLargeText();
      fakes.checkIns.put([checkIn(status: CheckInStatus.needsMoreProof)]);
      await tester.openApp(screen, fakes);
      expect(tester.takeException(), isNull);
      await tester.tapKey('challenge-feed-tab');
      expect(tester.takeException(), isNull);
    });
  });

  group('feed', () {
    List<CheckIn> page(int first, int count) => [
      for (var i = 0; i < count; i++)
        checkIn(userId: 'u2', day: activeDay.addDays(-first - i)),
    ];

    Future<void> openFeed(WidgetTester tester) =>
        tester.tapKey('challenge-feed-tab');

    testWidgets('pages, with an error in the middle', (tester) async {
      final more = page(20, 3);
      fakes.checkIns.feedPages = [
        Success(page(0, 20)),
        const Err(Failure.network()),
      ];
      final l10n = await tester.openApp(screen, fakes);
      await openFeed(tester);
      expect(fakes.checkIns.feedReads, 1);
      expect(find.text('Bora'), findsWidgets);
      final list = find
          .descendant(
            of: find.byKey(const PageStorageKey('challenge-feed')),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text(l10n.errorNetwork),
        400,
        scrollable: list,
      );
      expect(fakes.checkIns.feedReads, 2);
      fakes.checkIns.feedPages[1] = Success(more);
      await tester.ensureVisible(find.text(l10n.retry));
      await tester.tap(find.text(l10n.retry));
      await tester.settle();
      await tester.scrollUntilVisible(
        tester.byKey('feed-${more.last.id}'),
        400,
        scrollable: list,
      );
      expect(fakes.checkIns.feedReads, 3);
      await tester.tapKey('feed-${more.last.id}');
      expect(tester.byKey('challenge'), findsNothing);
    });

    testWidgets('pulling refreshes; a failure keeps the list', (tester) async {
      fakes.checkIns.feedPages = [Success(page(0, 1))];
      final l10n = await tester.openApp(screen, fakes);
      await openFeed(tester);
      fakes.checkIns.feedPages = [const Err(Failure.network())];
      await tester.fling(find.text('Bora'), const Offset(0, 400), 1000);
      await tester.settle();
      expect(find.text(l10n.errorNetwork), findsOne);
      expect(find.text('Bora'), findsOne);
      fakes.checkIns.feedPages = [Success(page(0, 2))];
      await tester.fling(find.text('Bora'), const Offset(0, 400), 1000);
      await tester.settle();
      expect(find.text('Bora'), findsNWidgets(2));
    });

    testWidgets('empty: offers the first one while the window is open', (
      tester,
    ) async {
      final l10n = await tester.openApp(screen, fakes);
      await openFeed(tester);
      expect(find.text(l10n.feedEmptyTitle), findsOne);
      await tester.tap(find.widgetWithText(FilledButton, l10n.checkInAdd));
      await tester.settle();
      expect(tester.byKey('check-in-form'), findsOne);
    });

    testWidgets('empty: can be pulled too', (tester) async {
      final l10n = await tester.openApp(screen, fakes);
      await openFeed(tester);
      fakes.checkIns.feedPages = [Success(page(0, 1))];
      await tester.fling(
        find.text(l10n.feedEmptyTitle),
        const Offset(0, 400),
        1000,
      );
      await tester.settle();
      expect(find.text('Bora'), findsOne);
    });

    testWidgets('is grouped by day (US-08)', (tester) async {
      fakes.checkIns.feedPages = [
        Success([checkIn(), checkIn(userId: 'u2')]),
        Success([checkIn(userId: 'u3'), checkIn(day: activeDay.addDays(-1))]),
      ];
      tester.useTallScreen();
      await tester.openApp(screen, fakes);
      await openFeed(tester);
      expect(tester.byKey('feed-c1_u3_20270113'), findsOne);
      expect(find.text('13 Oca'), findsOne);
      expect(find.text('12 Oca'), findsOne);
    });

    testWidgets('a frozen challenge settles nothing', (tester) async {
      fakes = runningFakes(activeChallenge(status: ChallengeStatus.frozen));
      fakes.checkIns.feedPages = [
        Success([checkIn(userId: 'u2', left: Duration.zero)]),
      ];
      final l10n = await tester.openApp(screen, fakes);
      await openFeed(tester);
      expect(find.text(l10n.checkInSettling), findsNothing);
      expect(find.text(l10n.checkInStatusInReview), findsOne);
    });

    testWidgets('an error with retry', (tester) async {
      fakes.checkIns.feedPages = [const Err(Failure.network())];
      final l10n = await tester.openApp(screen, fakes);
      await openFeed(tester);
      expect(find.text(l10n.errorNetwork), findsOne);
      fakes.checkIns.feedPages = [Success(page(0, 1))];
      await tester.tap(find.text(l10n.retry));
      await tester.settle();
      expect(find.text('Bora'), findsOne);
    });

    testWidgets('shows an own change right away', (tester) async {
      fakes.checkIns
        ..put([checkIn()])
        ..feedPages = [
          Success([checkIn()]),
        ];
      await tester.openApp(screen, fakes);
      await openFeed(tester);
      await tester.tapKey('feed-c1_u1_20270113');
      fakes.checkIns.feedPages = [const Success([])];
      await tester.tapKey('check-in-menu');
      await tester.tapKey('check-in-delete');
      await tester.tapKey('confirm-action');
      expect(tester.byKey('feed-c1_u1_20270113'), findsNothing);
    });
  });

  group('new moderator (BR-17)', () {
    setUp(() {
      fakes = runningFakes(activeChallenge(moderatorAccepted: false));
    });

    testWidgets('the owner asks a friend who was never in it', (tester) async {
      final l10n = await tester.openApp(screen, fakes);
      expect(find.text(l10n.moderatorGoneBody), findsOne);
      await tester.tap(find.text(l10n.moderatorNeededTitle));
      await tester.settle();
      expect(tester.byKey('ask-u2'), findsNothing);
      expect(tester.byKey('ask-mod'), findsNothing);
      await tester.tapKey('ask-u3');
      expect(fakes.challenges.calls.last, contains('u3'));
      expect(find.text(l10n.inviteSent), findsOne);
      expect(fakes.analytics.events, contains('moderator_replaced'));
    });

    testWidgets('waits for the answer, and can ask somebody else', (
      tester,
    ) async {
      fakes.challenges.put(
        activeChallenge(
          moderatorAccepted: false,
          settings: sampleSettings.copyWith(moderatorId: 'u3'),
        ),
        sent: [invite('u3', role: ChallengeRole.moderator)],
      );
      final l10n = await tester.openApp(screen, fakes);
      expect(find.text(l10n.moderatorAskedBody), findsOne);
      expect(find.text(l10n.moderatorAskAnother), findsOne);
    });

    testWidgets('says why somebody cannot be asked', (tester) async {
      fakes.challenges.failures.add(
        const Failure.challenge(ChallengeErrorCode.inviteDeclined),
      );
      final l10n = await tester.openApp(screen, fakes);
      await tester.tap(find.text(l10n.moderatorNeededTitle));
      await tester.settle();
      await tester.tapKey('ask-u3');
      expect(find.byType(SnackBar), findsOne);
      expect(find.text(l10n.inviteSent), findsNothing);
      expect(fakes.analytics.events, isNot(contains('moderator_replaced')));
    });

    testWidgets('nobody left to ask', (tester) async {
      fakes.friendships.records = [];
      final l10n = await tester.openApp(screen, fakes);
      await tester.tap(find.text(l10n.moderatorNeededTitle));
      await tester.settle();
      expect(find.text(l10n.moderatorNobodyTitle), findsOne);
    });

    testWidgets('is nobody else’s business', (tester) async {
      fakes.challenges.put(
        activeChallenge(ownerId: 'u2', moderatorAccepted: false),
      );
      await tester.openApp(screen, fakes);
      expect(tester.byKey('moderator-gone'), findsNothing);
    });
  });
}
