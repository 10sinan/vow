import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/presentation/providers/action_state.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/penalties/data/penalties_data_providers.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';
import 'package:vow/features/penalties/presentation/providers/penalties_providers.dart';

part 'penalty_controller.g.dart';

/// What the moderator decides about the penalties of one challenge, one
/// decision at a time over all of them. Every method returns the outcome, or
/// `null` if it was ignored because another one is running or nobody is signed
/// in.
@riverpod
class PenaltyController extends _$PenaltyController {
  @override
  AsyncValue<void> build(String challengeId) => const AsyncData(null);

  Future<Result<void>?> complete(Penalty penalty) => _run(
    () => ref.read(penaltyRepositoryProvider).complete(penalty.id),
    decision: 'complete',
  );

  Future<Result<void>?> waive(Penalty penalty, String reason) => _run(
    () => ref.read(penaltyRepositoryProvider).waive(penalty.id, reason),
    decision: 'waive',
  );

  Future<Result<void>?> _run(
    Future<Result<void>> Function() action, {
    required String decision,
  }) async {
    final uid = ref.read(activeUidProvider);
    if (state.isLoading || uid == null) return null;
    final analytics = ref.read(analyticsProvider);
    // The screen may be left meanwhile.
    final link = ref.keepAlive();
    state = const AsyncLoading();
    final result = await action();
    if (ref.mounted) {
      if (isOutdated(result)) {
        ref
          ..invalidate(penaltiesOfProvider(uid, challengeId))
          ..invalidate(challengeOfProvider(uid, challengeId));
      }
      state = asyncFromResult(result);
    }
    link.close();
    if (result.isSuccess) {
      await analytics.log('penalty_resolved', {'decision': decision});
    }
    return result;
  }
}

/// Whether the server knows something about a penalty that the screen does not.
bool isOutdated(Result<void> result) => switch (result) {
  Err(
    failure: CheckInFailure(
      code: CheckInErrorCode.penaltyClosed || CheckInErrorCode.penaltyNotFound,
    ),
  ) =>
    true,
  _ => false,
};
