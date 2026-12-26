import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';

import '../challenges/challenge_samples.dart';

/// Noon in Istanbul on 13 January 2027, the third day of the challenge.
final activeNow = DateTime.utc(2027, 1, 13, 9);
final activeDay = CalendarDay(2027, 1, 13);

/// [challenge], running.
Challenge activeChallenge({
  String id = 'c1',
  String ownerId = 'u1',
  ChallengeStatus status = ChallengeStatus.active,
  ChallengeSettings? settings,
  bool moderatorAccepted = true,
  List<String> memberIds = const ['mod', 'u1', 'u2'],
}) => challenge(
  id: id,
  ownerId: ownerId,
  status: status,
  settings: settings,
  moderatorAccepted: moderatorAccepted,
  memberIds: memberIds,
  inviteCode: null,
);

/// The one of `u1` for [activeDay], waiting for the moderator.
CheckIn checkIn({
  String challengeId = 'c1',
  String userId = 'u1',
  CalendarDay? day,
  CheckInStatus status = CheckInStatus.pendingReview,
  String revision = 'r1',
  String? note = 'Bitti',
  List<String> mediaIds = const ['photo-1'],
  Duration? left = const Duration(hours: 10),
  bool extraProofUsed = false,
  bool appealUsed = false,
  String? appealReason,
  String? lastReviewId,
}) {
  final on = day ?? activeDay;
  return CheckIn(
    id: CheckIn.idOf(challengeId, userId, on),
    challengeId: challengeId,
    userId: userId,
    day: on,
    status: status,
    revision: revision,
    note: note,
    mediaIds: mediaIds,
    deadline: left == null ? null : activeNow.add(left),
    extraProofUsed: extraProofUsed,
    appealUsed: appealUsed,
    appealReason: appealReason,
    lastReviewId: lastReviewId,
    submittedAt: activeNow.subtract(const Duration(hours: 1)),
  );
}
