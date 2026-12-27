import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/core/time/clock.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/providers/session_value.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/checkins/data/check_ins_data_providers.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';

part 'check_ins_providers.g.dart';

@Riverpod(retry: noRetry)
Stream<List<CheckIn>> ownCheckInsOf(Ref ref, String uid, String challengeId) =>
    ref.watch(checkInRepositoryProvider).watchOwn(challengeId, uid);

/// Every check-in of the signed-in user in one challenge, by day.
@riverpod
AsyncValue<List<CheckIn>> myCheckIns(Ref ref, String challengeId) => forSession(
  ref,
  (uid) => ref.watch(ownCheckInsOfProvider(uid, challengeId)),
);

/// The days the home screen looks back: review, extra proof and appeal can add
/// up to a week and a half (§5).
const _recentDays = 14;

@Riverpod(retry: noRetry)
Stream<List<CheckIn>> recentCheckInsOf(
  Ref ref,
  String uid,
  String challengeId,
) {
  final today = CalendarDay.at(ref.read(clockProvider)(), 'UTC');
  return ref
      .watch(checkInRepositoryProvider)
      // One day more, as it may already be tomorrow or still yesterday there.
      .watchOwn(challengeId, uid, from: today.addDays(-_recentDays - 1));
}

@Riverpod(retry: noRetry)
Stream<CheckIn> checkInOf(Ref ref, String uid, String id) =>
    ref.watch(checkInRepositoryProvider).watch(id);

@riverpod
AsyncValue<CheckIn> checkIn(Ref ref, String id) =>
    forSession(ref, (uid) => ref.watch(checkInOfProvider(uid, id)));

/// The check-ins whose approval was celebrated already, per account.
@riverpod
Set<String> celebratedCheckIns(Ref ref) {
  ref.watch(activeUidProvider);
  return {};
}

// ---- Home -------------------------------------------------------------------

/// One challenge with today's card; each has a state of its own, so one that
/// fails does not take the others along.
typedef TodayEntry = ({
  Challenge challenge,
  AsyncValue<({TodayCard card, WeekProgress? week})> today,
});

@riverpod
List<TodayEntry> todayCards(Ref ref) {
  final uid = ref.watch(activeUidProvider);
  final challenges = ref.watch(myChallengesProvider).value;
  if (uid == null || challenges == null) return const [];
  final now = ref.watch(minuteClockProvider);
  final entries = <TodayEntry>[];
  for (final c in challenges) {
    if (c.status != ChallengeStatus.active || !isPlaying(c, uid)) continue;
    final recent = ref.watch(recentCheckInsOfProvider(uid, c.id));
    final items = recent.value;
    if (items == null) {
      // Also after the last day: something may still wait for an answer.
      if (recent.hasError || todayCard(c, [], me: uid, now: now) != null) {
        entries.add((
          challenge: c,
          today: recent.isLoading
              ? const AsyncLoading()
              : AsyncError(recent.error!, StackTrace.empty),
        ));
      }
      continue;
    }
    final card = todayCard(c, items, me: uid, now: now);
    if (card == null) continue;
    entries.add((
      challenge: c,
      today: AsyncData((card: card, week: currentWeek(c, items, now))),
    ));
  }
  return entries;
}

typedef OpenQuestion = ({Challenge challenge, CheckIn checkIn});

/// Check-ins of earlier days that ask for more proof or can be appealed, the
/// most urgent first. Today's is on its card.
@riverpod
List<OpenQuestion> needsMyAnswer(Ref ref) {
  final uid = ref.watch(activeUidProvider);
  final challenges = ref.watch(myChallengesProvider).value;
  if (uid == null || challenges == null) return const [];
  final now = ref.watch(minuteClockProvider);
  return [
    for (final c in challenges)
      if (c.status == ChallengeStatus.active && isPlaying(c, uid))
        if (ref.watch(recentCheckInsOfProvider(uid, c.id)).value
            case final items?)
          for (final checkIn in items)
            if (needsAnswer(checkInActions(checkIn, c, me: uid, now: now)) &&
                todayCard(c, items, me: uid, now: now)?.checkIn != checkIn)
              (challenge: c, checkIn: checkIn),
  ]..sort((a, b) => a.checkIn.deadline!.compareTo(b.checkIn.deadline!));
}

// ---- Feed -------------------------------------------------------------------

typedef Feed = ({
  List<CheckIn> items,
  bool hasMore,
  bool loadingMore,

  /// Why the last further page did not arrive.
  Failure? moreFailure,
});

/// Everybody's check-ins in a challenge, page by page. Not live: refreshed by
/// pulling and after every change of one's own.
@Riverpod(retry: noRetry)
class FeedOf extends _$FeedOf {
  Object? _next;

  @override
  Future<Feed> build(String uid, String challengeId) async {
    final page = valueOrThrow(
      await ref.watch(checkInRepositoryProvider).feed(challengeId),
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
    Feed page(List<CheckIn> items, {bool loading = false, Failure? failure}) =>
        (
          items: items,
          hasMore: _next != null,
          loadingMore: loading,
          moreFailure: failure,
        );
    // A refresh replaces it, and this page belongs to the list before.
    final ref = this.ref;
    state = AsyncData(page(now.items, loading: true));
    final result = await ref
        .read(checkInRepositoryProvider)
        .feed(challengeId, after: _next);
    if (!ref.mounted) return;
    state = AsyncData(
      result.when(
        success: (more) {
          _next = more.next;
          return page([...now.items, ...more.items]);
        },
        failure: (f) => page(now.items, failure: f),
      ),
    );
  }
}

@riverpod
AsyncValue<Feed> feed(Ref ref, String challengeId) =>
    forSession(ref, (uid) => ref.watch(feedOfProvider(uid, challengeId)));

// ---- Photos -----------------------------------------------------------------

@Riverpod(retry: noRetry)
Stream<List<ProofMedia>> proofMediaOf(
  Ref ref,
  String uid,
  String challengeId,
  String checkInId,
) => ref.watch(proofPhotoRepositoryProvider).watchMedia(challengeId, checkInId);

/// What is known about the photos of a check-in.
@riverpod
AsyncValue<List<ProofMedia>> proofMedia(
  Ref ref,
  String challengeId,
  String checkInId,
) => forSession(
  ref,
  (uid) => ref.watch(proofMediaOfProvider(uid, challengeId, checkInId)),
);
