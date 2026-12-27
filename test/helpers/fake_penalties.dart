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

  /// The writes, as text.
  final calls = <String>[];

  /// The outcome of the next writes; success once used up.
  final results = <Result<void>>[];

  FakeLive<List<Penalty>> of(String challengeId) =>
      _lists[challengeId] ??= FakeLive(const []);

  @override
  Stream<List<Penalty>> watch(String challengeId) => of(challengeId).watch();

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
    return results.isEmpty ? const Success(null) : results.removeAt(0);
  }
}

/// In-memory [StreakRepository]; everybody starts without a streak.
class FakeStreakRepository implements StreakRepository {
  final _streaks = <String, FakeLive<GlobalStreak>>{};

  FakeLive<GlobalStreak> of(String uid) =>
      _streaks[uid] ??= FakeLive(const (current: 0, longest: 0, lastDay: null));

  @override
  Stream<GlobalStreak> watchGlobal(String uid) => of(uid).watch();
}
