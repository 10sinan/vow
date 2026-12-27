import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';

import '../../../helpers/pump_app.dart';
import '../../challenges/challenge_samples.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../../checkins/check_in_samples.dart';
import '../../checkins/presentation/check_in_app.dart';
import 'penalty_app.dart';

void main() {
  late Fakes fakes;
  setUp(() => fakes = runningFakes());

  const screen = '/challenges/c1/penalties';
  const mine = 'c1_u1_20270112';
  const theirs = 'c1_u2_20270112';

  ButtonStyleButton button(WidgetTester tester, String key) =>
      tester.widget(tester.byKey(key));

  testWidgets('the button on the leaderboard opens it', (tester) async {
    for (final status in [
      ChallengeStatus.active,
      ChallengeStatus.frozen,
      ChallengeStatus.completed,
    ]) {
      fakes = runningFakes(activeChallenge(status: status));
      await tester.pumpWidget(const SizedBox());
      final l10n = await tester.openApp('/challenges/c1/leaderboard', fakes);
      await tester.tapKey('penalties-open');
      expect(tester.byKey('penalties'), findsOne, reason: status.name);
      expect(find.text(l10n.penaltiesEmpty), findsOne);
    }
  });

  testWidgets('loading', (tester) async {
    fakes.penalties.of('c1').clear();
    await tester.openApp(screen, fakes);
    expect(find.byType(Skeleton), findsWidgets);
    expect(tester.byKey('penalties'), findsOne);
  });

  testWidgets('an error with retry', (tester) async {
    fakes.penalties.of('c1').fail(const Failure.network());
    final l10n = await tester.openApp(screen, fakes);
    expect(find.byType(AppErrorView), findsOne);
    final before = fakes.penalties.watched.length;
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(fakes.penalties.watched.length, greaterThan(before));
    fakes.penalties.of('c1').emit([penalty()]);
    await tester.settle();
    expect(tester.byKey('penalty-$mine'), findsOne);
  });

  testWidgets('no access', (tester) async {
    fakes.penalties.of('c1').fail(const Failure.permission());
    final l10n = await tester.openApp(screen, fakes);
    expect(find.text(l10n.challengeNoAccess), findsOne);
  });

  testWidgets('a clean record', (tester) async {
    final l10n = await tester.openApp(screen, fakes);
    expect(find.text('Temiz sicil! Bu düelloda ceza yok.'), findsOne);
    expect(find.text(l10n.penaltiesEmpty), findsOne);
  });

  testWidgets('who, when, why, what and how far', (tester) async {
    tester.useTallScreen();
    fakes.penalties.of('c1').emit([
      penalty(
        day: '20270111',
        type: PenaltyType.points,
        status: PenaltyStatus.applied,
      ),
      penalty(
        userId: 'u2',
        reason: PenaltyReason.rejected,
        status: PenaltyStatus.proofSubmitted,
        proofMediaIds: ['m1', 'm2'],
      ),
      penalty(
        type: PenaltyType.social,
        status: PenaltyStatus.waived,
        waiveReason: 'Hastaydı, raporu var',
      ),
    ]);
    final l10n = await tester.openApp(screen, fakes);
    final tops = [
      for (final id in [mine, theirs, 'c1_u1_20270111'])
        tester.getTopLeft(tester.byKey('penalty-$id')).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(find.text(l10n.youLabel('Ayşe')), findsNWidgets(2));
    expect(find.text('Bora'), findsOne);
    expect(
      find.text(l10n.penaltyTask('Gruba kahve ısmarla')),
      findsNWidgets(2),
    );
    // A task without points says nothing about points.
    expect(find.text(l10n.scorePoints(-5)), findsNWidgets(2));
    expect(find.text(l10n.scorePoints(0)), findsNothing);
    expect(find.text(l10n.penaltyStatusApplied), findsOne);
    expect(find.text(l10n.penaltyStatusProofSubmitted), findsOne);
    expect(find.text(l10n.penaltyStatusWaived), findsOne);
    expect(
      find.text(l10n.penaltyWaiveReason('Hastaydı, raporu var')),
      findsOne,
    );
    expect(fakes.proofPhotos.loads, [
      'penalties/c1/u2/$theirs/m1.jpg',
      'penalties/c1/u2/$theirs/m2.jpg',
    ]);
    final handle = tester.ensureSemantics();
    expect(
      find.bySemanticsLabel(l10n.penaltyPhotoLabel('Bora', '12 Oca', 1, 2)),
      findsOne,
    );
    handle.dispose();
    await tester.tapKey('penalty-photo-m1');
    expect(tester.byKey('photo-large'), findsOne);
    // A player decides nothing, and sends nothing for a settled one.
    for (final key in ['penalty-complete-', 'penalty-waive-']) {
      expect(tester.byKey('$key$theirs'), findsNothing);
    }
    expect(tester.byKey('penalty-proof-$mine'), findsNothing);
  });

  testWidgets('a waived one does not claim points any more', (tester) async {
    fakes.penalties.of('c1').emit([
      penalty(
        status: PenaltyStatus.waived,
        waiveReason: 'Hastaydı, raporu var',
      ),
    ]);
    final l10n = await tester.openApp(screen, fakes);
    expect(find.text(l10n.penaltyStatusWaived), findsOne);
    expect(find.text(l10n.scorePoints(-5)), findsNothing);
  });

  testWidgets('proof that waits: the words of US-04', (tester) async {
    fakes.penalties.of('c1').emit([
      penalty(status: PenaltyStatus.proofSubmitted, proofMediaIds: ['m1']),
    ]);
    await tester.openApp(screen, fakes);
    expect(find.text('Hakem bakıyor'), findsOne);
  });

  testWidgets('the player sends proof of their own', (tester) async {
    fakes.penalties.of('c1').emit([penalty()]);
    fakes.penalties.single(mine).emit(penalty());
    await tester.openApp(screen, fakes);
    expect(tester.byKey('penalty-complete-$mine'), findsNothing);
    await tester.tapKey('penalty-proof-$mine');
    expect(tester.byKey('penalty-proof'), findsOne);
  });

  group('the moderator', () {
    setUp(() {
      fakes = moderatingFakes();
      fakes.penalties.of('c1').emit([
        penalty(userId: 'u2'),
        penalty(
          userId: 'u3',
          type: PenaltyType.points,
          status: PenaltyStatus.applied,
        ),
      ]);
    });

    const points = 'c1_u3_20270112';

    testWidgets('confirms before completing', (tester) async {
      final l10n = await tester.openApp(screen, fakes);
      expect(tester.byKey('penalty-complete-$points'), findsNothing);
      await tester.tapKey('penalty-complete-$theirs');
      expect(find.text(l10n.penaltyCompleteTitle), findsOne);
      await tester.tap(find.text(l10n.cancel));
      await tester.settle();
      expect(fakes.penalties.calls, isEmpty);
      await tester.tapKey('penalty-complete-$theirs');
      await tester.tapKey('confirm-action');
      expect(fakes.penalties.calls, ['complete $theirs']);
      expect(find.text(l10n.penaltyCompleted), findsOne);
      final event = fakes.analytics.events.indexOf('penalty_resolved');
      expect(fakes.analytics.parameters[event], {'decision': 'complete'});
    });

    testWidgets('waives only with a reason', (tester) async {
      final l10n = await tester.openApp(screen, fakes);
      await tester.tapKey('penalty-waive-$points');
      expect(find.text(l10n.penaltyWaivePointsBody), findsOne);
      await tester.enterText(tester.byKey('reason'), 'kısa');
      await tester.tapKey('reason-send');
      expect(find.text(l10n.reasonTooShort(10)), findsOne);
      expect(fakes.penalties.calls, isEmpty);
      await tester.enterText(tester.byKey('reason'), '  Raporu vardı, hasta  ');
      await tester.tapKey('reason-send');
      expect(fakes.penalties.calls, ['waive $points Raporu vardı, hasta']);
      final event = fakes.analytics.events.indexOf('penalty_resolved');
      expect(fakes.analytics.parameters[event], {'decision': 'waive'});
    });

    testWidgets('a finished challenge gives no points back', (tester) async {
      fakes = runningFakes(
        activeChallenge(
          status: ChallengeStatus.completed,
          ownerId: 'u2',
          settings: sampleSettings.copyWith(moderatorId: 'u1'),
          memberIds: const ['u1', 'u2', 'u3'],
        ),
      );
      fakes.penalties.of('c1').emit([penalty(userId: 'u2')]);
      final l10n = await tester.openApp(screen, fakes);
      await tester.tapKey('penalty-waive-$theirs');
      expect(find.text(l10n.penaltyWaiveTaskBody), findsOne);
      expect(find.text(l10n.penaltyWaivePointsBody), findsNothing);
    });

    testWidgets('one decision at a time, a double tap sends one', (
      tester,
    ) async {
      final pending = fakes.penalties.pending = Completer();
      await tester.openApp(screen, fakes);
      await tester.tapKey('penalty-complete-$theirs');
      await tester.tap(tester.byKey('confirm-action'));
      await tester.tap(tester.byKey('confirm-action'), warnIfMissed: false);
      await tester.settle();
      for (final key in [
        'penalty-complete-$theirs',
        'penalty-waive-$theirs',
        'penalty-waive-$points',
      ]) {
        expect(button(tester, key).onPressed, isNull, reason: key);
      }
      expect(fakes.penalties.calls, ['complete $theirs']);
      pending.complete();
      await tester.settle();
      expect(button(tester, 'penalty-waive-$points').onPressed, isNotNull);
    });

    for (final (code, text) in [
      (
        CheckInErrorCode.penaltyClosed,
        (AppLocalizations l) => l.errorPenaltyClosed,
      ),
      (
        CheckInErrorCode.penaltyNotFound,
        (AppLocalizations l) => l.errorPenaltyNotFound,
      ),
    ]) {
      testWidgets('${code.name}: said, and the list read again', (
        tester,
      ) async {
        fakes.penalties.results.add(Err(Failure.checkIn(code)));
        final l10n = await tester.openApp(screen, fakes);
        final before = fakes.penalties.watched.length;
        await tester.tapKey('penalty-complete-$theirs');
        await tester.tapKey('confirm-action');
        expect(find.text(text(l10n)), findsOne);
        expect(fakes.penalties.watched.length, greaterThan(before));
        expect(fakes.analytics.events, isNot(contains('penalty_resolved')));
      });
    }

    testWidgets('a network failure keeps the list', (tester) async {
      fakes.penalties.results.add(const Err(Failure.network()));
      final l10n = await tester.openApp(screen, fakes);
      await tester.tapKey('penalty-complete-$theirs');
      await tester.tapKey('confirm-action');
      expect(find.text(l10n.errorNetwork), findsOne);
      expect(button(tester, 'penalty-complete-$theirs').onPressed, isNotNull);
    });
  });

  for (final language in ['tr', 'en']) {
    testWidgets('fits at 200% text size ($language)', (tester) async {
      tester.useLargeText();
      fakes = moderatingFakes();
      const long = 'Abdurrahmangazi Karamehmetoğulları Uzunisimli';
      fakes.challenges.put(
        activeChallenge(
          ownerId: 'u2',
          settings: sampleSettings.copyWith(moderatorId: 'u1'),
          memberIds: const ['u1', 'u2', 'u3'],
        ),
        members: [participant('u2', name: long)],
      );
      fakes.penalties.of('c1').emit([
        penalty(
          userId: 'u2',
          socialText: 'Uzun bir görev metni ' * 9,
          status: PenaltyStatus.proofSubmitted,
          proofMediaIds: ['m1', 'm2', 'm3'],
        ),
      ]);
      await tester.openApp(screen, fakes);
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      await tester.settle();
      expect(find.text(language == 'tr' ? 'Cezalar' : 'Penalties'), findsOne);
      expect(find.text(long), findsOne);
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        tester.byKey('penalty-waive-$theirs'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
      await tester.tapKey('penalty-waive-$theirs');
      expect(tester.takeException(), isNull);
    });
  }
}
