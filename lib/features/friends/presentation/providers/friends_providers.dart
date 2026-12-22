import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/presentation/providers/action_state.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/friends/data/friends_data_providers.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/domain/entities/friendship.dart';

part 'friends_providers.g.dart';

/// All records of [uid]. Keyed by the user, so that another account on the
/// same device starts from "loading" and never sees the previous list.
@Riverpod(retry: noRetry)
Stream<List<Friendship>> friendshipsOf(Ref ref, String uid) =>
    ref.watch(friendshipRepositoryProvider).watchAll(uid);

/// The signed-in user's records: the single stream (D4) behind every list,
/// button and badge below.
@riverpod
AsyncValue<List<Friendship>> friendships(Ref ref) {
  final uid = ref.watch(activeUidProvider);
  return uid == null
      ? const AsyncLoading()
      : ref.watch(friendshipsOfProvider(uid));
}

/// User IDs per relation, most recent change first.
@riverpod
AsyncValue<Map<FriendRelation, List<String>>> usersByRelation(Ref ref) {
  final me = ref.watch(activeUidProvider);
  return ref.watch(friendshipsProvider).whenData((records) {
    if (me == null) return const {};
    final sorted = [...records]
      ..sort((a, b) {
        final (x, y) = (a.updatedAt, b.updatedAt);
        if (x == null || y == null) return x == y ? 0 : (x == null ? -1 : 1);
        return y.compareTo(x);
      });
    final result = <FriendRelation, List<String>>{};
    for (final record in sorted) {
      result
          .putIfAbsent(relationOf(record, me), () => [])
          .add(record.otherThan(me));
    }
    return result;
  });
}

@riverpod
AsyncValue<FriendRelation> relationWith(Ref ref, String uid) => ref
    .watch(usersByRelationProvider)
    .whenData(
      (users) => users.entries
          .firstWhere(
            (e) => e.value.contains(uid),
            orElse: () => const MapEntry(FriendRelation.none, []),
          )
          .key,
    );

/// Badge on the Friends tab.
@riverpod
int incomingRequestCount(Ref ref) =>
    ref
        .watch(usersByRelationProvider)
        .value?[FriendRelation.incoming]
        ?.length ??
    0;

@Riverpod(retry: noRetry)
Future<List<AppUser>> usersWithPrefix(Ref ref, String prefix) async {
  final result = await ref
      .watch(userSearchRepositoryProvider)
      .searchByUsername(prefix);
  return switch (result) {
    Success(:final value) => value,
    // The screen turns a Failure into a message.
    // ignore: only_throw_errors
    Err(:final failure) => throw failure,
  };
}

/// Search results the user may see (BR-04). Waits for the friendships, so a
/// blocked person never flashes up.
@riverpod
AsyncValue<List<AppUser>> userSearch(Ref ref, String prefix) {
  final me = ref.watch(activeUidProvider);
  final relations = ref.watch(usersByRelationProvider);
  final found = ref.watch(usersWithPrefixProvider(prefix));
  // Loading first: while retrying, the old error is still there.
  if ((found.isLoading && !found.hasValue) ||
      (relations.isLoading && !relations.hasValue)) {
    return const AsyncLoading();
  }
  if (found.hasError) return found;
  if (relations.hasError && !relations.hasValue) {
    return AsyncError(relations.error!, relations.stackTrace!);
  }
  final hidden = {
    me,
    ...?relations.requireValue[FriendRelation.blockedByMe],
    ...?relations.requireValue[FriendRelation.blockedByThem],
  };
  return AsyncData([
    for (final user in found.requireValue)
      if (!user.status.isBlocked && !hidden.contains(user.uid)) user,
  ]);
}

/// Runs friend actions towards one user, one at a time.
@riverpod
class FriendActionController extends _$FriendActionController {
  @override
  AsyncValue<void> build(String uid) => const AsyncData(null);

  /// Returns why the action failed; `null` on success or when ignored because
  /// another one is still running.
  Future<({bool done, Failure? failure})> perform(FriendAction action) async {
    final me = ref.read(activeUidProvider);
    if (state.isLoading || me == null) return (done: false, failure: null);
    final analytics = ref.read(analyticsProvider);
    // The row usually disappears together with the old relation.
    final link = ref.keepAlive();
    state = const AsyncLoading();
    final result = await ref
        .read(friendshipRepositoryProvider)
        .perform(action, me: me, other: uid);
    if (ref.mounted) state = asyncFromResult(result);
    link.close();
    if (result.isSuccess) await _log(analytics, action);
    return (
      done: result.isSuccess,
      failure: result.when(success: (_) => null, failure: (f) => f),
    );
  }

  static Future<void> _log(Analytics analytics, FriendAction action) =>
      switch (action) {
        FriendAction.add => analytics.log('friend_request_sent'),
        FriendAction.accept => analytics.log('friend_request_answered', {
          'answer': 'accepted',
        }),
        FriendAction.decline => analytics.log('friend_request_answered', {
          'answer': 'declined',
        }),
        FriendAction.block => analytics.log('user_blocked'),
        _ => Future.value(),
      };
}
