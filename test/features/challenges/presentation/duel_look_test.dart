import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_calendar.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/real_fonts.dart';
import '../../checkins/check_in_samples.dart';
import '../../checkins/presentation/check_in_app.dart';
import '../challenge_samples.dart';
import 'challenge_app.dart';

/// The look and the motion of a running challenge (Prompt 11 B).
void main() {
  setUpAll(loadRealFonts);

  late Fakes fakes;
  setUp(() => fakes = runningFakes());

  const screen = '/challenges/c1';
  const frame = Duration(milliseconds: 16);

  void phone(WidgetTester tester, {double width = 390, double height = 1600}) {
    tester.view
      ..physicalSize = Size(width, height)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  void reduceMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  /// `u1` with [mine] points against 99 and 91.
  void scores(int mine) => fakes.challenges.participants['c1']!.emit([
    participant('u1', name: 'Ayşe').copyWith(score: mine, approvedCount: 5),
    participant('u2', name: 'Bora').copyWith(score: 99, approvedCount: 6),
    participant('u3', name: 'Can').copyWith(score: 91, approvedCount: 4),
    participant('mod', name: 'Hakan', role: ChallengeRole.moderator),
  ]);

  double top(WidgetTester tester, String key) =>
      tester.getTopLeft(tester.byKey(key)).dy;

  /// How far a day or a row is folded open.
  double opened(WidgetTester tester, String key) => tester
      .widget<Transform>(
        find
            .ancestor(of: tester.byKey(key), matching: find.byType(Transform))
            .first,
      )
      .transform
      .entry(1, 1);

  group('calendar', () {
    testWidgets('a row is a week of the challenge', (tester) async {
      phone(tester);
      await tester.openApp(screen, fakes);
      await tester.settle();
      final first = sampleSettings.firstDay;
      final cells = [
        for (var i = 0; i < 7; i++)
          tester.getRect(tester.byKey('day-${first.addDays(i).key}')),
      ];
      expect({for (final c in cells) c.top}, hasLength(1));
      for (final c in cells) {
        expect(c.width, greaterThanOrEqualTo(48));
        expect(c.height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('of a long challenge the weeks around today, all on demand', (
      tester,
    ) async {
      phone(tester, height: 3000);
      fakes = runningFakes(
        activeChallenge(
          settings: sampleSettings.copyWith(
            firstDay: activeDay.addDays(-40),
            lastDay: activeDay.addDays(49),
          ),
        ),
      );
      final l10n = await tester.openApp(screen, fakes);
      final (early, today, late) = (
        'day-${activeDay.addDays(-40).key}',
        'day-${activeDay.key}',
        'day-${activeDay.addDays(49).key}',
      );
      expect(tester.byKey(today), findsOne);
      expect(tester.byKey(early), findsNothing);
      expect(tester.byKey(late), findsNothing);
      await tester.tap(find.text(l10n.calendarShowAll));
      await tester.settle();
      expect(tester.byKey(early), findsOne);
      expect(tester.byKey(late), findsOne);
      // Without folding all of them open again.
      expect(opened(tester, late), 1);
      await tester.tapKey('calendar-more');
      expect(tester.byKey(early), findsNothing);
    });

    testWidgets('what is below hardly moves when it arrives', (tester) async {
      phone(tester);
      fakes.challenges.current.emit([]);
      fakes.checkIns.own('c1').clear();
      final l10n = await tester.openApp(screen, fakes);
      double below() => tester.getTopLeft(find.text(l10n.termsWindow)).dy;
      final before = below();
      fakes.checkIns.own('c1').emit([]);
      await tester.settle();
      expect(find.byType(CheckInCalendar), findsOne);
      expect(below(), closeTo(before, 12));
    });

    testWidgets('folds open once, and can be used meanwhile', (tester) async {
      phone(tester);
      // Home would show a skeleton too, which never settles.
      fakes.challenges.current.emit([]);
      fakes.checkIns.put([checkIn()]);
      fakes.checkIns.own('c1').clear();
      await tester.openApp(screen, fakes);
      fakes.checkIns.own('c1').emit([checkIn()]);
      await tester.pump();
      await tester.pump();
      final day = 'day-${activeDay.key}';
      expect(opened(tester, day), lessThan(0.1));
      for (var i = 0; i < 70; i++) {
        await tester.pump(frame);
        // Never larger than at rest, which would blur the letters.
        expect(opened(tester, day), inInclusiveRange(0, 1));
      }
      expect(opened(tester, day), 1);

      await tester.tapKey('challenge-leaderboard-tab');
      final l10n = await trL10n();
      await tester.tap(find.text(l10n.challengeTabSummary));
      for (var i = 0; i < 30; i++) {
        await tester.pump(frame);
        if (tester.byKey(day).evaluate().isNotEmpty) {
          expect(opened(tester, day), 1);
        }
      }
      await tester.tapKey(day);
      expect(tester.byKey('check-in'), findsOne);
    });

    testWidgets('is open at once with reduced motion', (tester) async {
      phone(tester);
      reduceMotion(tester);
      fakes.checkIns.own('c1').clear();
      await tester.openApp(screen, fakes);
      fakes.checkIns.own('c1').emit([checkIn()]);
      await tester.pump();
      await tester.pump();
      expect(opened(tester, 'day-${activeDay.key}'), 1);
    });
  });

  group('leaderboard', () {
    const table = '/challenges/c1/leaderboard';

    testWidgets('a new order slides, without a jump', (tester) async {
      phone(tester);
      scores(94);
      final l10n = await tester.openApp(table, fakes);
      await tester.settle();
      final (mine, first) = (
        top(tester, 'leaderboard-u1'),
        top(tester, 'leaderboard-u2'),
      );
      expect(first, lessThan(mine));
      scores(111);
      await tester.pump();
      await tester.pump();
      // Still where they were seen.
      expect(top(tester, 'leaderboard-u1'), closeTo(mine, 1));
      expect(top(tester, 'leaderboard-u2'), closeTo(first, 1));
      var last = mine;
      for (var i = 0; i < 60; i++) {
        await tester.pump(frame);
        final now = top(tester, 'leaderboard-u1');
        expect(now, lessThanOrEqualTo(last + 0.01), reason: 'frame $i');
        expect(last - now, lessThan(8), reason: 'frame $i');
        last = now;
      }
      expect(last, first);
      expect(top(tester, 'leaderboard-u2'), mine);
      await tester.settle();
      expect(find.text(l10n.scorePoints(111)), findsOne);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a change on the way goes on from there', (tester) async {
      phone(tester);
      scores(94);
      await tester.openApp(table, fakes);
      await tester.settle();
      final mine = top(tester, 'leaderboard-u1');
      scores(111);
      for (var i = 0; i < 26; i++) {
        await tester.pump(frame);
      }
      final halfway = top(tester, 'leaderboard-u1');
      expect(halfway, lessThan(mine));
      scores(94);
      await tester.pump();
      await tester.pump(frame);
      expect(top(tester, 'leaderboard-u1'), closeTo(halfway, 8));
      await tester.settle();
      expect(top(tester, 'leaderboard-u1'), mine);
    });

    testWidgets('nothing moves with reduced motion', (tester) async {
      phone(tester);
      reduceMotion(tester);
      scores(94);
      final l10n = await tester.openApp(table, fakes);
      final first = top(tester, 'leaderboard-u2');
      scores(111);
      await tester.pump();
      await tester.pump();
      expect(top(tester, 'leaderboard-u1'), first);
      expect(find.text(l10n.scorePoints(111)), findsOne);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('new points in the same order do not slide', (tester) async {
      phone(tester);
      scores(94);
      await tester.openApp(table, fakes);
      await tester.settle();
      final mine = top(tester, 'leaderboard-u1');
      scores(97);
      for (var i = 0; i < 40; i++) {
        await tester.pump(frame);
        expect(top(tester, 'leaderboard-u1'), mine);
      }
    });

    testWidgets('somebody leaves and somebody joins', (tester) async {
      phone(tester);
      scores(94);
      await tester.openApp(table, fakes);
      await tester.settle();
      fakes.challenges.participants['c1']!.emit([
        participant('u1', name: 'Ayşe').copyWith(score: 94, approvedCount: 5),
        participant('u4', name: 'Deniz').copyWith(score: 100, approvedCount: 6),
      ]);
      await tester.settle();
      await tester.settle();
      expect(tester.byKey('leaderboard-u2'), findsNothing);
      expect(
        top(tester, 'leaderboard-u4'),
        lessThan(top(tester, 'leaderboard-u1')),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('fits', () {
    /// As much as there can be: a long title and penalty, all kinds of days,
    /// 90 of them, notes and long names.
    Fakes full(ChallengeStatus status) {
      const long = 'Abdurrahmangazi Karamehmetoğulları';
      final c = activeChallenge(
        status: status,
        settings: sampleSettings.copyWith(
          title:
              'Her sabah güneş doğmadan önce sahilde en az beş kilometre koş',
          lastDay: sampleSettings.firstDay.addDays(89),
          penaltyRule: const PenaltyRule(
            type: PenaltyType.both,
            socialText: 'Kaçıran, bütün gruba serpme kahvaltı ısmarlar',
          ),
        ),
      ).copyWith(winnerIds: const ['u1', 'u2']);
      final fakes = runningFakes(c)
        ..challenges.put(
          c,
          members: [
            participant(
              'u1',
              name: long,
            ).copyWith(score: -1250, currentStreak: 13, penaltyCount: 12),
            participant('u2', name: long).copyWith(score: 1250),
            participant('u3', name: 'Can', status: ParticipantStatus.left),
            participant('mod', name: long, role: ChallengeRole.moderator),
          ],
        );
      fakes.checkIns
        ..put([
          checkIn(status: CheckInStatus.needsMoreProof),
          for (final (i, s) in CheckInStatus.values.indexed)
            checkIn(day: activeDay.addDays(-1 - i), status: s, left: null),
        ])
        ..feedPages = [
          Success([
            for (final (i, s) in CheckInStatus.values.indexed)
              checkIn(
                userId: 'u2',
                day: activeDay.addDays(-i),
                status: s,
                left: null,
              ).copyWith(note: 'Sahil bugün buz gibiydi, yine de bitti.' * 3),
          ]),
        ];
      return fakes;
    }

    for (final locale in ['tr', 'en']) {
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final brightness in Brightness.values) {
          testWidgets('320 dp, $locale, $scale, ${brightness.name}', (
            tester,
          ) async {
            phone(tester, width: 320, height: 5000);
            tester.platformDispatcher
              ..textScaleFactorTestValue = scale
              ..platformBrightnessTestValue = brightness;
            addTearDown(tester.platformDispatcher.clearAllTestValues);
            for (final status in [
              ChallengeStatus.active,
              ChallengeStatus.frozen,
              ChallengeStatus.completed,
            ]) {
              await tester.pumpWidget(const SizedBox());
              await tester.openApp(screen, full(status));
              tester.platformDispatcher.localesTestValue = [Locale(locale)];
              await tester.settle();
              final l10n = AppLocalizations.of(
                tester.element(tester.byKey('challenge')),
              );
              expect(l10n.localeName, locale);
              expect(tester.byKey('player-u3'), findsOne);
              expect(tester.takeException(), isNull, reason: status.name);
              for (final tab in ['feed', 'leaderboard']) {
                await tester.tapKey('challenge-$tab-tab');
                expect(
                  tester.takeException(),
                  isNull,
                  reason: '${status.name}, $tab',
                );
              }
              expect(tester.byKey('leaderboard-u3'), findsOne);
            }
          });
        }
      }
    }
  });
}
