import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/presentation/providers/action_state.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/challenges/data/challenges_data_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_category.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/repositories/challenge_repository.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';

part 'challenge_controllers.g.dart';

typedef _Event = (String name, Map<String, Object> parameters);

/// Everything the user can do with one challenge, one action at a time.
///
/// Every method returns the outcome, or `null` if it was ignored because
/// another action is still running or nobody is signed in. Analytics events
/// carry no IDs, codes or texts (modules/challenges §10).
@riverpod
class ChallengeController extends _$ChallengeController {
  @override
  AsyncValue<void> build(String challengeId) => const AsyncData(null);

  Future<Result<T>?> _run<T>(
    Future<Result<T>> Function(ChallengeRepository repository, String uid)
    action, {
    _Event? event,
    bool membershipChanges = false,
  }) async {
    final uid = ref.read(activeUidProvider);
    if (state.isLoading || uid == null) return null;
    final analytics = ref.read(analyticsProvider);
    final repository = ref.read(challengeRepositoryProvider);
    // The screen may go away together with the membership.
    final link = ref.keepAlive();
    state = const AsyncLoading();
    final result = await action(repository, uid);
    if (ref.mounted) {
      // A listener that was refused before does not recover by itself.
      if (result.isSuccess && membershipChanges) {
        ref
          ..invalidate(challengeOfProvider(uid, challengeId))
          ..invalidate(participantsOfProvider(uid, challengeId));
      }
      state = asyncFromResult(result);
    }
    link.close();
    if (result.isSuccess && event != null) {
      await analytics.log(event.$1, event.$2);
    }
    return result;
  }

  // ---- Owner --------------------------------------------------------------

  Future<Result<void>?> saveDraft(
    ChallengeSettings settings,
    ChallengeCategory? category,
  ) => _run(
    (repository, uid) => repository.saveDraft(
      challengeId,
      ownerId: uid,
      settings: settings,
      category: category,
    ),
    event: const ('challenge_draft_saved', {}),
    membershipChanges: true,
  );

  /// Saves the draft, then publishes it. Trying again after a failure picks up
  /// where the last attempt stopped (§11).
  Future<Result<String>?> publish(
    ChallengeSettings settings,
    ChallengeCategory? category,
    List<String> inviteeIds,
  ) => _run(
    (repository, uid) async {
      final saved = await repository.saveDraft(
        challengeId,
        ownerId: uid,
        settings: settings,
        category: category,
      );
      return switch (saved) {
        Err(:final failure) => Err(failure),
        Success() => await repository.publish(challengeId, inviteeIds),
      };
    },
    event: (
      'challenge_published',
      {
        'days': settings.schedule.days,
        'frequency': settings.frequency.isWeekly ? 'weekly' : 'daily',
        'penalty_type': settings.penaltyRule.type.name,
        'invite_count': inviteeIds.length,
      },
    ),
    membershipChanges: true,
  );

  Future<Result<void>?> updateSettings(ChallengeSettings settings) =>
      _run((repository, _) => repository.update(challengeId, settings));

  /// Deletes a draft or cancels a pending challenge.
  Future<Result<void>?> cancel({required bool isDraft}) =>
      _run((repository, uid) async {
        final result = await repository.cancel(challengeId);
        // Not live: it would miss what just moved there.
        if (result.isSuccess && ref.mounted) {
          ref.invalidate(finishedChallengesOfProvider(uid));
        }
        return result;
      }, event: isDraft ? null : const ('challenge_cancelled', {}));

  Future<Result<Map<String, ChallengeErrorCode?>>?> invite(String userId) =>
      _run((repository, _) => repository.invite(challengeId, [userId]));

  Future<Result<void>?> withdrawInvite(String userId) =>
      _run((repository, _) => repository.withdrawInvite(challengeId, userId));

  Future<Result<void>?> removePlayer(String userId) =>
      _run((repository, _) => repository.removePlayer(challengeId, userId));

  // ---- Everybody ----------------------------------------------------------

  Future<Result<void>?> acceptInvite(
    ChallengeRole role, {
    required int termsVersion,
  }) => _run(
    (repository, _) =>
        repository.acceptInvite(challengeId, termsVersion: termsVersion),
    event: ('challenge_joined', {'method': 'invite', 'role': role.name}),
    membershipChanges: true,
  );

  Future<Result<void>?> declineInvite(ChallengeRole role) => _run(
    (repository, _) => repository.declineInvite(challengeId, role),
    event: ('challenge_invite_declined', {'role': role.name}),
  );

  Future<Result<String>?> joinByCode(
    String code, {
    required int termsVersion,
  }) => _run(
    (repository, _) => repository.joinByCode(code, termsVersion: termsVersion),
    event: const ('challenge_joined', {'method': 'code', 'role': 'player'}),
    membershipChanges: true,
  );

  Future<Result<void>?> leave(ChallengeStatus status) => _run(
    (repository, _) => repository.leave(challengeId),
    event: ('challenge_left', {'status': status.name}),
  );
}
