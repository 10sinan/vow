import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/core/firebase/timestamp_converter.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';

part 'penalty_dto.freezed.dart';
part 'penalty_dto.g.dart';

/// Firestore shape of `penalties/{id}` (docs/04 §3.7).
@freezed
abstract class PenaltyDto with _$PenaltyDto {
  const factory({
    required String id,
    required String challengeId,
    required String userId,
    required String checkInId,
    required String reason,
    required String type,
    required String status,
    @Default(0) int points,
    String? socialText,
    @Default(<String>[]) List<String> proofMediaIds,
    String? resolvedBy,
    @TimestampConverter() DateTime? resolvedAt,
    String? waiveReason,
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _PenaltyDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$PenaltyDtoFromJson(json);

  Penalty toDomain() => Penalty(
    id: id,
    challengeId: challengeId,
    userId: userId,
    checkInId: checkInId,
    reason: PenaltyReason.parse(reason),
    type: PenaltyType.parse(type),
    points: points,
    status: PenaltyStatus.parse(status),
    socialText: socialText,
    proofMediaIds: proofMediaIds,
    resolvedBy: resolvedBy,
    resolvedAt: resolvedAt,
    waiveReason: waiveReason,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
