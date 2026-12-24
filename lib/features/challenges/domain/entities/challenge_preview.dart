import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/challenges/domain/entities/challenge_category.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';

part 'challenge_preview.freezed.dart';

/// What somebody sees before joining (US-05).
@freezed
abstract class ChallengePreview with _$ChallengePreview {
  const factory({
    required String challengeId,

    /// Without category and moderator ID, which the server keeps to itself.
    required ChallengeSettings settings,
    required DateTime startDate,
    required DateTime endDate,
    required CategorySnapshot category,
    required int participantCount,
    required bool moderatorAccepted,

    /// Goes back with the answer, so that nobody agrees to terms they have not
    /// seen (BR-15).
    required int termsVersion,
    required PersonSnapshot owner,
    required PersonSnapshot moderator,
    required bool isMember,

    /// The caller's open invite.
    ChallengeRole? inviteRole,
  }) = _ChallengePreview;
}
