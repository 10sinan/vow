import 'dart:async';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show RichText;
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/moderation_error_code.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../../checkins/check_in_samples.dart';
import '../admin_samples.dart';
import 'admin_app.dart';

void main() {
  late Fakes fakes;
  setUp(() {
    fakes = Fakes()..now = reportedAt.add(const Duration(hours: 2));
    fakes.moderation.comment('k1').emit(moderatedComment());
  });

  const reason = 'Hakaret içeren bir yorum';

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(tester.byKey('decision-reason'), text);
    await tester.settle();
  }

  /// `u2`'s check-in, reported as `r1`.
  CheckIn reportedCheckIn([CheckIn? checkInOrDefault]) {
    final c = checkInOrDefault ?? checkIn(userId: 'u2');
    fakes.checkIns.put([c]);
    fakes.moderation.put([
      report(type: ReportTargetType.checkin, targetId: c.id),
    ]);
    return c;
  }

  group('a comment', () {
    testWidgets('is hidden and its author warned; the queue is next', (
      tester,
    ) async {
      tester.useTallScreen();
      final later = report(
        id: 'r2',
        at: reportedAt.add(const Duration(minutes: 5)),
      );
      fakes.moderation.put([report(), later]);
      final l10n = await tester.openAdmin('/admin', fakes);
      await tester.tapKey('admin-reports');
      await tester.tapKey('report-r1');
      expect(find.text('Hakaret ediyor'), findsOne);
      expect(find.text('Kaba bir yorum'), findsOne);
      expect(find.textContaining(l10n.adminReportCount(2)), findsOne);
      expect(find.text('Bora'), findsOne);

      // Nothing chosen: the report is unfounded, and no reason is asked for.
      expect(find.text(l10n.adminDismiss), findsOne);
      await tester.tapKey('content-remove');
      await tester.tapKey('account-warn');
      expect(find.text(l10n.adminReasonShown), findsOne);
      await tester.tapKey('decision-send');
      expect(find.text(l10n.reasonTooShort(10)), findsOne);
      expect(fakes.moderation.requests, isEmpty);

      await type(tester, reason);
      await tester.tapKey('decision-send');
      expect(find.text(l10n.adminConfirmRemoveComment), findsOne);
      await tester.tapKey('confirm-action');
      final request = fakes.moderation.requests.single;
      expect(request.targetId, 'k1');
      expect(request.decision.content, ContentAction.remove);
      expect(request.decision.account, AccountAction.warn);
      expect(request.decision.reason, reason);
      expect(request.revision, isNull);
      // Both reports were on the screen.
      expect(request.reportsUntil, later.createdAt);
      expect(tester.byKey('reports'), findsOne);
      expect(find.text(l10n.adminDone), findsOne);
      expect(fakes.analytics.events, isEmpty);
    });

    testWidgets('closing without doing anything asks nothing', (tester) async {
      tester.useTallScreen();
      fakes.moderation.put([report()]);
      final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
      await tester.tapKey('decision-send');
      final request = fakes.moderation.requests.single;
      expect(request.decision.doesNothing, isTrue);
      expect(request.reportsUntil, reportedAt);
      expect(find.text(l10n.adminDismissed), findsOne);
      // Opened from outside, there is nothing to go back to.
      expect(tester.byKey('reports'), findsOne);
    });

    testWidgets('one its author deleted can still be read (BR-08)', (
      tester,
    ) async {
      tester.useTallScreen();
      fakes.moderation
        ..put([report()])
        ..comment('k1').emit(moderatedComment(status: CommentStatus.deleted));
      final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
      expect(find.text('Kaba bir yorum'), findsOne);
      expect(find.text(l10n.adminCommentDeleted), findsOne);
      expect(tester.byKey('content-remove'), findsNothing);
      expect(tester.byKey('account-warn'), findsOne);
    });
  });

  group('a check-in', () {
    testWidgets('photos are blurred until they are tapped', (tester) async {
      tester.useTallScreen();
      final c = reportedCheckIn();
      final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
      expect(find.text(l10n.adminReveal), findsOne);
      expect(find.text('Bitti'), findsOne);
      await tester.tapKey('reveal');
      expect(find.text(l10n.adminReveal), findsNothing);
      await tester.tapKey('photo-${c.mediaIds.single}');
      expect(tester.byKey('photo-large'), findsOne);
    });

    testWidgets('is removed as the admin saw it when they decided', (
      tester,
    ) async {
      tester.useTallScreen();
      final c = reportedCheckIn();
      final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
      await tester.tapKey('content-remove');
      expect(find.text(l10n.adminReasonHidden), findsOne);
      await type(tester, reason);
      await tester.tapKey('decision-send');
      expect(find.text(l10n.adminConfirmRemoveCheckIn), findsOne);
      // The player changes it while the question is open.
      fakes.checkIns
          .live(c.id)
          .emit(c.copyWith(revision: 'r2', mediaIds: ['p2']));
      await tester.settle();
      fakes.moderation.failures.add(
        const Failure.moderation(ModerationErrorCode.contentChanged),
      );
      await tester.tapKey('confirm-action');
      expect(fakes.moderation.requests.single.revision, 'r1');
      // Look again: the new photo is blurred, what was written stays.
      expect(find.text(l10n.errorContentChanged), findsOne);
      expect(find.text(l10n.adminReveal), findsOne);
      expect(find.text(reason), findsOne);
      await tester.tapKey('decision-send');
      await tester.tapKey('confirm-action');
      final [first, second] = fakes.moderation.requests;
      expect(second.revision, 'r2');
      expect(second.actionId, isNot(first.actionId));
      expect(find.text(l10n.adminDone), findsOne);
    });

    testWidgets('says that a photo is newer than the report (BR-09)', (
      tester,
    ) async {
      tester.useTallScreen();
      reportedCheckIn();
      final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
      expect(find.text(l10n.adminPhotoChanged), findsNothing);
      fakes.moderation.photoTimes.emit({
        'photo-1': reportedAt.add(const Duration(minutes: 1)),
      });
      await tester.settle();
      expect(find.text(l10n.adminPhotoChanged), findsOne);
    });

    testWidgets('a missed day has nothing to remove', (tester) async {
      tester.useTallScreen();
      reportedCheckIn(
        checkIn(
          userId: 'u2',
          status: CheckInStatus.missed,
          mediaIds: const [],
          note: null,
        ),
      );
      final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
      expect(find.text(l10n.adminContentEmpty), findsOne);
      expect(tester.byKey('content-remove'), findsNothing);
    });

    testWidgets('gone, but not whose it was (BR-08)', (tester) async {
      tester.useTallScreen();
      const id = 'c1_u2_20270113';
      fakes.checkIns.live(id).fail(const Failure.notFound());
      fakes.moderation.put([
        report(type: ReportTargetType.checkin, targetId: id),
      ]);
      final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
      expect(find.text(l10n.adminContentGone), findsOne);
      expect(find.text('Bora'), findsOne);
      expect(tester.byKey('account-warn'), findsOne);
      await tester.tapKey('decision-send');
      expect(fakes.moderation.requests, hasLength(1));
    });
  });

  testWidgets('an ID somebody made up can only be closed (§11)', (
    tester,
  ) async {
    tester.useTallScreen();
    fakes.moderation.put([report(targetId: 'a/b')]);
    final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
    expect(find.text(l10n.adminContentGone), findsOne);
    expect(find.text(l10n.adminSubjectGone), findsOne);
    expect(tester.byKey('account-warn'), findsNothing);
    await tester.tapKey('decision-send');
    expect(fakes.moderation.requests.single.targetId, 'a/b');
  });

  testWidgets('a suspension says how long, a ban what it leads to', (
    tester,
  ) async {
    tester.useTallScreen();
    fakes.moderation.put([report(type: ReportTargetType.user, targetId: 'u2')]);
    final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
    await tester.tapKey('account-suspend');
    await tester.tapKey('days-7');
    await type(tester, reason);
    await tester.tapKey('decision-send');
    expect(find.text(l10n.adminConfirmSuspend(7)), findsOne);
    await tester.tap(find.text(l10n.cancel));
    await tester.settle();
    expect(fakes.moderation.requests, isEmpty);
    await tester.tapKey('account-ban');
    await tester.tapKey('decision-send');
    expect(find.text(l10n.adminConfirmBan), findsOne);
    await tester.tapKey('confirm-action');
    final decision = fakes.moderation.requests.single.decision;
    expect(decision.account, AccountAction.ban);
  });

  group('BR-16', () {
    testWidgets('nobody decides about themselves, not even to close it', (
      tester,
    ) async {
      tester.useTallScreen();
      fakes.moderation
        ..put([report()])
        ..comment('k1').emit(moderatedComment(authorId: 'u1'));
      final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
      expect(find.text(l10n.adminOwnSubject), findsOne);
      expect(tester.byKey('decision-send'), findsNothing);
    });

    testWidgets("another admin's content, but not their account", (
      tester,
    ) async {
      tester.useTallScreen();
      fakes.moderation.put([report()]);
      final users = adminUsers()
        ..others['u2'] = () => Stream.value(
          appUser(uid: 'u2', displayName: 'Bora', role: GlobalRole.admin),
        );
      final l10n = await tester.openAdmin(
        '/admin/reports/r1',
        fakes,
        users: users,
      );
      expect(find.text(l10n.adminSubjectIsAdmin), findsOne);
      expect(tester.byKey('content-remove'), findsOne);
      expect(tester.byKey('account-warn'), findsNothing);
    });
  });

  group('sending', () {
    testWidgets('the form is closed meanwhile; an answer that got lost is '
        'asked for under the same ID (§8.4)', (tester) async {
      tester.useTallScreen();
      fakes.moderation
        ..put([report()])
        ..pending = Completer()
        ..failures.add(const Failure.network());
      final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
      await tester.tapKey('account-warn');
      await type(tester, reason);
      await tester.tapKey('decision-send');
      await tester.tapKey('decision-send');
      expect(fakes.moderation.requests, hasLength(1));
      fakes.moderation.pending!.complete();
      await tester.settle();
      expect(find.text(l10n.errorNetwork), findsOne);
      expect(find.text(reason), findsOne);
      await tester.tapKey('decision-send');
      final [first, second] = fakes.moderation.requests;
      expect(second.actionId, first.actionId);
      expect(tester.byKey('reports'), findsOne);
    });

    testWidgets('the report closes before the answer arrives', (tester) async {
      tester.useTallScreen();
      fakes.moderation
        ..put([report()])
        ..pending = Completer();
      final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
      await tester.tapKey('decision-send');
      fakes.moderation.report('r1').emit(report(isOpen: false));
      await tester.settle();
      expect(find.text(l10n.adminReportClosed), findsNothing);
      fakes.moderation.pending!.complete();
      await tester.settle();
      expect(tester.byKey('reports'), findsOne);
      expect(find.text(l10n.adminDismissed), findsOne);
    });

    testWidgets('what was opened meanwhile stays open', (tester) async {
      tester.useTallScreen();
      fakes.moderation
        ..put([report()])
        ..pending = Completer();
      final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
      await tester.tapKey('decision-send');
      await tester.tapKey('report-subject');
      expect(tester.byKey('admin-user'), findsOne);
      fakes.moderation.pending!.complete();
      await tester.settle();
      expect(find.text(l10n.adminDismissed), findsOne);
      expect(tester.byKey('admin-user'), findsOne);
    });

    testWidgets('another admin was faster', (tester) async {
      tester.useTallScreen();
      fakes.moderation.put([report()]);
      final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
      fakes.moderation.report('r1').emit(report(isOpen: false));
      await tester.settle();
      expect(find.text(l10n.adminReportClosed), findsOne);
      expect(tester.byKey('decision-send'), findsNothing);
    });
  });

  group('states (§9)', () {
    testWidgets('reason and content load by themselves', (tester) async {
      tester.useTallScreen();
      fakes.moderation
        ..put([report()])
        ..comment('k1').clear();
      final l10n = await tester.openAdmin('/admin/reports/r1', fakes);
      expect(find.text('Hakaret ediyor'), findsOne);
      expect(find.byType(Skeleton), findsOne);
      expect(tester.byKey('decision-send'), findsNothing);
      fakes.moderation.comment('k1').fail(const Failure.network());
      await tester.settle();
      expect(find.text(l10n.errorNetwork), findsOne);
      fakes.moderation.comment('k1').emit(moderatedComment());
      await tester.tap(find.text(l10n.retry));
      await tester.settle();
      expect(find.text('Kaba bir yorum'), findsOne);
      expect(tester.byKey('decision-send'), findsOne);
    });

    testWidgets('no such report', (tester) async {
      fakes.moderation.report('nope').fail(const Failure.notFound());
      final l10n = await tester.openAdmin('/admin/reports/nope', fakes);
      expect(find.text(l10n.adminReportGone), findsOne);
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.useLargeText();
      reportedCheckIn();
      await tester.openAdmin('/admin/reports/r1', fakes);
      await tester.tapKey('account-suspend');
      await tester.tapKey('content-remove');
      await type(tester, reason);
      await tester.tapKey('decision-send');
      expect(tester.byKey('confirm-action'), findsOne);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the hint over a reported photo is whole with large text', (
      tester,
    ) async {
      tester.useLargeText();
      fakes.moderation.put([
        report(type: ReportTargetType.user, targetId: 'u2'),
      ]);
      final users = adminUsers()
        ..others['u2'] = () => Stream.value(
          appUser(
            uid: 'u2',
            displayName: 'Bora',
            photoUrl: 'https://x.co/p.jpg',
          ),
        );
      final l10n = await tester.openAdmin(
        '/admin/reports/r1',
        fakes,
        users: users,
      );
      final hint = tester.getRect(find.text(l10n.adminReveal));
      final box = tester.getRect(tester.byKey('reveal'));
      expect(box.top, lessThanOrEqualTo(hint.top));
      expect(box.bottom, greaterThanOrEqualTo(hint.bottom));
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text(l10n.adminReveal),
          matching: find.byType(RichText),
        ),
      );
      expect(
        text.getMaxIntrinsicHeight(text.size.width),
        lessThanOrEqualTo(text.size.height),
      );
    });
  });
}
