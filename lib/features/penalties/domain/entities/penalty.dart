import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';

part 'penalty.freezed.dart';

/// What the penalty is for.
enum PenaltyReason {
  missed,
  rejected;

  static PenaltyReason parse(String? value) =>
      value == 'rejected' ? rejected : missed;
}

/// modules/leaderboard-penalties §6.2.
enum PenaltyStatus {
  applied('applied'),
  pending('pending'),
  proofSubmitted('proof_submitted'),
  completed('completed'),
  waived('waived');

  new(this.wire);

  final String wire;

  /// Unknown values allow nothing.
  static PenaltyStatus parse(String? wire) =>
      values.where((s) => s.wire == wire).firstOrNull ?? completed;
}

/// A penalty has the ID of its check-in, so a bare ID would let a photo that
/// was taken for one of them end up with the other.
String penaltyPhotoTarget(String id) => 'penalty:$id';

/// `penalties/{checkInId}` (docs/04 §3.7).
@freezed
abstract class Penalty with _$Penalty {
  const factory({
    required String id,
    required String challengeId,
    required String userId,
    required String checkInId,
    required PenaltyReason reason,
    required PenaltyType type,
    required int points,
    required PenaltyStatus status,

    /// The task, unless it only costs points.
    String? socialText,
    @Default(<String>[]) List<String> proofMediaIds,
    String? resolvedBy,
    DateTime? resolvedAt,
    String? waiveReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Penalty;

  const new _();

  /// The missed or rejected day, which the ID of the check-in ends with.
  CalendarDay? get day => CalendarDay.tryParse(checkInId.split('_').last);

  /// What a photo of the camera is meant for, see [penaltyPhotoTarget].
  String get photoTarget => penaltyPhotoTarget(id);

  /// Where a proof photo is stored; the server builds the same path.
  String photoPath(String mediaId) =>
      'penalties/$challengeId/$userId/$id/$mediaId.jpg';
}
