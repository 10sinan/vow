import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/core/firebase/timestamp_converter.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';

part 'check_in_review_dto.freezed.dart';
part 'check_in_review_dto.g.dart';

/// Firestore shape of `checkInReviews/{id}` (docs/04 §3.8).
@freezed
abstract class CheckInReviewDto with _$CheckInReviewDto {
  const factory({
    required String id,
    required String reviewerId,
    required String decision,
    String? reason,
    @TimestampConverter() DateTime? createdAt,
  }) = _CheckInReviewDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) =>
      _$CheckInReviewDtoFromJson(json);

  /// `null` for a decision this version of the app does not know.
  CheckInReview? toDomain() => switch (ReviewDecision.parse(decision)) {
    final decision? => CheckInReview(
      id: id,
      reviewerId: reviewerId,
      decision: decision,
      reason: reason,
      createdAt: createdAt,
    ),
    null => null,
  };
}
