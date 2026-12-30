import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';

/// A challenge with what there is to do in it today; `null` while that is not
/// known.
typedef TicketCandidate = ({Challenge challenge, TodayCard? card});

/// Whether today's proof still has to come from the player.
bool waitsForProof(TodayCard card) =>
    card.until != null &&
    (card.state == TodayState.open || card.state == TodayState.needsMoreProof);

/// The order of the tickets on the home screen; the first is the big one
/// (modules/checkins-review §9.1): who waits for a proof, by the time that is
/// left, then everything else. A decision does not change the order, so the
/// stamp lands on a ticket that stays where it is.
int compareTickets(TicketCandidate a, TicketCandidate b) {
  int group(TodayCard? card) => card == null
      ? 2
      : waitsForProof(card)
      ? 0
      : 1;
  final (first, second) = (group(a.card), group(b.card));
  if (first != second) return first.compareTo(second);
  if (first == 0) {
    final left = a.card!.until!.compareTo(b.card!.until!);
    if (left != 0) return left;
  }
  final started = a.challenge.startDate.compareTo(b.challenge.startDate);
  return started != 0 ? started : a.challenge.id.compareTo(b.challenge.id);
}
