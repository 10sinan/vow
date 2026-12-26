import 'package:vow/core/errors/callable_failure_mapper.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/firebase_failure_mapper.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/challenges/data/datasources/challenge_firestore_data_source.dart';
import 'package:vow/features/challenges/data/datasources/challenge_functions_data_source.dart';
import 'package:vow/features/challenges/data/models/challenge_dto.dart';
import 'package:vow/features/challenges/data/models/challenge_preview_dto.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_category.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_preview.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/repositories/challenge_repository.dart';

class ChallengeRepositoryImpl implements ChallengeRepository {
  const new(this._store, this._functions);

  final ChallengeFirestoreDataSource _store;
  final ChallengeFunctionsDataSource _functions;

  @override
  Stream<List<Challenge>> watchCurrent(String uid) =>
      _stream(_store.watchCurrent(uid).map(_challenges));

  @override
  Stream<List<Challenge>> watchDrafts(String uid) =>
      _stream(_store.watchDrafts(uid).map(_challenges));

  @override
  Stream<List<ChallengeInvite>> watchPendingInvites(String uid) => _stream(
    _store
        .watchPendingInvites(uid)
        .map(
          (invites) =>
              [for (final i in invites) i.toDomain()]
                ..sort((a, b) => a.startDate.compareTo(b.startDate)),
        ),
  );

  @override
  Future<Result<ChallengePage>> finished(String uid, {Object? after}) =>
      _try(() async {
        final (items, next) = await _store.finished(uid, after);
        return (items: _challenges(items), next: next);
      });

  @override
  Stream<Challenge> watchChallenge(String id) =>
      _stream(_store.watchChallenge(id).map((dto) => dto.toDomain()));

  @override
  Stream<List<ChallengeParticipant>> watchParticipants(String id) => _stream(
    _store
        .watchParticipants(id)
        .map((records) => [for (final r in records) r.toDomain()]),
  );

  @override
  Stream<List<ChallengeInvite>> watchInvites(
    String id, {
    required String ownerId,
  }) => _stream(
    _store
        .watchInvites(id, ownerId)
        .map((invites) => [for (final i in invites) i.toDomain()]),
  );

  @override
  String newId() => _store.newId();

  @override
  Future<Result<bool>> saveDraft(
    String id, {
    required String ownerId,
    required ChallengeSettings settings,
    ChallengeCategory? category,
  }) async {
    final result = await _try(
      () => _store.saveDraft(
        id,
        ownerId: ownerId,
        settings: settings,
        category: category,
      ),
    );
    // The settings were checked first, so a denial means that the moderator
    // or the category has become unavailable meanwhile.
    return result is Err<bool> && result.failure is PermissionFailure
        ? const Err(Failure.conflict())
        : result;
  }

  @override
  Future<Result<String>> publish(String id, List<String> inviteeIds) =>
      _try(() async {
        final result = await _functions.call('publishChallenge', {
          'challengeId': id,
          'inviteeIds': inviteeIds,
        });
        return result['inviteCode'] as String;
      });

  @override
  Future<Result<void>> update(String id, ChallengeSettings settings) => _call(
    'updateChallenge',
    {'challengeId': id, 'settings': settingsToCallable(settings)},
  );

  @override
  Future<Result<void>> cancel(String id) => _try(() => _store.cancel(id));

  @override
  Future<Result<Map<String, ChallengeErrorCode?>>> invite(
    String id,
    List<String> inviteeIds,
  ) => _try(() async {
    final result = await _functions.call('inviteToChallenge', {
      'challengeId': id,
      'inviteeIds': inviteeIds,
    });
    return {
      for (final entry in (result['results'] as List).cast<Json>())
        entry['userId'] as String: entry['error'] == null
            ? null
            : ChallengeErrorCode.parse(entry['error']) ??
                  ChallengeErrorCode.notAllowed,
    };
  });

  @override
  Future<Result<void>> withdrawInvite(String id, String inviteeId) =>
      _call('withdrawInvite', {'challengeId': id, 'inviteeId': inviteeId});

  @override
  Future<Result<ChallengePreview>> previewByCode(String code) =>
      _preview({'code': code});

  @override
  Future<Result<ChallengePreview>> previewInvite(String id) =>
      _preview({'challengeId': id});

  Future<Result<ChallengePreview>> _preview(Map<String, Object?> input) => _try(
    () async => ChallengePreviewDto.fromJson(
      await _functions.call('previewChallenge', input),
    ).toDomain(),
  );

  @override
  Future<Result<void>> acceptInvite(String id, {required int termsVersion}) =>
      _call('respondToInvite', {
        'challengeId': id,
        'accept': true,
        'termsVersion': termsVersion,
      });

  @override
  Future<Result<void>> declineInvite(String id, ChallengeRole role) => _call(
    'respondToInvite',
    {'challengeId': id, 'accept': false, 'role': role.name},
  );

  @override
  Future<Result<String>> joinByCode(String code, {required int termsVersion}) =>
      _try(() async {
        final result = await _functions.call('joinChallengeByCode', {
          'code': code,
          'termsVersion': termsVersion,
        });
        return result['challengeId'] as String;
      });

  @override
  Future<Result<void>> leave(String id) =>
      _call('leaveChallenge', {'challengeId': id});

  @override
  Future<Result<void>> removePlayer(String id, String userId) =>
      _call('removeParticipant', {'challengeId': id, 'userId': userId});

  @override
  Future<Result<void>> replaceModerator(String id, String moderatorId) => _call(
    'replaceModerator',
    {'challengeId': id, 'moderatorId': moderatorId},
  );

  Future<Result<void>> _call(String name, Map<String, Object?> input) =>
      _try(() => _functions.call(name, input));

  static Future<Result<T>> _try<T>(Future<T> Function() run) async {
    try {
      return Success(await run());
    } on Object catch (e) {
      return Err(mapChallengeFailure(e));
    }
  }

  static Stream<T> _stream<T>(Stream<T> source) =>
      // ignore: only_throw_errors, the UI expects a Failure
      source.handleError((Object e) => throw mapChallengeFailure(e));

  static List<Challenge> _challenges(List<ChallengeDto> dtos) => [
    for (final dto in dtos) dto.toDomain(),
  ];
}

class ChallengeCategoryRepositoryImpl implements ChallengeCategoryRepository {
  const new(this._source);

  final CategoryFirestoreDataSource _source;

  @override
  Stream<List<ChallengeCategory>> watchActive() =>
      _source.watchActive()
      // ignore: only_throw_errors, the UI expects a Failure
      .handleError((Object e) => throw mapFirebaseFailure(e));
}
