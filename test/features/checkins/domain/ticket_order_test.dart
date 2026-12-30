import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/domain/services/ticket_order.dart';

import '../../challenges/challenge_samples.dart';
import '../check_in_samples.dart';

void main() {
  TicketCandidate candidate(
    String id,
    TodayState? state, {
    int? hours,
    int startsLater = 0,
  }) => (
    challenge: activeChallenge(
      id: id,
      settings: sampleSettings.copyWith(
        firstDay: sampleSettings.firstDay.addDays(startsLater),
      ),
    ),
    card: state == null
        ? null
        : (
            state: state,
            checkIn: null,
            until: hours == null ? null : activeNow.add(Duration(hours: hours)),
          ),
  );

  List<String> order(List<TicketCandidate> all) => [
    for (final c in [...all]..sort(compareTickets)) c.challenge.id,
  ];

  test('who waits for a proof comes first, the most urgent on top', () {
    expect(
      order([
        candidate('approved', TodayState.approved),
        candidate('late', TodayState.open, hours: 9),
        candidate('soon', TodayState.needsMoreProof, hours: 2),
        candidate('unknown', null),
      ]),
      ['soon', 'late', 'approved', 'unknown'],
    );
  });

  test('with the same time left, who started first', () {
    expect(
      order([
        candidate('a', TodayState.open, hours: 5, startsLater: 1),
        candidate('b', TodayState.open, hours: 5),
        candidate('c', TodayState.open, hours: 5),
      ]),
      ['b', 'c', 'a'],
    );
  });

  test('no proof is waited for before the window opens or after the time', () {
    expect(
      order([
        candidate('early', TodayState.notOpenYet, hours: 1, startsLater: 2),
        candidate('expired', TodayState.needsMoreProof, startsLater: 1),
        candidate('open', TodayState.open, hours: 9, startsLater: 3),
      ]),
      ['open', 'expired', 'early'],
    );
  });

  test('a decision leaves every ticket where it is', () {
    for (final state in [
      TodayState.inReview,
      TodayState.approved,
      TodayState.rejected,
      TodayState.appealed,
    ]) {
      expect(
        order([
          candidate('b', TodayState.inReview, startsLater: 1),
          candidate(
            'a',
            state,
            hours: state == TodayState.rejected ? 23 : null,
          ),
        ]),
        ['a', 'b'],
        reason: state.name,
      );
    }
  });

  test('waitsForProof', () {
    TodayCard card(TodayState state, {bool hasTime = true}) => (
      state: state,
      checkIn: checkIn(status: CheckInStatus.pendingReview),
      until: hasTime ? activeNow : null,
    );
    expect(waitsForProof(card(TodayState.open)), isTrue);
    expect(waitsForProof(card(TodayState.needsMoreProof)), isTrue);
    expect(
      waitsForProof(card(TodayState.needsMoreProof, hasTime: false)),
      isFalse,
    );
    expect(waitsForProof(card(TodayState.rejected)), isFalse);
  });
}
