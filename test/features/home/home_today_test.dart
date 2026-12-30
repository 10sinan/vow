import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../challenges/challenge_samples.dart';
import '../challenges/presentation/challenge_app.dart';
import '../checkins/check_in_samples.dart';
import '../checkins/presentation/check_in_app.dart';

void main() {
  late Fakes fakes;
  setUp(() => fakes = runningFakes());

  testWidgets('today’s card follows the check-in (§9.1)', (tester) async {
    final l10n = await tester.openApp('/home', fakes);
    expect(find.text(l10n.sectionToday), findsOne);
    // The window is open until midnight, which is twelve hours away.
    expect(find.text(l10n.timeLeft(l10n.durationHours(12, 0))), findsOne);
    // Two weeks and a day, whatever the time zone (§5).
    expect(fakes.checkIns.askedFrom['c1'], activeDay.addDays(-15));
    for (final (status, left, text) in [
      (CheckInStatus.pendingReview, 1, l10n.checkInStatusInReview),
      (CheckInStatus.needsMoreProof, 1, l10n.checkInStatusMoreProof),
      (CheckInStatus.rejected, 1, l10n.checkInStatusRejected),
      (CheckInStatus.appealed, 1, l10n.todayAppealed),
      (CheckInStatus.approved, null, l10n.checkInStatusApproved),
      (CheckInStatus.autoApproved, null, l10n.checkInStatusAutoApproved),
    ]) {
      fakes.checkIns.put([
        checkIn(
          status: status,
          left: left == null ? null : Duration(hours: left),
        ),
      ]);
      await tester.settle();
      expect(find.text(text), findsOne, reason: status.name);
      expect(tester.byKey('check-in-c1'), findsNothing);
      // Today's stays on its card.
      expect(find.text(l10n.sectionNeedsAnswer), findsNothing);
    }
  });

  testWidgets('the card changes with the time', (tester) async {
    fakes.now = DateTime.utc(2027, 1, 13, 1, 30);
    final l10n = await tester.openApp('/home', fakes);
    expect(find.text(l10n.todayOpensAt('05:00')), findsOne);
    expect(tester.byKey('check-in-c1'), findsNothing);
    fakes.now = DateTime.utc(2027, 1, 13, 2);
    await tester.pump(const Duration(minutes: 1));
    await tester.settle();
    expect(tester.byKey('check-in-c1'), findsOne);
  });

  testWidgets('asks for an answer on earlier days, the most urgent first', (
    tester,
  ) async {
    // Below the big ticket.
    tester.useTallScreen();
    final rejected = checkIn(
      day: activeDay.addDays(-1),
      status: CheckInStatus.rejected,
      left: const Duration(hours: 9),
    );
    final asked = checkIn(
      day: activeDay.addDays(-2),
      status: CheckInStatus.needsMoreProof,
      left: const Duration(hours: 3),
    );
    fakes.checkIns.put([rejected, asked]);
    final l10n = await tester.openApp('/home', fakes);
    expect(find.text(l10n.sectionNeedsAnswer), findsOne);
    expect(
      tester.getTopLeft(tester.byKey('answer-${asked.id}')).dy,
      lessThan(tester.getTopLeft(tester.byKey('answer-${rejected.id}')).dy),
    );
    await tester.tapKey('answer-${asked.id}');
    expect(tester.byKey('check-in-add-proof'), findsOne);
  });

  testWidgets('after the last day only the open questions remain', (
    tester,
  ) async {
    fakes.now = DateTime.utc(2027, 1, 18, 9);
    final last = checkIn(
      day: activeDay.addDays(4),
      status: CheckInStatus.rejected,
      left: const Duration(days: 6),
    );
    fakes.checkIns.put([last]);
    final l10n = await tester.openApp('/home', fakes);
    expect(find.text(l10n.sectionToday), findsNothing);
    expect(tester.byKey('answer-${last.id}'), findsOne);
  });

  testWidgets('one card fails without the others', (tester) async {
    tester.useTallScreen();
    final other = activeChallenge(
      id: 'c2',
      settings: sampleSettings.copyWith(title: 'Kitap'),
    );
    fakes.checkIns.own('c2').clear();
    final l10n = await tester.openApp('/home', fakes);
    fakes.challenges.current.emit([activeChallenge(), other]);
    await tester.settle();
    expect(find.byType(Skeleton), findsWidgets);
    expect(tester.byKey('check-in-c1'), findsOne);
    fakes.checkIns.own('c2').fail(const Failure.network());
    await tester.settle();
    expect(find.text(l10n.errorNetwork), findsOne);
    expect(tester.byKey('check-in-c1'), findsOne);
    fakes.checkIns.own('c2').emit([]);
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(tester.byKey('check-in-c2'), findsOne);
  });

  testWidgets('what waits for the moderator', (tester) async {
    fakes = moderatingFakes();
    fakes.reviews.queue('c1').emit([checkIn(userId: 'u2'), checkIn()]);
    final l10n = await tester.openApp('/home', fakes);
    expect(find.text(l10n.sectionReviews), findsOne);
    // Not the own one.
    expect(find.text(l10n.reviewsWaiting(1)), findsOne);
    expect(find.text(l10n.sectionToday), findsNothing);
    await tester.tapKey('reviews-c1');
    expect(tester.byKey('review-queue'), findsOne);
    fakes.reviews.queue('c1').emit([]);
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(find.text(l10n.sectionReviews), findsNothing);
  });

  testWidgets('nothing is left listening after signing out', (tester) async {
    fakes.checkIns.put([checkIn()]);
    final auth = FakeAuthRepository(initial: verifiedUser);
    await tester.openApp('/home', fakes, auth: auth);
    expect(fakes.checkIns.hasListeners, isTrue);
    auth.emit(null);
    await tester.settle();
    expect(fakes.checkIns.hasListeners, isFalse);
    expect(fakes.reviews.hasListeners, isFalse);
  });

  testWidgets('fits at 200% text size', (tester) async {
    tester.useLargeText();
    fakes.checkIns.put([checkIn(status: CheckInStatus.needsMoreProof)]);
    await tester.openApp('/home', fakes);
    expect(tester.takeException(), isNull);
  });
}
