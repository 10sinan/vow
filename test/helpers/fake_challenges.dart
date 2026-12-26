import 'dart:async';

import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_category.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_preview.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/repositories/challenge_repository.dart';

import '../features/challenges/challenge_samples.dart' as samples;

/// A value that can be watched. `null` keeps listeners loading.
class FakeLive<T> {
  new([this._value]);

  T? _value;
  Failure? _failure;
  final _controllers = <StreamController<T>>{};

  bool get hasListener => _controllers.any((c) => c.hasListener);

  void emit(T value) {
    _value = value;
    _failure = null;
    for (final c in _controllers) {
      c.add(value);
    }
  }

  /// Later listeners keep loading.
  void clear() => _value = null;

  void fail(Failure failure) {
    _value = null;
    _failure = failure;
    // Like a Firestore listener, which does not come back after an error.
    for (final c in _controllers.toList()) {
      c.addError(failure);
      unawaited(c.close());
    }
    _controllers.clear();
  }

  Stream<T> watch() {
    late final StreamController<T> controller;
    controller = StreamController(
      onListen: () {
        final (value, failure) = (_value, _failure);
        if (failure != null) {
          controller.addError(failure);
        } else if (value != null) {
          controller.add(value);
        }
      },
      onCancel: () => _controllers.remove(controller),
    );
    _controllers.add(controller);
    return controller.stream;
  }
}

/// In-memory [ChallengeRepository]. The lists start empty; single challenges
/// keep loading until they are given a value.
class FakeChallengeRepository implements ChallengeRepository {
  final current = FakeLive<List<Challenge>>(const []);

  /// What everybody but `u1` gets. Loads until it is given a value.
  final othersCurrent = FakeLive<List<Challenge>>();
  final drafts = FakeLive<List<Challenge>>(const []);
  final pendingInvites = FakeLive<List<ChallengeInvite>>(const []);
  final byId = <String, FakeLive<Challenge>>{};
  final participants = <String, FakeLive<List<ChallengeParticipant>>>{};
  final invites = <String, FakeLive<List<ChallengeInvite>>>{};

  /// Pages of finished challenges, in order.
  List<Result<List<Challenge>>> finishedPages = [const Success([])];
  Result<ChallengePreview>? previewResult;

  /// The outcome of the next writes: `null` is a success, as is every write
  /// once these are used up.
  final failures = <Failure?>[];
  Map<String, ChallengeErrorCode?> inviteOutcome = const {};
  Completer<void>? pending;
  final calls = <String>[];

  /// As if the answer to an earlier publishing had been lost.
  bool alreadyPublished = false;
  ChallengeSettings? saved;
  ChallengeCategory? savedCategory;

  /// Puts a challenge with its members and invites on record.
  void put(
    Challenge challenge, {
    List<ChallengeParticipant> members = const [],
    List<ChallengeInvite> sent = const [],
  }) {
    live(challenge.id).emit(challenge);
    (participants[challenge.id] ??= FakeLive()).emit(members);
    (invites[challenge.id] ??= FakeLive()).emit(sent);
  }

  FakeLive<Challenge> live(String id) => byId[id] ??= FakeLive();

  bool get hasListeners =>
      current.hasListener ||
      drafts.hasListener ||
      pendingInvites.hasListener ||
      byId.values.any((l) => l.hasListener) ||
      participants.values.any((l) => l.hasListener) ||
      invites.values.any((l) => l.hasListener);

  Future<Result<T>> _do<T>(String call, T value) async {
    calls.add(call);
    final p = pending;
    if (p != null) await p.future;
    final failure = failures.isEmpty ? null : failures.removeAt(0);
    return failure == null ? Success(value) : Err(failure);
  }

  @override
  Stream<List<Challenge>> watchCurrent(String uid) =>
      (uid == 'u1' ? current : othersCurrent).watch();

  @override
  Stream<List<Challenge>> watchDrafts(String uid) => drafts.watch();

  @override
  Stream<List<ChallengeInvite>> watchPendingInvites(String uid) =>
      pendingInvites.watch();

  @override
  Future<Result<ChallengePage>> finished(String uid, {Object? after}) async {
    final index = (after as int?) ?? 0;
    calls.add('finished:$index');
    final p = pending;
    if (p != null) await p.future;
    return switch (finishedPages[index]) {
      Success(:final value) => Success((
        items: value,
        next: index + 1 < finishedPages.length ? index + 1 : null,
      )),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Stream<Challenge> watchChallenge(String id) => live(id).watch();

  @override
  Stream<List<ChallengeParticipant>> watchParticipants(String id) =>
      (participants[id] ??= FakeLive()).watch();

  @override
  Stream<List<ChallengeInvite>> watchInvites(
    String id, {
    required String ownerId,
  }) => (invites[id] ??= FakeLive()).watch();

  int _ids = 0;

  @override
  String newId() => 'new${++_ids}';

  @override
  Future<Result<bool>> saveDraft(
    String id, {
    required String ownerId,
    required ChallengeSettings settings,
    ChallengeCategory? category,
  }) {
    saved = settings;
    savedCategory = category;
    return _do('saveDraft:$id', !alreadyPublished);
  }

  @override
  Future<Result<String>> publish(String id, List<String> inviteeIds) =>
      _do('publish:$id:${inviteeIds.join(',')}', 'ABC234');

  @override
  Future<Result<void>> update(String id, ChallengeSettings settings) {
    saved = settings;
    return _do('update:$id', null);
  }

  @override
  Future<Result<void>> cancel(String id) => _do('cancel:$id', null);

  @override
  Future<Result<Map<String, ChallengeErrorCode?>>> invite(
    String id,
    List<String> inviteeIds,
  ) => _do('invite:$id:${inviteeIds.join(',')}', {
    for (final uid in inviteeIds) uid: inviteOutcome[uid],
  });

  @override
  Future<Result<void>> withdrawInvite(String id, String inviteeId) =>
      _do('withdraw:$id:$inviteeId', null);

  @override
  Future<Result<ChallengePreview>> previewByCode(String code) =>
      _preview('previewCode:$code');

  @override
  Future<Result<ChallengePreview>> previewInvite(String id) =>
      _preview('previewInvite:$id');

  Future<Result<ChallengePreview>> _preview(String call) async {
    calls.add(call);
    final result = previewResult;
    return result ?? await Completer<Result<ChallengePreview>>().future;
  }

  @override
  Future<Result<void>> acceptInvite(String id, {required int termsVersion}) =>
      _do('accept:$id:$termsVersion', null);

  @override
  Future<Result<void>> declineInvite(String id, ChallengeRole role) =>
      _do('decline:$id:${role.name}', null);

  @override
  Future<Result<String>> joinByCode(String code, {required int termsVersion}) =>
      _do('join:$code:$termsVersion', 'c1');

  @override
  Future<Result<void>> leave(String id) => _do('leave:$id', null);

  @override
  Future<Result<void>> removePlayer(String id, String userId) =>
      _do('remove:$id:$userId', null);

  @override
  Future<Result<void>> replaceModerator(String id, String moderatorId) =>
      _do('replaceModerator:$id:$moderatorId', null);
}

class FakeChallengeCategoryRepository implements ChallengeCategoryRepository {
  final live = FakeLive<List<ChallengeCategory>>(samples.categories);

  @override
  Stream<List<ChallengeCategory>> watchActive() => live.watch();
}
