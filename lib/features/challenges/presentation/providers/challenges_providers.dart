import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/challenges/data/challenges_data_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_category.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_preview.dart';

part 'challenges_providers.g.dart';

// Everything here belongs to one account. The streams are keyed by the user,
// so another account on the same device starts from "loading" and never sees
// what the previous one had. The providers without a user follow the session.

@Riverpod(retry: noRetry)
Stream<List<Challenge>> currentChallengesOf(Ref ref, String uid) =>
    ref.watch(challengeRepositoryProvider).watchCurrent(uid);

/// Active, frozen and pending challenges of the signed-in user: the single
/// stream behind the lists, the home screen and shared challenges.
@riverpod
AsyncValue<List<Challenge>> myChallenges(Ref ref) =>
    _forSession(ref, (uid) => ref.watch(currentChallengesOfProvider(uid)));

@Riverpod(retry: noRetry)
Stream<List<Challenge>> draftsOf(Ref ref, String uid) =>
    ref.watch(challengeRepositoryProvider).watchDrafts(uid);

@riverpod
AsyncValue<List<Challenge>> myDrafts(Ref ref) =>
    _forSession(ref, (uid) => ref.watch(draftsOfProvider(uid)));

@Riverpod(retry: noRetry)
Stream<List<ChallengeInvite>> pendingInvitesOf(Ref ref, String uid) =>
    ref.watch(challengeRepositoryProvider).watchPendingInvites(uid);

@riverpod
AsyncValue<List<ChallengeInvite>> pendingInvites(Ref ref) =>
    _forSession(ref, (uid) => ref.watch(pendingInvitesOfProvider(uid)));

/// Badge on the Challenges tab.
@riverpod
int pendingInviteCount(Ref ref) =>
    ref.watch(pendingInvitesProvider).value?.length ?? 0;

/// Challenges the signed-in user and [uid] are both in.
@riverpod
AsyncValue<List<Challenge>> sharedChallenges(Ref ref, String uid) => ref
    .watch(myChallengesProvider)
    .whenData(
      (all) => [
        for (final c in all)
          if (c.memberIds.contains(uid)) c,
      ],
    );

@Riverpod(retry: noRetry)
Stream<Challenge> challengeOf(Ref ref, String uid, String id) =>
    ref.watch(challengeRepositoryProvider).watchChallenge(id);

@riverpod
AsyncValue<Challenge> challenge(Ref ref, String id) =>
    _forSession(ref, (uid) => ref.watch(challengeOfProvider(uid, id)));

@Riverpod(retry: noRetry)
Stream<List<ChallengeParticipant>> participantsOf(
  Ref ref,
  String uid,
  String id,
) => ref.watch(challengeRepositoryProvider).watchParticipants(id);

@riverpod
AsyncValue<List<ChallengeParticipant>> participants(Ref ref, String id) =>
    _forSession(ref, (uid) => ref.watch(participantsOfProvider(uid, id)));

@Riverpod(retry: noRetry)
Stream<List<ChallengeInvite>> sentInvitesOf(Ref ref, String uid, String id) =>
    ref.watch(challengeRepositoryProvider).watchInvites(id, ownerId: uid);

/// Every invite of a challenge the signed-in user owns.
@riverpod
AsyncValue<List<ChallengeInvite>> sentInvites(Ref ref, String id) =>
    _forSession(ref, (uid) => ref.watch(sentInvitesOfProvider(uid, id)));

@Riverpod(retry: noRetry)
Stream<List<ChallengeCategory>> categories(Ref ref) {
  // Closes the listener on sign-out.
  if (ref.watch(activeUidProvider) == null) return const Stream.empty();
  return ref.watch(challengeCategoryRepositoryProvider).watchActive();
}

/// What leads to a preview: a code, or an open invite to a challenge.
typedef PreviewSource = ({String? code, String? challengeId});

@Riverpod(retry: noRetry)
Future<ChallengePreview> previewOf(
  Ref ref,
  String uid,
  PreviewSource source,
) async {
  final repository = ref.watch(challengeRepositoryProvider);
  final code = source.code;
  final result = code != null
      ? await repository.previewByCode(code)
      : await repository.previewInvite(source.challengeId!);
  return _valueOrThrow<ChallengePreview>(result);
}

@riverpod
AsyncValue<ChallengePreview> preview(Ref ref, PreviewSource source) =>
    _forSession(ref, (uid) => ref.watch(previewOfProvider(uid, source)));

/// Finished challenges, loaded page by page.
typedef FinishedChallenges = ({
  List<Challenge> items,
  bool hasMore,
  bool loadingMore,

  /// Why the last further page did not arrive.
  Failure? moreFailure,
});

@Riverpod(retry: noRetry)
class FinishedChallengesOf extends _$FinishedChallengesOf {
  Object? _next;

  @override
  Future<FinishedChallenges> build(String uid) async {
    final page = _valueOrThrow(
      await ref.watch(challengeRepositoryProvider).finished(uid),
    );
    _next = page.next;
    return (
      items: page.items,
      hasMore: page.next != null,
      loadingMore: false,
      moreFailure: null,
    );
  }

  Future<void> loadMore() async {
    final now = state.value;
    if (now == null || !now.hasMore || now.loadingMore) return;
    state = AsyncData((
      items: now.items,
      hasMore: true,
      loadingMore: true,
      moreFailure: null,
    ));
    final result = await ref
        .read(challengeRepositoryProvider)
        .finished(uid, after: _next);
    if (!ref.mounted) return;
    state = AsyncData(
      result.when(
        success: (page) {
          _next = page.next;
          return (
            items: [...now.items, ...page.items],
            hasMore: page.next != null,
            loadingMore: false,
            moreFailure: null,
          );
        },
        failure: (f) => (
          items: now.items,
          hasMore: true,
          loadingMore: false,
          moreFailure: f,
        ),
      ),
    );
  }
}

/// Signed out there is nothing to show, and nothing to listen to.
AsyncValue<T> _forSession<T>(
  Ref ref,
  AsyncValue<T> Function(String uid) watch,
) {
  final uid = ref.watch(activeUidProvider);
  return uid == null ? AsyncLoading<T>() : watch(uid);
}

T _valueOrThrow<T>(Result<T> result) => switch (result) {
  Success(:final value) => value,
  // The screen turns a Failure into a message.
  // ignore: only_throw_errors
  Err(:final failure) => throw failure,
};
