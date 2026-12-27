import 'dart:async';

import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';
import 'package:vow/features/penalties/domain/repositories/penalty_repository.dart';
import 'package:vow/features/profile/domain/entities/global_streak.dart';
import 'package:vow/features/profile/domain/repositories/streak_repository.dart';

import 'fake_challenges.dart';

/// In-memory [PenaltyRepository]; lists start empty.
class FakePenaltyRepository implements PenaltyRepository {
  final _lists = <String, FakeLive<List<Penalty>>>{};

  final _single = <String, FakeLive<Penalty>>{};

  /// How often each list was listened to.
  final watched = <String>[];

  /// The same for single penalties.
  final watchedSingle = <String>[];

  /// Holds back the answers of the writes.
  Completer<void>? pending;

  /// The writes, as text.
  final calls = <String>[];

  /// The outcome of the next writes; success once used up.
  final results = <Result<void>>[];

  FakeLive<List<Penalty>> of(String challengeId) =>
      _lists[challengeId] ??= FakeLive(const []);

  /// A single one, which keeps loading until it is given a value.
  FakeLive<Penalty> single(String id) => _single[id] ??= FakeLive();

  @override
  Stream<List<Penalty>> watch(String challengeId) {
    watched.add(challengeId);
    return of(challengeId).watch();
  }

  @override
  Stream<Penalty> watchOne(String id) {
    watchedSingle.add(id);
    return single(id).watch();
  }

  @override
  Future<Result<void>> submitProof(String id, List<NewPhoto> photos) =>
      _do('submitProof $id ${photos.map((p) => p.mediaId).join(',')}');

  @override
  Future<Result<void>> complete(String id) => _do('complete $id');

  @override
  Future<Result<void>> waive(String id, String reason) =>
      _do('waive $id $reason');

  Future<Result<void>> _do(String call) async {
    calls.add(call);
    await pending?.future;
    return results.isEmpty ? const Success(null) : results.removeAt(0);
  }
}

/// In-memory [StreakRepository]; everybody starts without a streak.
class FakeStreakRepository implements StreakRepository {
  final _streaks = <String, FakeLive<GlobalStreak>>{};

  /// Whose streak was listened to, once per listener.
  final watched = <String>[];

  FakeLive<GlobalStreak> of(String uid) =>
      _streaks[uid] ??= FakeLive(const (current: 0, longest: 0, lastDay: null));

  @override
  Stream<GlobalStreak> watchGlobal(String uid) {
    watched.add(uid);
    return of(uid).watch();
  }
}
