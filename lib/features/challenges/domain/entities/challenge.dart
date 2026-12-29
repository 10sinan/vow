import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/challenges/domain/entities/challenge_category.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';

part 'challenge.freezed.dart';

enum ChallengeStatus {
  draft,
  pending,
  active,
  frozen,
  completed,
  cancelled;

  /// Unknown values allow nothing.
  static ChallengeStatus parse(String? value) =>
      values.asNameMap()[value] ?? cancelled;
}

/// Why the server cancelled it. Nothing is stored when the owner did.
enum CancelReason {
  moderatorMissing,
  notEnoughPlayers,
  ownerDeleted,

  /// The owner was banned (modules/admin BR-19).
  moderation;

  static CancelReason? parse(String? value) => switch (value) {
    'moderator_missing' => moderatorMissing,
    'not_enough_players' => notEnoughPlayers,
    'owner_deleted' => ownerDeleted,
    'moderation' => moderation,
    _ => null,
  };
}

/// `challenges/{id}` (docs/04 §3.3).
@freezed
abstract class Challenge with _$Challenge {
  const factory({
    required String id,
    required String ownerId,
    required ChallengeStatus status,
    required ChallengeSettings settings,
    required DateTime startDate,
    required DateTime endDate,
    @Default(CategorySnapshot()) CategorySnapshot category,
    @Default(false) bool moderatorAccepted,

    /// Players only (BR-08).
    @Default(0) int participantCount,

    /// Players and the moderator who accepted. Drafts have none.
    @Default(<String>[]) List<String> memberIds,
    String? inviteCode,
    @Default(1) int termsVersion,
    DateTime? startedAt,
    CancelReason? cancelReason,

    /// Set when the challenge is completed; empty means nobody won.
    @Default(<String>[]) List<String> winnerIds,
  }) = _Challenge;

  const new _();

  String get title => settings.title;
  String get moderatorId => settings.moderatorId;

  /// The start has come, even if the scheduler has not run yet (BR-17).
  bool hasStarted(DateTime now) => !now.isBefore(startDate);
}
