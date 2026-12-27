import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/domain/services/check_in_window.dart';

import '../../challenges/challenge_samples.dart';
import '../check_in_samples.dart';

/// Also run by the server (functions/src/domain/checkIn.test.ts).
List<Map<String, dynamic>> samples(String name) =>
    (jsonDecode(File('test/fixtures/$name.json').readAsStringSync()) as List)
        .cast();

ChallengeSettings withWindow(String zone, int start, int end) =>
    sampleSettings.copyWith(
      timezone: zone,
      checkInWindow: CheckInWindow(startMinute: start, endMinute: end),
    );

void main() {
  group('the window', () {
    for (final s in samples('check_in_windows')) {
      test('${s['why']}', () {
        final now = DateTime.parse(s['at'] as String);
        final settings = withWindow(
          s['zone'] as String,
          s['startMinute'] as int,
          s['endMinute'] as int,
        );
        final state = windowState(settings, now);
        expect(state.day.key, s['day']);
        expect(state.phase == WindowPhase.open, s['open']);
        expect(state.next.isAfter(now), isTrue);
      });
    }

    void expectNext(
      ChallengeSettings settings,
      String now,
      WindowPhase phase,
      String next,
    ) {
      final state = windowState(settings, DateTime.parse(now));
      expect((state.phase, state.next), (phase, DateTime.parse(next)));
      // It changes then, and not a moment earlier.
      final before = windowState(
        settings,
        state.next.subtract(const Duration(milliseconds: 1)),
      );
      final after = windowState(settings, state.next);
      expect((before.day, before.phase), (state.day, state.phase));
      expect((after.day, after.phase), isNot((state.day, state.phase)));
    }

    test('what comes next on an ordinary day', () {
      final settings = withWindow('Europe/Istanbul', 7 * 60, 20 * 60);
      expectNext(
        settings,
        '2027-01-13T03:59:59.999Z',
        WindowPhase.notOpenYet,
        '2027-01-13T04:00:00Z',
      );
      // The last minute belongs to the window.
      expectNext(
        settings,
        '2027-01-13T04:00:00Z',
        WindowPhase.open,
        '2027-01-13T17:01:00Z',
      );
      expectNext(
        settings,
        '2027-01-13T17:01:00Z',
        WindowPhase.closed,
        '2027-01-13T21:00:00Z',
      );
    });

    test('an opening time that the clock skips', () {
      // 02:30 does not exist on this day: 01:59 is followed by 03:00.
      expectNext(
        withWindow('Europe/Berlin', 150, 600),
        '2027-03-28T00:10:30Z',
        WindowPhase.notOpenYet,
        '2027-03-28T01:00:00Z',
      );
    });

    test('a day with one hour less', () {
      expectNext(
        withWindow('Europe/Berlin', 0, 600),
        '2027-03-28T00:30:00Z',
        WindowPhase.open,
        '2027-03-28T08:01:00Z',
      );
    });

    test('an hour that comes twice opens the window twice', () {
      final settings = withWindow('Europe/Berlin', 120, 150);
      expectNext(
        settings,
        '2027-10-31T00:10:00Z',
        WindowPhase.open,
        '2027-10-31T00:31:00Z',
      );
      expectNext(
        settings,
        '2027-10-31T00:40:00Z',
        WindowPhase.closed,
        '2027-10-31T01:00:00Z',
      );
      expectNext(
        settings,
        '2027-10-31T01:10:00Z',
        WindowPhase.open,
        '2027-10-31T01:31:00Z',
      );
    });
  });

  group('weeks', () {
    for (final s in samples('check_in_weeks')) {
      test('${s['why']}', () {
        CalendarDay day(String key) => CalendarDay.tryParse(s[key] as String)!;
        expect(weekOf(day('firstDay'), day('day')), (
          day('weekFirst'),
          day('weekLast'),
        ));
      });
    }

    final weekly = sampleSettings.copyWith(
      lastDay: CalendarDay(2027, 1, 24),
      frequency: const Frequency(timesPerWeek: 2),
    );

    test('what fills the target (BR-05)', () {
      for (final status in CheckInStatus.values) {
        final progress = weekProgress(weekly, [
          checkIn(status: status),
        ], activeDay);
        final counts =
            status != CheckInStatus.rejected && status != CheckInStatus.missed;
        expect(progress, (done: counts ? 1 : 0, target: 2), reason: '$status');
      }
    });

    test('other weeks do not count', () {
      final checkIns = [
        for (final day in [11, 17, 18]) checkIn(day: CalendarDay(2027, 1, day)),
      ];
      expect(weekProgress(weekly, checkIns, activeDay), (done: 2, target: 2));
      expect(weekProgress(weekly, checkIns, CalendarDay(2027, 1, 18)), (
        done: 1,
        target: 2,
      ));
    });

    test('there is no target if every day counts', () {
      expect(weekProgress(sampleSettings, [], activeDay), isNull);
    });
  });

  group('§6.2', () {
    const mine = 'u1';
    const player = 'u2';
    const moderator = 'mod';
    const left = 'gone';

    Set<CheckInAction> actions(
      CheckIn c, {
      String me = mine,
      Challenge? challenge,
      DateTime? now,
    }) => checkInActions(
      c,
      challenge ?? activeChallenge(),
      me: me,
      now: now ?? activeNow,
    );

    const edit = {CheckInAction.edit, CheckInAction.delete};
    const decide = {
      CheckInAction.approve,
      CheckInAction.reject,
      CheckInAction.requestMoreProof,
    };
    const appeal = {CheckInAction.approveAppeal, CheckInAction.rejectAppeal};
    const report = {CheckInAction.report};

    // status: (the player, the moderator)
    const table = <CheckInStatus, (Set<CheckInAction>, Set<CheckInAction>)>{
      CheckInStatus.pendingReview: (edit, decide),
      CheckInStatus.needsMoreProof: ({CheckInAction.addProof}, {}),
      CheckInStatus.approved: ({}, {}),
      CheckInStatus.autoApproved: ({}, {}),
      CheckInStatus.rejected: ({CheckInAction.appeal}, {}),
      CheckInStatus.appealed: ({}, appeal),
      CheckInStatus.missed: ({}, {}),
    };
    // There is nothing to report about a day without a proof.
    Set<CheckInAction> reportable(CheckInStatus status) =>
        status == CheckInStatus.missed ? {} : report;
    for (final status in CheckInStatus.values) {
      test(status.name, () {
        final (own, moderating) = table[status]!;
        final c = checkIn(status: status);
        expect(actions(c), own);
        expect(actions(c, me: moderator), {
          ...moderating,
          ...reportable(status),
        });
        expect(actions(c, me: player), reportable(status));
        expect(actions(c, me: left), isEmpty);
      });

      test('${status.name}: only reporting unless active', () {
        for (final s in ChallengeStatus.values) {
          if (s == ChallengeStatus.active) continue;
          final paused = activeChallenge(status: s);
          final c = checkIn(status: status);
          expect(actions(c, challenge: paused), isEmpty);
          expect(
            actions(c, me: moderator, challenge: paused),
            reportable(status),
          );
        }
      });

      test('${status.name}: the deadline is the first moment too late', () {
        final c = checkIn(status: status, left: Duration.zero);
        final before = activeNow.subtract(const Duration(milliseconds: 1));
        final (own, moderating) = table[status]!;
        // Editing depends on the window, not on the deadline.
        expect(
          actions(c),
          status == CheckInStatus.pendingReview ? edit : isEmpty,
        );
        expect(actions(c, me: moderator), reportable(status));
        expect(actions(c, now: before), own);
        expect(actions(c, me: moderator, now: before), {
          ...moderating,
          ...reportable(status),
        });
      });
    }

    test('whoever left can do nothing any more', () {
      final without = activeChallenge(memberIds: ['mod', 'u2']);
      for (final status in CheckInStatus.values) {
        expect(actions(checkIn(status: status), challenge: without), isEmpty);
      }
    });

    test('a decision ends editing, also after extra proof', () {
      expect(actions(checkIn(lastReviewId: 'x')), isEmpty);
    });

    test('editing ends with the window and with the day', () {
      final closing = activeChallenge(
        settings: withWindow('Europe/Istanbul', 5 * 60, 12 * 60),
      );
      final last = DateTime.utc(2027, 1, 13, 9, 0, 59);
      expect(actions(checkIn(), challenge: closing, now: last), edit);
      expect(
        actions(
          checkIn(),
          challenge: closing,
          now: last.add(const Duration(seconds: 1)),
        ),
        isEmpty,
      );
      expect(actions(checkIn(day: CalendarDay(2027, 1, 12))), isEmpty);
    });

    test('extra proof is asked for once', () {
      expect(actions(checkIn(extraProofUsed: true), me: moderator), {
        CheckInAction.approve,
        CheckInAction.reject,
        ...report,
      });
    });

    test('an appeal is made once', () {
      expect(
        actions(checkIn(status: CheckInStatus.rejected, appealUsed: true)),
        isEmpty,
      );
    });

    test('a rejection without a deadline is final', () {
      expect(
        actions(checkIn(status: CheckInStatus.rejected, left: null)),
        isEmpty,
      );
    });

    test('nobody decides on their own check-in (FR-RV-07)', () {
      final playing = activeChallenge(
        settings: sampleSettings.copyWith(allowModeratorAsPlayer: true),
      );
      final own = checkIn(userId: moderator);
      expect(actions(own, me: moderator, challenge: playing), edit);
      expect(
        actions(
          checkIn(userId: moderator, status: CheckInStatus.appealed),
          me: moderator,
          challenge: playing,
        ),
        isEmpty,
      );
    });

    test('a moderator who has not accepted decides nothing (BR-17)', () {
      final waiting = activeChallenge(
        moderatorAccepted: false,
        memberIds: ['u1', 'u2'],
      );
      expect(actions(checkIn(), me: moderator, challenge: waiting), isEmpty);
    });
  });

  group('calling in a new moderator (BR-17)', () {
    final gone = activeChallenge(
      moderatorAccepted: false,
      memberIds: ['u1', 'u2'],
    );
    bool can(Challenge c, {String me = 'u1', DateTime? now}) =>
        canReplaceModerator(c, me: me, now: now ?? activeNow);

    test('the owner, while there is none', () {
      expect(can(gone), isTrue);
      expect(can(gone, me: 'u2'), isFalse);
      expect(can(activeChallenge()), isFalse);
    });

    test('not when the owner has left', () {
      expect(can(gone.copyWith(memberIds: ['u2'])), isFalse);
    });

    test('only while it runs', () {
      for (final status in ChallengeStatus.values) {
        expect(
          can(gone.copyWith(status: status)),
          status == ChallengeStatus.active,
        );
      }
      final end = gone.endDate;
      expect(can(gone, now: end), isFalse);
      expect(
        can(gone, now: end.subtract(const Duration(milliseconds: 1))),
        isTrue,
      );
    });
  });

  group('the calendar (§9.2)', () {
    test('every state', () {
      const states = {
        CheckInStatus.pendingReview: DayState.inReview,
        CheckInStatus.needsMoreProof: DayState.inReview,
        CheckInStatus.appealed: DayState.inReview,
        CheckInStatus.approved: DayState.approved,
        CheckInStatus.autoApproved: DayState.approved,
        CheckInStatus.rejected: DayState.rejected,
        CheckInStatus.missed: DayState.missed,
      };
      for (final status in CheckInStatus.values) {
        final days = calendarDays(activeChallenge(), [
          checkIn(status: status),
        ], activeNow);
        expect(days[2].state, states[status], reason: '$status');
        expect(days[2].checkIn?.status, status);
      }
    });

    test('a missed day is one the server recorded', () {
      final days = calendarDays(activeChallenge(), [
        checkIn(
          day: CalendarDay(2027, 1, 11),
          status: CheckInStatus.missed,
          mediaIds: const [],
          left: null,
        ),
      ], activeNow);
      expect(days.take(2).map((d) => d.state), [
        DayState.missed,
        // Past, but without a record: not the app's to decide.
        DayState.none,
      ]);
    });

    test('days without a check-in', () {
      final days = calendarDays(activeChallenge(), [], activeNow);
      expect(days.map((d) => d.state), [
        DayState.none,
        DayState.none,
        DayState.today,
        for (var i = 0; i < 4; i++) DayState.upcoming,
      ]);
      expect(days.first.day, sampleSettings.firstDay);
      expect(days.last.day, sampleSettings.lastDay);
    });
  });

  group("today's card (§9.1)", () {
    TodayCard? card(
      List<CheckIn> checkIns, {
      Challenge? challenge,
      String me = 'u1',
      DateTime? now,
    }) => todayCard(
      challenge ?? activeChallenge(),
      checkIns,
      me: me,
      now: now ?? activeNow,
    );
    final windowed = activeChallenge(
      settings: withWindow('Europe/Istanbul', 7 * 60, 20 * 60),
    );

    test('before the window opens', () {
      final now = DateTime.utc(2027, 1, 13, 3);
      expect(card([], challenge: windowed, now: now), (
        state: TodayState.notOpenYet,
        checkIn: null,
        until: DateTime.utc(2027, 1, 13, 4),
      ));
    });

    test('while it is open', () {
      expect(card([], challenge: windowed), (
        state: TodayState.open,
        checkIn: null,
        until: DateTime.utc(2027, 1, 13, 17, 1),
      ));
    });

    test('after it closed', () {
      final now = DateTime.utc(2027, 1, 13, 18);
      expect(card([], challenge: windowed, now: now), (
        state: TodayState.closed,
        checkIn: null,
        until: null,
      ));
    });

    test('the weekly target comes before the window', () {
      final weekly = activeChallenge(
        settings: withWindow(
          'Europe/Istanbul',
          7 * 60,
          20 * 60,
        ).copyWith(frequency: const Frequency(timesPerWeek: 1)),
      );
      final done = [checkIn(day: CalendarDay(2027, 1, 12))];
      for (final hour in [3, 9, 18]) {
        final now = DateTime.utc(2027, 1, 13, hour);
        expect(
          card(done, challenge: weekly, now: now)?.state,
          TodayState.weekComplete,
        );
      }
      // Today's own check-in comes first, though.
      expect(card([checkIn()], challenge: weekly)?.state, TodayState.inReview);
    });

    test("today's check-in", () {
      final deadline = activeNow.add(const Duration(hours: 10));
      final table = {
        CheckInStatus.pendingReview: (TodayState.inReview, null),
        CheckInStatus.needsMoreProof: (TodayState.needsMoreProof, deadline),
        CheckInStatus.approved: (TodayState.approved, null),
        CheckInStatus.autoApproved: (TodayState.approved, null),
        CheckInStatus.rejected: (TodayState.rejected, deadline),
        CheckInStatus.appealed: (TodayState.appealed, null),
      };
      for (final MapEntry(key: status, value: (state, until))
          in table.entries) {
        final c = checkIn(status: status);
        expect(card([c]), (state: state, checkIn: c, until: until));
      }
      // Rejected for good.
      final closed = checkIn(
        status: CheckInStatus.rejected,
        left: null,
        appealUsed: true,
      );
      expect(card([closed]), (
        state: TodayState.rejected,
        checkIn: closed,
        until: null,
      ));
    });

    test('nobody else and no other time', () {
      expect(card([], me: 'mod'), isNull);
      expect(card([], me: 'stranger'), isNull);
      expect(
        card([], challenge: activeChallenge(memberIds: ['mod', 'u2'])),
        isNull,
      );
      for (final status in ChallengeStatus.values) {
        if (status == ChallengeStatus.active) continue;
        expect(card([], challenge: activeChallenge(status: status)), isNull);
      }
      final (start, end) = (
        sampleSettings.schedule.start,
        sampleSettings.schedule.end,
      );
      const moment = Duration(milliseconds: 1);
      expect(card([], now: start), isNotNull);
      expect(card([], now: start.subtract(moment)), isNull);
      expect(card([], now: end.subtract(moment)), isNotNull);
      expect(card([], now: end), isNull);
    });

    test('a moderator who plays has one', () {
      final playing = activeChallenge(
        settings: sampleSettings.copyWith(allowModeratorAsPlayer: true),
      );
      expect(card([], me: 'mod', challenge: playing), isNotNull);
    });
  });
}
