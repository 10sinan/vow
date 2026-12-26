import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/presentation/providers/action_state.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/checkins/data/check_ins_data_providers.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';
import 'package:vow/features/reviews/data/reviews_data_providers.dart';

part 'check_in_controller.g.dart';

/// What the player and the moderator do with a check-in that is there, one
/// action at a time. Every method returns the outcome, or `null` if it was
/// ignored because another action is running or nobody is signed in.
@riverpod
class CheckInController extends _$CheckInController {
  @override
  AsyncValue<void> build(String checkInId) => const AsyncData(null);

  /// [checkIn] is the version the player saw.
  Future<Result<void>?> delete(CheckIn checkIn) => _run(
    checkIn,
    () => ref
        .read(checkInRepositoryProvider)
        .delete(checkIn.id, revision: checkIn.revision),
    event: 'checkin_deleted',
  );

  Future<Result<void>?> appeal(CheckIn checkIn, String reason) => _run(
    checkIn,
    () => ref.read(checkInRepositoryProvider).appeal(checkIn.id, reason),
    event: 'checkin_appealed',
  );

  /// [checkIn] is the version the moderator decided about (BR-11).
  Future<Result<void>?> decide(
    CheckIn checkIn,
    ReviewDecision decision, {
    String? reason,
  }) => _run(
    checkIn,
    () => ref
        .read(reviewRepositoryProvider)
        .decide(
          checkIn.id,
          revision: checkIn.revision,
          decision: decision,
          reason: reason,
        ),
    event: 'checkin_reviewed',
    parameters: {'decision': decision.wire},
  );

  Future<Result<void>?> _run(
    CheckIn checkIn,
    Future<Result<void>> Function() action, {
    required String event,
    Map<String, Object>? parameters,
  }) async {
    final uid = ref.read(activeUidProvider);
    if (state.isLoading || uid == null) return null;
    final analytics = ref.read(analyticsProvider);
    // The screen may go away together with the check-in.
    final link = ref.keepAlive();
    state = const AsyncLoading();
    final result = await action();
    if (ref.mounted) {
      if (result.isSuccess) {
        ref.invalidate(feedOfProvider(uid, checkIn.challengeId));
      }
      state = asyncFromResult(result);
    }
    link.close();
    if (result.isSuccess) await analytics.log(event, parameters);
    return result;
  }
}
