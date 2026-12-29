import 'package:freezed_annotation/freezed_annotation.dart';

part 'check_in_review.freezed.dart';

/// Everything that is recorded about a check-in (BR-15).
enum ReviewDecision {
  approve('approve'),
  reject('reject'),
  requestMoreProof('request_more_proof'),
  appealApprove('appeal_approve'),
  appealReject('appeal_reject'),
  autoApprove('auto_approve'),
  autoReject('auto_reject'),
  appeal('appeal'),

  /// By an admin, for good (modules/admin BR-13).
  remove('remove');

  new(this.wire);

  final String wire;

  static ReviewDecision? parse(String? wire) =>
      values.where((d) => d.wire == wire).firstOrNull;

  /// Rejecting always needs a reason (BR-10).
  bool get needsReason => this == reject || this == appealReject;
}

/// `checkInReviews/{id}` (docs/04 §3.8).
@freezed
abstract class CheckInReview with _$CheckInReview {
  const factory({
    required String id,

    /// The player for an appeal, `system` for an automatic result, `admin` for
    /// a removal: nobody learns which one it was.
    required String reviewerId,
    required ReviewDecision decision,
    String? reason,
    DateTime? createdAt,
  }) = _CheckInReview;
}
