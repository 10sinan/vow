import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';

import '../../../helpers/pump_app.dart';
import '../../challenges/challenge_samples.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../../checkins/check_in_samples.dart';
import '../../checkins/presentation/check_in_app.dart';

ChallengeParticipant _scored(
  String uid,
  String name, {
  int score = 0,
  int streak = 0,
  int approved = 0,
  int penalties = 0,
  int? rank,
  ParticipantStatus status = ParticipantStatus.active,
}) => participant(uid, name: name, status: status).copyWith(
  score: score,
  currentStreak: streak,
  // Not the one that is shown.
  longestStreak: streak + 7,
  approvedCount: approved,
  penaltyCount: penalties,
  rank: rank,
);

/// `c1` with `u1` behind Bora, and somebody who left.
Fakes _scoredFakes([Challenge? challenge]) {
  final c = challenge ?? activeChallenge();
  return runningFakes(c)
    ..challenges.put(
      c,
      members: [
        _scored('u1', 'Ayşe', score: 36, streak: 3, approved: 3),
        _scored('u2', 'Bora', score: 41, streak: 1, approved: 4, penalties: 2),
        _scored('u3', 'Can', score: -5, status: ParticipantStatus.left),
        participant('mod', name: 'Hakan', role: ChallengeRole.moderator),
      ],
    );
}

void main() {
  late Fakes fakes;
  setUp(() => fakes = _scoredFakes());

  const screen = '/challenges/c1';
  const table = '/challenges/c1/leaderboard';

  testWidgets('three tabs; the route opens the third', (tester) async {
    for (final status in [
      ChallengeStatus.active,
      ChallengeStatus.frozen,
      ChallengeStatus.completed,
    ]) {
      fakes = _scoredFakes(activeChallenge(status: status));
      await tester.pumpWidget(const SizedBox());
      final l10n = await tester.openApp(screen, fakes);
      expect(find.byType(Tab), findsNWidgets(3), reason: status.name);
      expect(find.text(l10n.challengeTabLeaderboard), findsOne);
      expect(fakes.analytics.events, isNot(contains('leaderboard_viewed')));
      goTo(tester, table);
      await tester.settle();
      expect(tester.byKey('leaderboard-u1'), findsOne, reason: status.name);
    }
  });

  testWidgets('rank, name, score, streak and penalties per row', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final l10n = await tester.openApp(table, fakes);
    final rows = [
      for (final uid in ['u2', 'u1', 'u3'])
        tester.getTopLeft(tester.byKey('leaderboard-$uid')).dy,
    ];
    expect(rows, orderedEquals([...rows]..sort()));
    expect(tester.byKey('leaderboard-mod'), findsNothing);
    expect(find.text(l10n.youLabel('Ayşe')), findsOne);
    expect(find.text(l10n.scorePoints(36)), findsOne);
    expect(find.text(l10n.streakDays(3)), findsOne);
    expect(find.text(l10n.penaltyTotal(2)), findsOne);
    // One sentence per row (§8.3).
    expect(
      find.bySemanticsLabel('1. sıra, Bora, 41 puan, 1 gün seri, 2 ceza'),
      findsOne,
    );
    expect(
      find.bySemanticsLabel(
        '2. sıra, Ayşe (sen), 36 puan, 3 gün seri, ceza yok',
      ),
      findsOne,
    );
    expect(
      find.bySemanticsLabel('Ayrıldı, Can, -5 puan, 0 gün seri, ceza yok'),
      findsOne,
    );
    // My own row has an outline, the others do not.
    ShapeBorder? shapeOf(String uid) => tester
        .widget<Card>(
          find.descendant(
            of: tester.byKey('leaderboard-$uid'),
            matching: find.byType(Card),
          ),
        )
        .shape;
    expect(shapeOf('u1'), isNotNull);
    expect(shapeOf('u2'), isNull);
    expect(find.text(l10n.leaderboardEmpty), findsNothing);
    expect(fakes.analytics.events, ['leaderboard_viewed']);
    expect(fakes.analytics.parameters, [
      {'status': 'active'},
    ]);
    handle.dispose();
  });

  testWidgets('seen once per opening', (tester) async {
    final l10n = await tester.openApp(screen, fakes);
    await tester.tap(find.text(l10n.challengeTabLeaderboard));
    await tester.settle();
    // A new score rebuilds, which is not another opening.
    fakes.now = fakes.now.add(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    await tester.settle();
    expect(fakes.analytics.events, ['leaderboard_viewed']);
    await tester.tap(find.text(l10n.challengeTabSummary));
    await tester.settle();
    await tester.tap(find.text(l10n.challengeTabLeaderboard));
    await tester.settle();
    expect(fakes.analytics.events, [
      'leaderboard_viewed',
      'leaderboard_viewed',
    ]);
  });

  testWidgets('weeks in a weekly challenge', (tester) async {
    fakes = _scoredFakes(
      activeChallenge(
        settings: sampleSettings.copyWith(
          frequency: const Frequency(timesPerWeek: 3),
        ),
      ),
    );
    final l10n = await tester.openApp(table, fakes);
    expect(find.text(l10n.streakWeeks(3)), findsOne);
    expect(find.text(l10n.streakDays(3)), findsNothing);
  });

  testWidgets('nothing settled yet: the list with a hint (§9)', (tester) async {
    fakes = runningFakes();
    final l10n = await tester.openApp(table, fakes);
    expect(find.text(l10n.leaderboardEmpty), findsOne);
    expect(tester.byKey('leaderboard-u1'), findsOne);
    expect(tester.byKey('leaderboard-u2'), findsOne);
  });

  testWidgets('one miss is a result, even at 0 points', (tester) async {
    fakes.challenges.put(
      activeChallenge(),
      members: [participant('u1').copyWith(missedCount: 1)],
    );
    final l10n = await tester.openApp(table, fakes);
    expect(find.text(l10n.leaderboardEmpty), findsNothing);
  });

  testWidgets('results being settled after the last day (D14)', (tester) async {
    final l10n = await tester.openApp(screen, fakes);
    expect(find.text(l10n.resultsSettling), findsNothing);
    fakes.now = sampleSettings.schedule.end;
    await tester.pump(const Duration(minutes: 1));
    await tester.settle();
    expect(find.text(l10n.resultsSettling), findsOne);
    await tester.tap(find.text(l10n.challengeTabLeaderboard));
    await tester.settle();
    expect(find.text(l10n.resultsSettling), findsOne);
  });

  testWidgets('frozen after the last day is not being settled', (tester) async {
    fakes = _scoredFakes(activeChallenge(status: ChallengeStatus.frozen))
      ..now = sampleSettings.schedule.end;
    final l10n = await tester.openApp(screen, fakes);
    expect(find.text(l10n.resultsSettling), findsNothing);
  });

  group('completed', () {
    Fakes done(List<String> winners) {
      final c = activeChallenge(status: ChallengeStatus.completed)
          .copyWith(winnerIds: winners);
      return runningFakes(c)
        ..now = sampleSettings.schedule.end
        ..challenges.put(
          c,
          members: [
            _scored('u1', 'Ayşe', score: 90, approved: 3, rank: 1),
            _scored('u2', 'Bora', score: 10, approved: 1, rank: 2),
          ],
        );
    }

    testWidgets('winners above the calendar, without today or review', (
      tester,
    ) async {
      tester.useTallScreen();
      fakes = done(['u1']);
      final l10n = await tester.openApp(screen, fakes);
      expect(find.text(l10n.winnerTitle(1)), findsOne);
      expect(
        find.descendant(
          of: tester.byKey('result-card'),
          matching: find.text('Ayşe'),
        ),
        findsOne,
      );
      expect(find.text(l10n.calendarTitle), findsOne);
      expect(find.text(l10n.sectionToday), findsNothing);
      expect(tester.byKey('open-queue'), findsNothing);
      expect(find.text(l10n.resultsSettling), findsNothing);
    });

    testWidgets('several winners, marked in the table', (tester) async {
      fakes = done(['u1', 'u2']);
      final l10n = await tester.openApp(screen, fakes);
      expect(find.text(l10n.winnerTitle(2)), findsOne);
      expect(find.text('Ayşe, Bora'), findsOne);
      final handle = tester.ensureSemantics();
      // Read as one.
      expect(
        find.bySemanticsLabel('${l10n.winnerTitle(2)}\nAyşe, Bora'),
        findsOne,
      );
      await tester.tap(find.text(l10n.challengeTabLeaderboard));
      await tester.settle();
      expect(
        find.bySemanticsLabel(RegExp('${l10n.winnerTitle(1)}\$')),
        findsNWidgets(2),
      );
      for (final uid in ['u1', 'u2']) {
        expect(
          find.descendant(
            of: tester.byKey('leaderboard-$uid'),
            matching: find.byIcon(Icons.emoji_events_rounded),
          ),
          findsOne,
        );
      }
      handle.dispose();
    });

    testWidgets('nobody won', (tester) async {
      fakes = done([]);
      final l10n = await tester.openApp(screen, fakes);
      expect(find.text(l10n.noWinner), findsOne);
    });
  });

  testWidgets('loading and error are those of the screen', (tester) async {
    fakes = _scoredFakes();
    fakes.challenges.participants['c1']!.clear();
    final l10n = await tester.openApp(screen, fakes);
    goTo(tester, table);
    await tester.settle();
    expect(find.byType(Skeleton), findsWidgets);
    fakes.challenges.participants['c1']!.fail(const Failure.network());
    await tester.settle();
    expect(find.text(l10n.errorNetwork), findsOne);
    expect(find.text(l10n.retry), findsOne);
  });

  testWidgets('fits at 200% text size', (tester) async {
    tester.useLargeText();
    fakes = _scoredFakes(
      activeChallenge(status: ChallengeStatus.completed)
          .copyWith(winnerIds: ['u2']),
    );
    final l10n = await tester.openApp(screen, fakes);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(l10n.challengeTabLeaderboard));
    await tester.settle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the picture stands out from my own row', (tester) async {
    await tester.openApp(table, fakes);
    final row = tester.byKey('leaderboard-u1');
    final card = tester.widget<Card>(
      find.descendant(of: row, matching: find.byType(Card)),
    );
    final avatar = tester.widget<ColoredBox>(
      find.descendant(
        of: find.descendant(of: row, matching: find.byType(UserAvatar)),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(card.color, isNot(avatar.color));
    expect((card.shape! as RoundedRectangleBorder).side.width, greaterThan(0));
  });

  for (final language in ['tr', 'en']) {
    testWidgets('no tab is cut off at 200% ($language)', (tester) async {
      tester.useLargeText();
      await tester.openApp(screen, fakes);
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      await tester.settle();
      final labels = find.descendant(
        of: find.byType(Tab),
        matching: find.byType(RichText),
      );
      expect(labels, findsNWidgets(3));
      for (final label in tester.renderObjectList<RenderParagraph>(labels)) {
        expect(
          label.size.width,
          greaterThanOrEqualTo(label.getMaxIntrinsicWidth(double.infinity)),
          reason: label.text.toPlainText(),
        );
      }
    });
  }

  testWidgets('fits at 200% text size in English, with a long name', (
    tester,
  ) async {
    tester.useLargeText();
    const long = 'Abdurrahmangazi Karamehmetoğulları Uzunisimli';
    fakes.challenges.put(
      activeChallenge(),
      members: [_scored('u2', long, score: 41, penalties: 2)],
    );
    await tester.openApp(table, fakes);
    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    await tester.settle();
    expect(find.text('Penalties'), findsOne);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      tester.byKey('leaderboard-u2'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text(long), findsOne);
    expect(tester.takeException(), isNull);
  });
}
