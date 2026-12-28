import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/reaction.dart';
import 'package:vow/features/comments/domain/entities/comment.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../../checkins/check_in_samples.dart';
import '../../checkins/presentation/check_in_app.dart';

void main() {
  late Fakes fakes;
  late CheckIn theirs;
  const id = 'c1_u2_20270113';
  const location = '/check-ins/$id';

  Comment comment(String id, {String by = 'u2', String? text}) => Comment(
    id: id,
    authorId: by,
    text: text ?? 'Yorum $id',
    author: PersonSnapshot(username: by, displayName: 'Eski $by'),
    createdAt: activeNow,
  );

  setUp(() {
    fakes = runningFakes();
    theirs = checkIn(userId: 'u2');
    fakes.checkIns.put([theirs]);
  });

  Finder inComments(Finder what) =>
      find.descendant(of: find.byKey(const Key('comments')), matching: what);
  TextField field(WidgetTester tester) =>
      tester.widget(find.byKey(const Key('comment-text')));

  group('comments', () {
    testWidgets('names from the record, or as they were when writing', (
      tester,
    ) async {
      tester.useTallScreen();
      fakes.comments.all.emit([
        comment('k3', by: 'admin'),
        comment('k2', by: 'u1'),
        comment('k1'),
      ]);
      final l10n = await tester.openApp(location, fakes);
      expect(inComments(find.text('Bora')), findsOne);
      expect(inComments(find.text(l10n.youLabel('Ayşe'))), findsOne);
      expect(inComments(find.text('Eski admin')), findsOne);
      double top(String id) => tester.getTopLeft(tester.byKey(id)).dy;
      expect(top('comment-text'), lessThan(top('comment-k3')));
      expect(top('comment-k3'), lessThan(top('comment-k1')));
      // Live.
      fakes.comments.all.emit([comment('k1')]);
      await tester.settle();
      expect(tester.byKey('comment-k3'), findsNothing);
    });

    testWidgets('empty leads to the input', (tester) async {
      tester.useTallScreen();
      await tester.openApp(location, fakes);
      expect(field(tester).focusNode!.hasFocus, isFalse);
      await tester.tapKey('comments-empty');
      expect(field(tester).focusNode!.hasFocus, isTrue);
    });

    testWidgets('loading and an error leave the check-in there', (
      tester,
    ) async {
      tester.useTallScreen();
      fakes.comments.all.clear();
      final l10n = await tester.openApp(location, fakes);
      expect(inComments(find.byType(Skeleton)), findsWidgets);
      expect(find.text('Bitti'), findsOne);
      fakes.comments.all.fail(const Failure.network());
      await tester.settle();
      expect(inComments(find.text(l10n.errorNetwork)), findsOne);
      expect(find.text('Bitti'), findsOne);
      await tester.tap(inComments(find.text(l10n.retry)));
      fakes.comments.all.emit([comment('k1')]);
      await tester.settle();
      expect(find.text('Yorum k1'), findsOne);
    });

    testWidgets('older ones on demand', (tester) async {
      tester.useTallScreen();
      tester.view.physicalSize = const Size(1200, 12000);
      fakes.comments.all.emit([for (var i = 0; i < 31; i++) comment('k$i')]);
      await tester.openApp(location, fakes);
      expect(tester.byKey('comment-k29'), findsOne);
      expect(tester.byKey('comment-k30'), findsNothing);
      await tester.tapKey('comments-older');
      expect(tester.byKey('comment-k0'), findsOne);
      expect(tester.byKey('comment-k30'), findsOne);
      expect(tester.byKey('comments-older'), findsNothing);
      expect(fakes.comments.limits, [30, 60]);
    });
  });

  group('writing', () {
    testWidgets('once, then the input is empty', (tester) async {
      tester.useTallScreen();
      await tester.openApp(location, fakes);
      IconButton send() => tester.widget(tester.byKey('comment-send'));
      expect(send().onPressed, isNull);
      await tester.enterText(tester.byKey('comment-text'), '   ');
      await tester.pump();
      expect(send().onPressed, isNull);
      await tester.enterText(tester.byKey('comment-text'), 'Bravo');
      final pending = fakes.comments.pending = Completer();
      await tester.tapKey('comment-send');
      expect(send().onPressed, isNull);
      expect(field(tester).enabled, isFalse);
      pending.complete();
      await tester.settle();
      expect(fakes.comments.calls, ['add $id u1 Bravo']);
      expect(field(tester).controller!.text, isEmpty);
      expect(fakes.analytics.events, contains('comment_added'));
    });

    testWidgets('a failure keeps the text', (tester) async {
      tester.useTallScreen();
      final l10n = await tester.openApp(location, fakes);
      fakes.comments.failures.addAll(const [
        Failure.network(),
        Failure.conflict(),
      ]);
      await tester.enterText(tester.byKey('comment-text'), 'Bravo');
      await tester.tapKey('comment-send');
      expect(find.text(l10n.errorNetwork), findsOne);
      expect(field(tester).controller!.text, 'Bravo');
      await tester.tapKey('comment-send');
      expect(find.text(l10n.errorConflict), findsOne);
      expect(field(tester).controller!.text, 'Bravo');
      expect(fakes.analytics.events, isNot(contains('comment_added')));
    });

    testWidgets('not more than the server takes', (tester) async {
      tester.useTallScreen();
      final l10n = await tester.openApp(location, fakes);
      await tester.enterText(tester.byKey('comment-text'), 'a' * 301);
      await tester.pump();
      expect(find.text(l10n.textTooLong(300)), findsOne);
      expect(
        tester.widget<IconButton>(tester.byKey('comment-send')).onPressed,
        isNull,
      );
    });

    testWidgets('scrolling away does not lose it', (tester) async {
      // Far enough down for the list to let go of it.
      fakes.checkIns.put([theirs.copyWith(note: 'Uzun bir not ' * 100)]);
      tester.view
        ..physicalSize = const Size(360, 320)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      fakes.comments.all.emit([for (var i = 0; i < 30; i++) comment('k$i')]);
      await tester.openApp(location, fakes);
      final list = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        tester.byKey('comment-text'),
        200,
        scrollable: list,
      );
      await tester.enterText(tester.byKey('comment-text'), 'Yarım');
      FocusManager.instance.primaryFocus?.unfocus();
      tester.state<ScrollableState>(list).position.jumpTo(0);
      await tester.settle();
      await tester.scrollUntilVisible(
        tester.byKey('comment-text'),
        200,
        scrollable: list,
      );
      expect(field(tester).controller!.text, 'Yarım');
    });

    for (final status in [ChallengeStatus.frozen, ChallengeStatus.cancelled]) {
      testWidgets('not while ${status.name}', (tester) async {
        tester.useTallScreen();
        fakes = runningFakes(activeChallenge(status: status));
        fakes.checkIns.put([theirs]);
        final l10n = await tester.openApp(location, fakes);
        expect(tester.byKey('comment-text'), findsNothing);
        expect(find.text(l10n.commentsClosed), findsOne);
        expect(find.text(l10n.commentsNone), findsOne);
        await tester.tapKey('reaction-fire');
        expect(fakes.checkIns.calls, isEmpty);
      });
    }

    testWidgets('below a missed day and one of my own, too', (tester) async {
      tester.useTallScreen();
      fakes.checkIns.put([
        checkIn(status: CheckInStatus.missed, note: null, mediaIds: []),
      ]);
      await tester.openApp('/check-ins/c1_u1_20270113', fakes);
      expect(tester.byKey('comment-text'), findsOne);
      await tester.tapKey('reaction-fire');
      expect(fakes.checkIns.calls, isEmpty);
    });
  });

  group('taking away', () {
    testWidgets('my own, after a question', (tester) async {
      tester.useTallScreen();
      fakes.comments.all.emit([comment('k1', by: 'u1')]);
      final l10n = await tester.openApp(location, fakes);
      await tester.tapKey('comment-menu-k1');
      expect(tester.byKey('comment-hide'), findsNothing);
      expect(tester.byKey('comment-report'), findsNothing);
      await tester.tapKey('comment-delete');
      expect(find.text(l10n.commentDeleteBody), findsOne);
      expect(fakes.comments.calls, isEmpty);
      await tester.tapKey('confirm-action');
      expect(fakes.comments.calls, ['delete k1']);
      expect(fakes.analytics.parameters.last, {'action': 'delete'});
    });

    testWidgets('the moderator hides', (tester) async {
      tester.useTallScreen();
      fakes = moderatingFakes();
      // Decided, so that the moderator is on S13 as well.
      fakes.checkIns.put([
        checkIn(userId: 'u2', status: CheckInStatus.approved, left: null),
      ]);
      fakes.comments.all.emit([comment('k1')]);
      await tester.openApp(location, fakes);
      await tester.tapKey('comment-menu-k1');
      expect(tester.byKey('comment-delete'), findsNothing);
      await tester.tapKey('comment-hide');
      await tester.tapKey('confirm-action');
      expect(fakes.comments.calls, ['hide k1 u1']);
      expect(fakes.analytics.parameters.last, {'action': 'hide'});
    });

    testWidgets('gone already is no error, anything else is', (tester) async {
      tester.useTallScreen();
      fakes.comments.all.emit([comment('k1', by: 'u1')]);
      final l10n = await tester.openApp(location, fakes);
      Future<void> delete({required bool isGone}) async {
        await tester.tapKey('comment-menu-k1');
        await tester.tapKey('comment-delete');
        final pending = fakes.comments.pending = Completer();
        await tester.tapKey('confirm-action');
        if (isGone) fakes.comments.all.emit(const []);
        await tester.settle();
        pending.complete();
        await tester.settle();
      }

      fakes.comments.failures.addAll(const [
        Failure.network(),
        Failure.conflict(),
      ]);
      await delete(isGone: false);
      expect(find.text(l10n.errorNetwork), findsOne);
      ScaffoldMessenger.of(tester.element(tester.byKey('comments')))
          .removeCurrentSnackBar();
      await tester.settle();
      await delete(isGone: true);
      expect(find.byType(SnackBar), findsNothing);
      expect(fakes.comments.calls, hasLength(2));
    });

    testWidgets('reporting says that it is about a comment', (tester) async {
      tester.useTallScreen();
      fakes.comments.all.emit([comment('k1')]);
      final l10n = await tester.openApp(location, fakes);
      await tester.tapKey('comment-menu-k1');
      expect(tester.byKey('comment-hide'), findsNothing);
      await tester.tapKey('comment-report');
      expect(find.text(l10n.commentReportBody), findsOne);
      await tester.enterText(tester.byKey('report-reason'), 'Hakaret');
      await tester.tapKey('report-send');
      expect(fakes.reports.reports, [
        ('u1', ReportTargetType.comment, 'k1', 'Hakaret'),
      ]);
    });
  });

  group('reactions', () {
    String label(AppLocalizations l10n, String name, int count) =>
        count == 0 ? name : l10n.reactionLabel(name, count);

    testWidgets('show at once, change, and are taken back', (tester) async {
      tester.useTallScreen();
      theirs = theirs.copyWith(reactions: {'mod': Reaction.fire});
      fakes.checkIns.put([theirs]);
      final l10n = await tester.openApp(location, fakes);
      final pending = fakes.checkIns.pending = Completer();
      await tester.tapKey('reaction-fire');
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(label(l10n, l10n.reactionFire, 2)),
        ),
        isSemantics(isButton: true, isSelected: true, hasTapAction: true),
      );
      // One at a time.
      await tester.tapKey('reaction-clap');
      expect(fakes.checkIns.calls, ['react $id fire']);
      pending.complete();
      await tester.settle();
      expect(find.text('🔥 2'), findsOne);

      fakes.checkIns.put([
        theirs.copyWith(reactions: {'mod': Reaction.fire, 'u1': Reaction.fire}),
      ]);
      await tester.settle();
      await tester.tapKey('reaction-clap');
      expect(find.text('🔥 1'), findsOne);
      expect(find.text('👏 1'), findsOne);
      await tester.tapKey('reaction-clap');
      expect(find.text('👏'), findsOne);
      expect(fakes.checkIns.calls.skip(1), [
        'react $id clap',
        'react $id null',
      ]);
      expect(fakes.analytics.parameters.map((p) => p['reaction']).nonNulls, [
        'fire',
        'clap',
        'none',
      ]);
    });

    testWidgets('stay on one line on a phone, also when one is chosen', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(360, 1600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      fakes.checkIns.put([
        theirs.copyWith(
          reactions: {for (final (i, r) in Reaction.values.indexed) 'x$i': r},
        ),
      ]);
      await tester.openApp(location, fakes);
      Set<double> lines() => {
        for (final r in Reaction.values)
          tester.getTopLeft(tester.byKey('reaction-${r.wire}')).dy,
      };
      expect(lines(), hasLength(1));
      await tester.tapKey('reaction-strong');
      expect(find.text('💪 2'), findsOne);
      expect(lines(), hasLength(1));
      for (final r in Reaction.values) {
        final size = tester.getSize(tester.byKey('reaction-${r.wire}'));
        expect(size.shortestSide, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('go back if the server refuses', (tester) async {
      tester.useTallScreen();
      final l10n = await tester.openApp(location, fakes);
      fakes.checkIns.failures.add(
        const Failure.checkIn(CheckInErrorCode.challengeNotActive),
      );
      final pending = fakes.checkIns.pending = Completer();
      await tester.tapKey('reaction-wow');
      expect(find.text('😮 1'), findsOne);
      pending.complete();
      await tester.settle();
      expect(find.text('😮 1'), findsNothing);
      expect(find.text(l10n.errorChallengeNotActive), findsOne);
    });
  });

  testWidgets('the moderator decides without comments and reactions, and what '
      'arrives there does not disturb', (tester) async {
    tester.useTallScreen();
    fakes = moderatingFakes();
    fakes.checkIns.put([theirs]);
    fakes.reviews.queue('c1').emit([theirs]);
    fakes.comments.all.emit([comment('k1')]);
    await tester.openApp('$location/review', fakes);
    expect(tester.byKey('review'), findsOne);
    expect(tester.byKey('comments'), findsNothing);
    fakes.checkIns.put([
      theirs.copyWith(reactions: {'u3': Reaction.fire}, commentCount: 1),
    ]);
    await tester.settle();
    expect(find.text('🔥 1'), findsNothing);
    await tester.tapKey('decide-approve');
    expect(fakes.reviews.calls, ['approve $id r1 null']);
  });

  for (final path in [location, '$location/review']) {
    testWidgets('$path stays on the photo that is shown', (tester) async {
      tester.useTallScreen();
      fakes = moderatingFakes();
      theirs = theirs.copyWith(mediaIds: ['photo-1', 'photo-2']);
      fakes.checkIns.put([theirs]);
      final l10n = await tester.openApp(path, fakes);
      await tester.drag(tester.byKey('proof-gallery'), const Offset(-1000, 0));
      await tester.settle();
      expect(find.text(l10n.photoIndex(2, 2)), findsOne);
      fakes.checkIns.put([
        theirs.copyWith(reactions: {'u3': Reaction.fire}, commentCount: 1),
      ]);
      await tester.settle();
      expect(find.text(l10n.photoIndex(2, 2)), findsOne);
      expect(tester.byKey('photo-photo-2').hitTestable(), findsOne);
    });
  }

  testWidgets('the feed counts both, and leaves out zeros', (tester) async {
    tester.useTallScreen();
    fakes.checkIns.feedPages = [
      Success([
        theirs.copyWith(
          reactions: {'u1': Reaction.fire, 'mod': Reaction.wow},
          commentCount: 3,
        ),
        checkIn(),
      ]),
    ];
    final l10n = await tester.openApp('/challenges/c1', fakes);
    await tester.tap(find.text(l10n.challengeTabFeed));
    await tester.settle();
    expect(find.text('🔥😮 2'), findsOne);
    expect(find.bySemanticsLabel(RegExp(l10n.reactionCount(2))), findsWidgets);
    expect(find.bySemanticsLabel(RegExp(l10n.commentCount(3))), findsWidgets);
    expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsOne);
  });

  for (final language in ['tr', 'en']) {
    testWidgets('fits at 200% text size ($language)', (tester) async {
      tester.useLargeText();
      const long = 'Abdurrahmangazi Karamehmetoğulları Uzunisimli';
      fakes.comments.all.emit([
        comment('k1', by: 'admin', text: 'Uzun bir yorum ' * 15).copyWith(
          author: const PersonSnapshot(username: 'x', displayName: long),
        ),
      ]);
      fakes.checkIns.put([
        theirs.copyWith(
          reactions: {for (final (i, r) in Reaction.values.indexed) 'x$i': r},
        ),
      ]);
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await pumpVowApp(
        tester,
        auth: FakeAuthRepository(initial: verifiedUser),
        users: usersWithFriends(),
        fakes: fakes,
      );
      goTo(tester, location);
      await tester.settle();
      await tester.scrollUntilVisible(
        find.text(long),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
      await tester.enterText(tester.byKey('comment-text'), 'a' * 301);
      await tester.settle();
      expect(tester.takeException(), isNull);
    });
  }
}
