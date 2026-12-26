import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';

import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../../checkins/check_in_samples.dart';
import '../../checkins/presentation/check_in_app.dart';

void main() {
  late Fakes fakes;

  final first = checkIn(userId: 'u2', left: const Duration(hours: 2));
  final second = checkIn(
    userId: 'u3',
    status: CheckInStatus.appealed,
    left: const Duration(hours: 5),
    appealUsed: true,
    appealReason: 'Saat fotoğrafta görünüyor',
  );

  setUp(() {
    fakes = moderatingFakes();
    fakes.checkIns.put([first, second]);
    fakes.reviews.queue('c1').emit([first, second]);
  });

  /// As the server does after a decision.
  void settle(CheckIn c, CheckInStatus status) {
    fakes.checkIns.live(c.id).emit(c.copyWith(status: status, deadline: null));
    fakes.reviews.queue('c1').emit([
      for (final other in [first, second])
        if (other.id != c.id) other,
    ]);
  }

  const queue = '/challenges/c1/review';

  testWidgets('from the queue through both decisions to the end', (
    tester,
  ) async {
    tester.useTallScreen();
    final l10n = await tester.openApp('/home', fakes);
    await tester.tapKey('challenge-c1');
    expect(find.text(l10n.reviewsWaiting(2)), findsOne);
    await tester.tapKey('open-queue');
    expect(
      tester.getTopLeft(tester.byKey('review-${first.id}')).dy,
      lessThan(tester.getTopLeft(tester.byKey('review-${second.id}')).dy),
    );
    expect(find.text(l10n.timeLeft(l10n.durationHours(2, 0))), findsOne);
    await tester.tapKey('review-${first.id}');
    expect(find.text(l10n.checkInOf('Bora', '13 Oca')), findsOne);
    await tester.tapKey('decide-approve');
    expect(fakes.reviews.calls, ['approve ${first.id} r1 null']);
    expect(find.text(l10n.reviewDone), findsOne);
    // The next one, although the queue has not noticed yet.
    expect(find.text('Saat fotoğrafta görünüyor'), findsOne);
    expect(tester.byKey('decide-approve'), findsNothing);
    await tester.tapKey('decide-appealApprove');
    expect(fakes.reviews.calls.last, 'appealApprove ${second.id} r1 null');
    fakes.reviews.queue('c1').emit([]);
    await tester.settle();
    expect(find.text(l10n.queueEmpty), findsOne);
    await tester.tap(find.text(l10n.queueBack));
    await tester.settle();
    expect(tester.byKey('challenge'), findsOne);
    expect(tester.byKey('review-queue'), findsNothing);
    expect(fakes.analytics.events, ['checkin_reviewed', 'checkin_reviewed']);
    expect(fakes.analytics.parameters, [
      {'decision': 'approve'},
      {'decision': 'appeal_approve'},
    ]);
    // It was not opened a second time.
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(tester.byKey('challenge'), findsNothing);
    expect(tester.byKey('home'), findsOne);
  });

  testWidgets('without the challenge below, the end leads to it', (
    tester,
  ) async {
    fakes.reviews.queue('c1').emit([]);
    final l10n = await tester.openApp(queue, fakes);
    await tester.tap(find.text(l10n.queueBack));
    await tester.settle();
    expect(tester.byKey('challenge'), findsOne);
  });

  testWidgets('what the player wrote shows without scrolling', (tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2460)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.openApp('/check-ins/${second.id}/review', fakes);
    final buttons = tester.getTopLeft(tester.byKey('decide-appealApprove')).dy;
    for (final text in ['Bitti', 'Saat fotoğrafta görünüyor']) {
      expect(tester.getBottomLeft(find.text(text)).dy, lessThan(buttons));
    }
    // And there is still enough of the photo to see that it is there.
    expect(
      tester.getTopLeft(tester.byKey('proof-gallery')).dy,
      lessThan(buttons - 100),
    );
  });

  testWidgets('rejecting needs a reason', (tester) async {
    final l10n = await tester.openApp('/check-ins/${first.id}/review', fakes);
    await tester.tapKey('decide-reject');
    await tester.tapKey('reason-send');
    expect(find.text(l10n.reasonTooShort(10)), findsOne);
    await tester.enterText(tester.byKey('reason'), 'Saat görünmüyor');
    await tester.tapKey('reason-send');
    expect(fakes.reviews.calls, ['reject ${first.id} r1 Saat görünmüyor']);
  });

  testWidgets('asking for more proof: the reason is optional, once', (
    tester,
  ) async {
    await tester.openApp('/check-ins/${first.id}/review', fakes);
    await tester.tapKey('decide-requestMoreProof');
    await tester.tapKey('reason-send');
    expect(fakes.reviews.calls, ['requestMoreProof ${first.id} r1 null']);
    fakes.checkIns
        .live(first.id)
        .emit(first.copyWith(extraProofUsed: true, revision: 'r2'));
    goTo(tester, '/home');
    await tester.settle();
    goTo(tester, '/check-ins/${first.id}/review');
    await tester.settle();
    expect(tester.byKey('decide-approve'), findsOne);
    expect(tester.byKey('decide-requestMoreProof'), findsNothing);
  });

  testWidgets('a decision is about what was seen (BR-11)', (tester) async {
    tester.useTallScreen();
    fakes.reviews.failures.add(const Failure.checkIn(CheckInErrorCode.changed));
    final l10n = await tester.openApp('/check-ins/${first.id}/review', fakes);
    await tester.tapKey('decide-reject');
    // The player changes it while the reason is being written.
    fakes.checkIns
        .live(first.id)
        .emit(first.copyWith(revision: 'r2', note: 'Yeni not'));
    await tester.enterText(tester.byKey('reason'), 'Saat görünmüyor');
    await tester.tapKey('reason-send');
    expect(fakes.reviews.calls, ['reject ${first.id} r1 Saat görünmüyor']);
    expect(find.text(l10n.errorCheckInChanged), findsOne);
    expect(find.text('Yeni not'), findsOne);
    await tester.tapKey('decide-approve');
    expect(fakes.reviews.calls.last, 'approve ${first.id} r2 null');
  });

  testWidgets('one decision at a time, also when it shows early', (
    tester,
  ) async {
    tester.useTallScreen();
    fakes.reviews.pending = Completer();
    final l10n = await tester.openApp('/check-ins/${first.id}/review', fakes);
    await tester.tapKey('decide-approve');
    expect(
      tester
          .widget<OutlinedButton>(
            find.ancestor(
              of: find.text(l10n.reviewReject),
              matching: find.byWidgetPredicate((w) => w is OutlinedButton),
            ),
          )
          .onPressed,
      isNull,
    );
    settle(first, CheckInStatus.approved);
    await tester.settle();
    expect(tester.byKey('review'), findsOne);
    fakes.reviews.pending!.complete();
    await tester.settle();
    expect(fakes.reviews.calls, hasLength(1));
    expect(find.text('Saat fotoğrafta görünüyor'), findsOne);
  });

  testWidgets('settled or deleted meanwhile: goes on with the next', (
    tester,
  ) async {
    tester.useTallScreen();
    fakes.reviews.failures.add(const Failure.checkIn(CheckInErrorCode.closed));
    final l10n = await tester.openApp('/check-ins/${first.id}/review', fakes);
    await tester.tapKey('decide-approve');
    expect(find.text(l10n.errorCheckInClosed), findsOne);
    expect(find.text('Saat fotoğrafta görünüyor'), findsOne);
    fakes.checkIns.live(second.id).fail(const Failure.notFound());
    await tester.settle();
    expect(find.text(l10n.checkInGone), findsOne);
    fakes.reviews.queue('c1').emit([]);
    await tester.tap(find.text(l10n.reviewNext));
    await tester.settle();
    expect(find.text(l10n.queueEmpty), findsOne);
  });

  testWidgets('nobody decides about their own or without being moderator', (
    tester,
  ) async {
    fakes.checkIns.put([checkIn()]);
    await tester.openApp('/check-ins/c1_u1_20270113/review', fakes);
    expect(tester.byKey('check-in'), findsOne);
    expect(tester.byKey('decide-approve'), findsNothing);

    fakes.challenges.put(activeChallenge());
    goTo(tester, '/check-ins/${first.id}/review');
    await tester.settle();
    expect(tester.byKey('check-in'), findsOne);
    expect(tester.byKey('decide-approve'), findsNothing);
    goTo(tester, queue);
    await tester.settle();
    expect(find.text((await trL10n()).queueNotModerator), findsOne);
  });

  testWidgets('the queue leaves out the own and the overdue', (tester) async {
    fakes.reviews.queue('c1').emit([
      checkIn(),
      checkIn(userId: 'u2', left: Duration.zero),
      second,
    ]);
    await tester.openApp(queue, fakes);
    expect(tester.byKey('review-c1_u1_20270113'), findsNothing);
    expect(tester.byKey('review-${first.id}'), findsNothing);
    expect(tester.byKey('review-${second.id}'), findsOne);
  });

  testWidgets('the queue: loading, an error with retry, no access', (
    tester,
  ) async {
    fakes.reviews.queue('c1').clear();
    final l10n = await tester.openApp(queue, fakes);
    expect(find.byType(Skeleton), findsWidgets);
    fakes.reviews.queue('c1').fail(const Failure.network());
    await tester.settle();
    expect(find.text(l10n.errorNetwork), findsOne);
    fakes.reviews.queue('c1').emit([second]);
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(tester.byKey('review-${second.id}'), findsOne);
    fakes.challenges.live('c1').fail(const Failure.permission());
    await tester.settle();
    expect(find.text(l10n.challengeNoAccess), findsOne);
  });

  testWidgets('fits at 200% text size', (tester) async {
    tester.useLargeText();
    await tester.openApp(queue, fakes);
    expect(tester.takeException(), isNull);
    await tester.tapKey('review-${first.id}');
    expect(tester.takeException(), isNull);
  });
}
