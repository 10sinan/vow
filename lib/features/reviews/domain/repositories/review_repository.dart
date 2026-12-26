import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';

/// What the moderator works with. Streams fail with a `Failure`.
abstract interface class ReviewRepository {
  /// Check-ins that wait for the moderator, the most urgent first. The
  /// moderator's own are among them (§5).
  Stream<List<CheckIn>> watchQueue(String challengeId);

  /// Everything that was decided about a check-in, oldest first.
  Stream<List<CheckInReview>> watchHistory(
    String challengeId,
    String checkInId,
  );

  /// [revision] is the content the decision is about (BR-11).
  Future<Result<void>> decide(
    String checkInId, {
    required String revision,
    required ReviewDecision decision,
    String? reason,
  });
}
