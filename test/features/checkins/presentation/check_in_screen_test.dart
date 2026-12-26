import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../check_in_samples.dart';
import 'check_in_app.dart';

void main() {
  late Fakes fakes;
  setUp(() => fakes = runningFakes());

  const today = 'c1_u1_20270113';
  const mine = '/check-ins/$today';
  const theirs = '/check-ins/c1_u2_20270113';

  testWidgets('photos, note, status, time and the decisions', (tester) async {
    tester.useTallScreen();
    fakes.checkIns.put([
      checkIn(
        userId: 'u2',
        status: CheckInStatus.appealed,
        mediaIds: ['photo-1', 'photo-2'],
        appealUsed: true,
        appealReason: 'Saat fotoğrafta görünüyor',
      ),
    ]);
    fakes.proofPhotos.media('c1_u2_20270113').emit([
      (id: 'photo-1', source: ProofSource.gallery),
      (id: 'photo-2', source: ProofSource.camera),
    ]);
    fakes.reviews.history('c1_u2_20270113').emit([
      CheckInReview(
        id: 'a',
        reviewerId: 'mod',
        decision: ReviewDecision.reject,
        reason: 'Saat görünmüyor',
        createdAt: activeNow,
      ),
      const CheckInReview(
        id: 'b',
        reviewerId: 'u2',
        decision: ReviewDecision.appeal,
        reason: 'Saat fotoğrafta görünüyor',
      ),
    ]);
    final l10n = await tester.openApp(theirs, fakes);
    expect(find.text(l10n.checkInOf('Bora', '13 Oca')), findsOne);
    expect(find.text('Bitti'), findsOne);
    expect(find.text(l10n.checkInStatusAppealed), findsOne);
    expect(find.text(l10n.timeLeft(l10n.durationHours(10, 0))), findsOne);
    expect(find.text('Saat fotoğrafta görünüyor'), findsOne);
    expect(find.text(l10n.decisionReject), findsOne);
    expect(find.text('Saat görünmüyor'), findsOne);
    expect(find.text(l10n.decisionAppeal), findsOne);
    expect(find.text(l10n.photoFromGallery), findsOne);
    expect(find.text(l10n.photoIndex(1, 2)), findsOne);
    // The button itself has the name, not only the photo in it.
    expect(
      tester.getSemantics(
        find.bySemanticsLabel(l10n.photoLabel('Bora', '13 Oca', 1, 2)),
      ),
      isSemantics(isButton: true, hasTapAction: true),
    );
    await tester.drag(tester.byKey('proof-gallery'), const Offset(-1000, 0));
    await tester.settle();
    expect(find.text(l10n.photoIndex(2, 2)), findsOne);
    expect(find.text(l10n.photoFromGallery), findsNothing);
    await tester.tapKey('photo-photo-2');
    expect(tester.byKey('photo-large'), findsOne);
  });

  testWidgets('a photo that does not open can be tried again', (tester) async {
    const path = 'proofs/c1/u1/$today/photo-1.jpg';
    fakes.checkIns.put([checkIn()]);
    fakes.proofPhotos.loadFailures[path] = const Failure.network();
    final l10n = await tester.openApp(mine, fakes);
    expect(find.text(l10n.photoFailed), findsOne);
    fakes.proofPhotos.loadFailures.clear();
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(find.text(l10n.photoFailed), findsNothing);
    expect(fakes.proofPhotos.loads, [path, path]);
  });

  testWidgets('deleting asks first, sends the version seen and closes', (
    tester,
  ) async {
    fakes.checkIns.put([checkIn()]);
    final l10n = await tester.openApp('/challenges/c1', fakes);
    await tester.tapKey('day-20270113');
    await tester.tapKey('check-in-menu');
    expect(tester.byKey('check-in-report'), findsNothing);
    await tester.tapKey('check-in-delete');
    fakes.checkIns.put([checkIn(revision: 'r2')]);
    await tester.tapKey('confirm-action');
    expect(fakes.checkIns.calls, ['delete $today r1']);
    expect(find.text(l10n.checkInDeleted), findsOne);
    expect(tester.byKey('check-in'), findsNothing);
    expect(tester.byKey('challenge'), findsOne);
    expect(fakes.analytics.events, contains('checkin_deleted'));
  });

  testWidgets('deleting closes once, even if it vanishes first', (
    tester,
  ) async {
    fakes.checkIns
      ..put([checkIn()])
      ..pending = Completer();
    await tester.openApp('/challenges/c1', fakes);
    await tester.tapKey('day-20270113');
    await tester.tapKey('check-in-menu');
    await tester.tapKey('check-in-delete');
    await tester.tapKey('confirm-action');
    fakes.checkIns.live(today).fail(const Failure.notFound());
    await tester.settle();
    fakes.checkIns.pending!.complete();
    await tester.settle();
    expect(tester.byKey('challenge'), findsOne);
  });

  testWidgets('a deletion the server refuses', (tester) async {
    fakes.checkIns
      ..put([checkIn()])
      ..failures.add(const Failure.checkIn(CheckInErrorCode.changed));
    final l10n = await tester.openApp(mine, fakes);
    await tester.tapKey('check-in-menu');
    await tester.tapKey('check-in-delete');
    await tester.tapKey('confirm-action');
    expect(find.text(l10n.errorCheckInChanged), findsOne);
    expect(tester.byKey('check-in'), findsOne);
  });

  testWidgets('an appeal needs a reason', (tester) async {
    fakes.checkIns.put([
      checkIn(status: CheckInStatus.rejected, lastReviewId: 'x'),
    ]);
    final l10n = await tester.openApp(mine, fakes);
    expect(find.text(l10n.appealTimeLeft(l10n.durationHours(10, 0))), findsOne);
    await tester.tapKey('check-in-appeal');
    await tester.enterText(tester.byKey('reason'), '  kısa    ');
    await tester.tapKey('reason-send');
    expect(find.text(l10n.reasonTooShort(10)), findsOne);
    expect(fakes.checkIns.calls, isEmpty);
    await tester.enterText(tester.byKey('reason'), ' Saat görünüyor ');
    await tester.tapKey('reason-send');
    expect(fakes.checkIns.calls, ['appeal $today Saat görünüyor']);
    expect(find.text(l10n.checkInAppealed), findsOne);
    expect(fakes.analytics.events, contains('checkin_appealed'));
  });

  testWidgets('a rejection is final after the appeal', (tester) async {
    fakes.checkIns.put([
      checkIn(status: CheckInStatus.rejected, appealUsed: true, left: null),
    ]);
    final l10n = await tester.openApp(mine, fakes);
    expect(find.text(l10n.checkInFinal), findsOne);
    expect(tester.byKey('check-in-appeal'), findsNothing);
  });

  testWidgets('the time runs out while the screen is open', (tester) async {
    fakes.checkIns.put([
      checkIn(
        status: CheckInStatus.needsMoreProof,
        left: const Duration(minutes: 1),
      ),
    ]);
    final l10n = await tester.openApp(mine, fakes);
    expect(tester.byKey('check-in-add-proof'), findsOne);
    expect(find.text(l10n.timeLeft(l10n.durationMinutes(1))), findsOne);
    fakes.now = activeNow.add(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    await tester.settle();
    expect(tester.byKey('check-in-add-proof'), findsNothing);
    expect(find.text(l10n.checkInSettling), findsOne);
  });

  testWidgets('reporting somebody else, with a reason', (tester) async {
    fakes.checkIns.put([checkIn(userId: 'u2')]);
    final l10n = await tester.openApp(theirs, fakes);
    expect(tester.byKey('check-in-edit'), findsNothing);
    await tester.tapKey('check-in-menu');
    expect(tester.byKey('check-in-delete'), findsNothing);
    await tester.tapKey('check-in-report');
    expect(find.text(l10n.checkInReportBody), findsOne);
    await tester.enterText(tester.byKey('report-reason'), 'Uygunsuz');
    await tester.tapKey('report-send');
    expect(fakes.reports.reports, [
      ('u1', ReportTargetType.checkin, 'c1_u2_20270113', 'Uygunsuz'),
    ]);
    expect(find.text(l10n.userReportSent), findsOne);
    expect(fakes.analytics.events, contains('checkin_reported'));
  });

  testWidgets('a frozen challenge only shows', (tester) async {
    fakes = runningFakes(activeChallenge(status: ChallengeStatus.frozen));
    fakes.checkIns.put([checkIn()]);
    final l10n = await tester.openApp(mine, fakes);
    expect(find.text(l10n.checkInStatusInReview), findsOne);
    expect(tester.byKey('check-in-edit'), findsNothing);
    expect(tester.byKey('check-in-menu'), findsNothing);
  });

  testWidgets('loading, an error with retry, and gone', (tester) async {
    final l10n = await tester.openApp(mine, fakes);
    expect(find.byType(Skeleton), findsWidgets);
    fakes.checkIns.live(today).fail(const Failure.network());
    await tester.settle();
    expect(find.text(l10n.errorNetwork), findsOne);
    fakes.checkIns.live(today).emit(checkIn());
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(tester.byKey('check-in'), findsOne);
    // The membership ends while the screen is open (§11).
    fakes.checkIns.live(today).fail(const Failure.permission());
    await tester.settle();
    expect(find.text(l10n.checkInGone), findsOne);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits at 200% text size', (tester) async {
    tester.useLargeText();
    fakes.checkIns.put([
      checkIn(status: CheckInStatus.rejected, mediaIds: ['photo-1', 'photo-2']),
    ]);
    await tester.openApp(mine, fakes);
    expect(tester.takeException(), isNull);
    await tester.tapKey('check-in-appeal');
    expect(tester.takeException(), isNull);
  });
}
