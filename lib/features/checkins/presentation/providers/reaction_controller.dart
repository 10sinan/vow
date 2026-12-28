import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/checkins/data/check_ins_data_providers.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/reaction.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';

part 'reaction_controller.g.dart';

/// What the user chose (`null`: nothing any more) while the record does not
/// say so yet.
typedef ChosenReaction = ({Reaction? reaction, bool isSending});

/// Shows a reaction at once and takes it back if the server refuses it
/// (modules/badges-comments §8.3).
@riverpod
class ReactionController extends _$ReactionController {
  @override
  ChosenReaction? build(String checkInId) {
    ref.listen(checkInProvider(checkInId), (_, next) => _settle(next.value));
    return null;
  }

  /// Returns the outcome, or `null` if it was ignored because another one is
  /// on its way or nobody is signed in.
  Future<Result<void>?> choose(Reaction? reaction) async {
    if (ref.read(activeUidProvider) == null || (state?.isSending ?? false)) {
      return null;
    }
    final analytics = ref.read(analyticsProvider);
    // The screen may be left meanwhile.
    final link = ref.keepAlive();
    state = (reaction: reaction, isSending: true);
    final result = await ref
        .read(checkInRepositoryProvider)
        .react(checkInId, reaction);
    if (ref.mounted) {
      state = result.isSuccess ? (reaction: reaction, isSending: false) : null;
      _settle(ref.read(checkInProvider(checkInId)).value);
    }
    link.close();
    if (result.isSuccess) {
      await analytics.log('reaction_set', {
        'reaction': reaction?.wire ?? 'none',
      });
    }
    return result;
  }

  /// Once the record has caught up it counts again, also for what the user
  /// does on another device.
  void _settle(CheckIn? checkIn) {
    final chosen = state;
    if (chosen == null || chosen.isSending || checkIn == null) return;
    final mine = checkIn.reactions[ref.read(activeUidProvider)];
    if (mine == chosen.reaction) state = null;
  }
}
