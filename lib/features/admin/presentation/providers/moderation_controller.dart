import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/admin/data/admin_data_providers.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/presentation/providers/admin_providers.dart';
import 'package:vow/features/auth/presentation/providers/action_state.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

part 'moderation_controller.g.dart';

/// Names the calls of one screen. The same one again after an answer that got
/// lost: the server then does nothing twice. A new one after every definite
/// answer, or the next action would be taken for a repetition (§8.4).
class _ActionId {
  new(this._next);

  final String Function() _next;
  late String _id = _next();

  Future<Result<void>> use(Future<Result<void>> Function(String id) run) async {
    final result = await run(_id);
    if (result case Success() || Err(failure: ModerationFailure())) {
      _id = _next();
    }
    return result;
  }
}

/// Decisions about one user, check-in or comment.
@riverpod
class ModerationController extends _$ModerationController {
  late _ActionId _actionId;

  @override
  AsyncValue<void> build(ReportTargetType type, String targetId) {
    _actionId = _ActionId(ref.read(moderationRepositoryProvider).newActionId);
    return const AsyncData(null);
  }

  /// The outcome, or `null` if one is under way already.
  Future<Result<void>?> decide(
    ModerationDecision decision, {
    String? revision,
    DateTime? reportsUntil,
  }) async {
    if (state.isLoading) return null;
    final link = ref.keepAlive();
    state = const AsyncLoading();
    final result = await _actionId.use(
      (id) => ref
          .read(moderationRepositoryProvider)
          .moderate(
            ModerationRequest(
              actionId: id,
              targetType: type,
              targetId: targetId,
              decision: decision,
              revision: revision,
              reportsUntil: reportsUntil,
            ),
          ),
    );
    if (ref.mounted) {
      state = asyncFromResult(result);
      ref.invalidate(adminCountProvider);
      if (result case Err(failure: ModerationFailure())) {
        // Everything else on the screen is live, but not whether the check-in
        // above a hidden comment is still the same.
        ref
          ..invalidate(moderatedCommentProvider)
          ..invalidate(hiddenCommentsProvider);
      }
    }
    link.close();
    return result;
  }
}

/// Gives one user the admin role or takes it away (BR-02).
@riverpod
class RoleController extends _$RoleController {
  late _ActionId _actionId;

  @override
  AsyncValue<void> build(String uid) {
    _actionId = _ActionId(ref.read(moderationRepositoryProvider).newActionId);
    return const AsyncData(null);
  }

  Future<Result<void>?> setAdmin({required bool isAdmin}) async {
    if (state.isLoading) return null;
    final link = ref.keepAlive();
    state = const AsyncLoading();
    final result = await _actionId.use(
      (id) => ref
          .read(roleRepositoryProvider)
          .setAdmin(uid, isAdmin: isAdmin, actionId: id),
    );
    if (ref.mounted) state = asyncFromResult(result);
    link.close();
    return result;
  }
}
