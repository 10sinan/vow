import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/providers/session_value.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/reviews/data/reviews_data_providers.dart';

part 'reviews_providers.g.dart';

@Riverpod(retry: noRetry)
Stream<List<CheckIn>> reviewQueueOf(Ref ref, String uid, String challengeId) =>
    ref.watch(reviewRepositoryProvider).watchQueue(challengeId);

/// What the signed-in moderator can decide now, the most urgent first. Without
/// their own check-ins, and without those whose time is up: the scheduler
/// settles them.
@riverpod
AsyncValue<List<CheckIn>> reviewQueue(Ref ref, String challengeId) =>
    forSession(ref, (uid) {
      final now = ref.watch(minuteClockProvider);
      return ref
          .watch(reviewQueueOfProvider(uid, challengeId))
          .whenData(
            (all) => [
              for (final c in all)
                if (c.userId != uid && !c.isOverdue(now)) c,
            ],
          );
    });

@riverpod
AsyncValue<int> pendingReviewCount(Ref ref, String challengeId) =>
    ref.watch(reviewQueueProvider(challengeId)).whenData((q) => q.length);

/// The running challenges the signed-in user moderates.
@riverpod
List<Challenge> moderatedChallenges(Ref ref) {
  final uid = ref.watch(activeUidProvider);
  final challenges = ref.watch(myChallengesProvider).value;
  return [
    if (uid != null && challenges != null)
      for (final c in challenges)
        if (c.status == ChallengeStatus.active && isModerating(c, uid)) c,
  ];
}

@Riverpod(retry: noRetry)
Stream<List<CheckInReview>> reviewHistoryOf(
  Ref ref,
  String uid,
  String challengeId,
  String checkInId,
) => ref.watch(reviewRepositoryProvider).watchHistory(challengeId, checkInId);

/// Every decision about a check-in, oldest first.
@riverpod
AsyncValue<List<CheckInReview>> reviewHistory(
  Ref ref,
  String challengeId,
  String checkInId,
) => forSession(
  ref,
  (uid) => ref.watch(reviewHistoryOfProvider(uid, challengeId, checkInId)),
);
