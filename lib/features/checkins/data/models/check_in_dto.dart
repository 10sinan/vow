import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/core/firebase/timestamp_converter.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/reaction.dart';

part 'check_in_dto.freezed.dart';
part 'check_in_dto.g.dart';

/// Firestore shape of `dailyCheckIns/{id}` (docs/04 §3.6).
@freezed
abstract class CheckInDto with _$CheckInDto {
  const factory({
    required String id,
    required String challengeId,
    required String userId,
    required String dayKey,
    required String status,
    @Default('') String revision,
    String? note,
    @Default(<String>[]) List<String> mediaIds,
    @TimestampConverter() DateTime? statusDeadline,
    @Default(false) bool extraProofUsed,
    @Default(false) bool appealUsed,
    String? appealReason,
    String? lastReviewId,
    @TimestampConverter() DateTime? submittedAt,
    int? pointsAwarded,
    @Default(<String, String>{}) Map<String, String> reactions,
    @Default(0) int commentCount,
  }) = _CheckInDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$CheckInDtoFromJson(json);

  CheckIn toDomain() => CheckIn(
    id: id,
    challengeId: challengeId,
    userId: userId,
    day: CalendarDay.tryParse(dayKey)!,
    status: CheckInStatus.parse(status),
    revision: revision,
    note: note,
    mediaIds: mediaIds,
    deadline: statusDeadline,
    extraProofUsed: extraProofUsed,
    appealUsed: appealUsed,
    appealReason: appealReason,
    lastReviewId: lastReviewId,
    submittedAt: submittedAt,
    pointsAwarded: pointsAwarded,
    reactions: {
      for (final MapEntry(:key, :value) in reactions.entries)
        key: ?Reaction.parse(value),
    },
    commentCount: commentCount,
  );
}
