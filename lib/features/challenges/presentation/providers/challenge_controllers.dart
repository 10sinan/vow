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
    _Event? Function(T value)? event,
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
    if (result case Success(:final value)) {
      if (event?.call(value) case (final name, final parameters)) {
        await analytics.log(name, parameters);
      }
    }
    return result;
  }

  // ---- Owner --------------------------------------------------------------

  /// `false` if an earlier attempt already published the challenge: nothing
  /// was saved then.
  Future<Result<bool>?> saveDraft(
    ChallengeSettings settings,
    ChallengeCategory? category,
  ) => _run(
    (repository, uid) => repository.saveDraft(
      challengeId,
      ownerId: uid,
      settings: settings,
      category: category,
    ),
    event: (saved) => saved ? const ('challenge_draft_saved', {}) : null,
    membershipChanges: true,
  );

  /// Saves the draft, then publishes it. Trying again after a failure picks up
  /// where the last attempt stopped (§11): `false` if that had published the
  /// challenge already, with what it was given.
  Future<Result<bool>?> publish(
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
      if (!saved.isSuccess) return saved;
      final published = await repository.publish(challengeId, inviteeIds);
      return switch (published) {
        Success() => saved,
        Err(:final failure) => Err(failure),
      };
    },
    event: (_) => (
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
      }, event: (_) => isDraft ? null : const ('challenge_cancelled', {}));

  Future<Result<Map<String, ChallengeErrorCode?>>?> invite(String userId) =>
      _run((repository, _) => repository.invite(challengeId, [userId]));

  Future<Result<void>?> withdrawInvite(String userId) =>
      _run((repository, _) => repository.withdrawInvite(challengeId, userId));

  Future<Result<void>?> removePlayer(String userId) =>
      _run((repository, _) => repository.removePlayer(challengeId, userId));

  /// Asks somebody to take over from a moderator whose account is gone (BR-17).
  Future<Result<void>?> replaceModerator(String userId) => _run(
    (repository, _) => repository.replaceModerator(challengeId, userId),
    event: (_) => const ('moderator_replaced', {}),
  );

  // ---- Everybody ----------------------------------------------------------

  Future<Result<void>?> acceptInvite(
    ChallengeRole role, {
    required int termsVersion,
  }) => _run(
    (repository, _) =>
        repository.acceptInvite(challengeId, termsVersion: termsVersion),
    event: (_) => ('challenge_joined', {'method': 'invite', 'role': role.name}),
    membershipChanges: true,
  );

  Future<Result<void>?> declineInvite(ChallengeRole role) => _run(
    (repository, _) => repository.declineInvite(challengeId, role),
    event: (_) => ('challenge_invite_declined', {'role': role.name}),
  );

  Future<Result<String>?> joinByCode(
    String code, {
    required int termsVersion,
  }) => _run(
    (repository, _) => repository.joinByCode(code, termsVersion: termsVersion),
    event: (_) =>
        const ('challenge_joined', {'method': 'code', 'role': 'player'}),
    membershipChanges: true,
  );

  Future<Result<void>?> leave(ChallengeStatus status) => _run(
    (repository, _) => repository.leave(challengeId),
    event: (_) => ('challenge_left', {'status': status.name}),
  );
}
