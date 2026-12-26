import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_category.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_preview.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';

/// A page of finished challenges; `next` fetches the following one and is
/// `null` on the last page.
typedef ChallengePage = ({List<Challenge> items, Object? next});

/// Challenges, memberships and invites (modules/challenges §8.1). Streams fail
/// with a `Failure`. Nothing is queued while offline: writes then fail with
/// `Failure.network`.
abstract interface class ChallengeRepository {
  /// Active, frozen and pending ones [uid] belongs to, earliest start first.
  Stream<List<Challenge>> watchCurrent(String uid);

  /// The drafts of [uid], newest first.
  Stream<List<Challenge>> watchDrafts(String uid);

  /// Open invites of [uid], earliest start first.
  Stream<List<ChallengeInvite>> watchPendingInvites(String uid);

  /// Completed and cancelled ones, latest first.
  Future<Result<ChallengePage>> finished(String uid, {Object? after});

  Stream<Challenge> watchChallenge(String id);
  Stream<List<ChallengeParticipant>> watchParticipants(String id);

  /// All invites of a challenge; only its owner may ask.
  Stream<List<ChallengeInvite>> watchInvites(
    String id, {
    required String ownerId,
  });

  /// An ID for a challenge that does not exist yet. Taken once per wizard, so
  /// that trying again never creates a second one (§11).
  String newId();

  /// Creates or updates a draft. If an earlier attempt already published it,
  /// nothing is written, the result is `false`, and publishing returns its
  /// code. [category] is the chosen one; `null` leaves the stored copy alone.
  Future<Result<bool>> saveDraft(
    String id, {
    required String ownerId,
    required ChallengeSettings settings,
    ChallengeCategory? category,
  });

  /// Returns the invite code.
  Future<Result<String>> publish(String id, List<String> inviteeIds);

  /// Changes a published challenge before it starts (BR-15).
  Future<Result<void>> update(String id, ChallengeSettings settings);

  /// Deletes a draft or cancels a pending challenge.
  Future<Result<void>> cancel(String id);

  /// The outcome per person; `null` means invited.
  Future<Result<Map<String, ChallengeErrorCode?>>> invite(
    String id,
    List<String> inviteeIds,
  );
  Future<Result<void>> withdrawInvite(String id, String inviteeId);

  Future<Result<ChallengePreview>> previewByCode(String code);
  Future<Result<ChallengePreview>> previewInvite(String id);

  Future<Result<void>> acceptInvite(String id, {required int termsVersion});
  Future<Result<void>> declineInvite(String id, ChallengeRole role);

  /// Returns the ID of the challenge.
  Future<Result<String>> joinByCode(String code, {required int termsVersion});
  Future<Result<void>> leave(String id);
  Future<Result<void>> removePlayer(String id, String userId);

  /// Asks a friend to moderate a running challenge whose moderator is gone
  /// (modules/checkins-review BR-17).
  Future<Result<void>> replaceModerator(String id, String moderatorId);
}

abstract interface class ChallengeCategoryRepository {
  /// Categories that can be chosen, in display order.
  Stream<List<ChallengeCategory>> watchActive();
}
