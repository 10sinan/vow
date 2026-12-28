import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/domain/entities/reaction.dart';

part 'check_in.freezed.dart';

/// docs/modules/checkins-review.md §6.1.
enum CheckInStatus {
  pendingReview('pending_review'),
  needsMoreProof('needs_more_proof'),
  approved('approved'),
  autoApproved('auto_approved'),
  rejected('rejected'),
  appealed('appealed'),
  missed('missed');

  new(this.wire);

  final String wire;

  /// Unknown values allow nothing.
  static CheckInStatus parse(String? wire) =>
      values.where((s) => s.wire == wire).firstOrNull ?? missed;

  bool get isApproved => this == approved || this == autoApproved;

  /// Somebody or the scheduler still has to act (BR-13).
  bool get isOpen =>
      this == pendingReview || this == needsMoreProof || this == appealed;
}

/// `dailyCheckIns/{challengeId}_{userId}_{dayKey}` (docs/04 §3.6).
@freezed
abstract class CheckIn with _$CheckIn {
  const factory({
    required String id,
    required String challengeId,
    required String userId,
    required CalendarDay day,
    required CheckInStatus status,

    /// Changes with the content, so a decision applies to what was seen
    /// (BR-11).
    required String revision,
    String? note,
    @Default(<String>[]) List<String> mediaIds,

    /// When the current step ends; `null` once the result is final (BR-13).
    DateTime? deadline,
    @Default(false) bool extraProofUsed,
    @Default(false) bool appealUsed,
    String? appealReason,
    String? lastReviewId,
    DateTime? submittedAt,

    /// What the result was worth; `null` until it is final.
    int? pointsAwarded,

    /// By user, one each (modules/badges-comments BR-10).
    @Default(<String, Reaction>{}) Map<String, Reaction> reactions,

    /// How many comments can be seen below it.
    @Default(0) int commentCount,
  }) = _CheckIn;

  const new _();

  /// One a day (BR-03).
  static String idOf(String challengeId, String userId, CalendarDay day) =>
      '${challengeId}_${userId}_${day.key}';

  /// Where a photo is stored; the server builds the same path (§5).
  String photoPath(String mediaId) =>
      photoPathOf(challengeId, userId, id, mediaId);

  static String photoPathOf(
    String challengeId,
    String userId,
    String checkInId,
    String mediaId,
  ) => 'proofs/$challengeId/$userId/$checkInId/$mediaId.jpg';

  /// Whether the step has run out; the scheduler ends it soon (§11).
  bool isOverdue(DateTime now) => switch (deadline) {
    final deadline? => !now.isBefore(deadline),
    null => false,
  };
}
