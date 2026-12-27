import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';

/// What somebody can do with a penalty.
enum PenaltyAction { submitProof, complete, waive }

/// S17: the last day on top, on the same day by name (§8.3).
List<Penalty> sortedPenalties(
  List<Penalty> penalties,
  String Function(String uid) nameOf,
) {
  String day(Penalty p) => p.day?.key ?? '';
  String name(Penalty p) => nameOf(p.userId).toLowerCase();
  return [...penalties]..sort((a, b) {
    final byDay = day(b).compareTo(day(a));
    if (byDay != 0) return byDay;
    final byName = name(a).compareTo(name(b));
    return byName != 0 ? byName : a.id.compareTo(b.id);
  });
}

/// The one table both the app and the server follow
/// (modules/leaderboard-penalties §6.3, functions/src/domain/penalty.ts).
Set<PenaltyAction> penaltyActions(
  Penalty penalty,
  Challenge challenge, {
  required String me,
  bool isAdmin = false,
}) => {
  for (final action in PenaltyAction.values)
    if (_isEntitled(action, penalty, challenge, me, isAdmin) &&
        _isOpenFor(action, penalty, challenge.status))
      action,
};

bool _isEntitled(
  PenaltyAction action,
  Penalty penalty,
  Challenge challenge,
  String me,
  bool isAdmin,
) => action == PenaltyAction.submitProof
    ? penalty.userId == me && isPlaying(challenge, me)
    // Nobody settles their own (BR-22).
    : penalty.userId != me && (isAdmin || isModerating(challenge, me));

bool _isOpenFor(
  PenaltyAction action,
  Penalty penalty,
  ChallengeStatus challenge,
) {
  // Nothing to do but to give the points back, which a finished challenge
  // does not (BR-21).
  if (penalty.type == PenaltyType.points) {
    return action == PenaltyAction.waive &&
        penalty.status == PenaltyStatus.applied &&
        challenge == ChallengeStatus.active;
  }
  if (challenge != ChallengeStatus.active &&
      challenge != ChallengeStatus.completed) {
    return false;
  }
  return penalty.status == PenaltyStatus.pending ||
      (action != PenaltyAction.submitProof &&
          penalty.status == PenaltyStatus.proofSubmitted);
}
