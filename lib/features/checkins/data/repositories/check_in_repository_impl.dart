import 'package:vow/core/errors/callable_failure_mapper.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/data/datasources/check_in_firestore_data_source.dart';
import 'package:vow/features/checkins/data/datasources/check_in_functions_data_source.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/entities/reaction.dart';
import 'package:vow/features/checkins/domain/repositories/check_in_repository.dart';

class CheckInRepositoryImpl implements CheckInRepository {
  const new(this._store, this._functions);

  final CheckInFirestoreDataSource _store;
  final CheckInFunctionsDataSource _functions;

  @override
  Stream<List<CheckIn>> watchOwn(
    String challengeId,
    String uid, {
    CalendarDay? from,
  }) => _store
      .watchOwn(challengeId, uid, fromDayKey: from?.key)
      .map((items) => [for (final c in items) c.toDomain()])
      .handleError(rethrowAsFailure);

  @override
  Stream<CheckIn> watch(String id) =>
      _store.watch(id).map((c) => c.toDomain()).handleError(rethrowAsFailure);

  @override
  Future<Result<CheckInPage>> feed(String challengeId, {Object? after}) =>
      tryCheckIn(() async {
        final (items, next) = await _store.feed(challengeId, after);
        return (items: [for (final c in items) c.toDomain()], next: next);
      });

  @override
  Future<Result<void>> submit(
    String challengeId,
    CalendarDay day, {
    required String? note,
    required List<NewPhoto> photos,
  }) => _call('submitCheckIn', {
    'challengeId': challengeId,
    'dayKey': day.key,
    'note': note,
    'photos': photosToCallable(photos),
  });

  @override
  Future<Result<void>> edit(
    String id, {
    required String revision,
    required String? note,
    required List<ProofPhoto> photos,
  }) => _call('updateCheckIn', {
    'checkInId': id,
    'revision': revision,
    'note': note,
    'photos': photosToCallable(photos),
  });

  @override
  Future<Result<void>> delete(String id, {required String revision}) =>
      _call('deleteCheckIn', {'checkInId': id, 'revision': revision});

  @override
  Future<Result<void>> addProof(String id, List<NewPhoto> photos) => _call(
    'addExtraProof',
    {'checkInId': id, 'photos': photosToCallable(photos)},
  );

  @override
  Future<Result<void>> appeal(String id, String reason) =>
      _call('appealCheckIn', {'checkInId': id, 'reason': reason});

  @override
  Future<Result<void>> react(String id, Reaction? reaction) =>
      _call('reactToCheckIn', {'checkInId': id, 'reaction': reaction?.wire});

  Future<Result<void>> _call(String name, Map<String, Object?> input) =>
      tryCheckIn(() => _functions.call(name, input));
}

/// A photo that is kept is only named.
List<Map<String, Object?>> photosToCallable(List<ProofPhoto> photos) => [
  for (final p in photos)
    switch (p) {
      SavedPhoto(:final mediaId) => {'mediaId': mediaId},
      NewPhoto(:final mediaId, :final photo) => {
        'mediaId': mediaId,
        'width': photo.width,
        'height': photo.height,
        'source': photo.source.name,
        'capturedAt': ?photo.capturedAt?.millisecondsSinceEpoch,
      },
    },
];

Never rethrowAsFailure(Object error) {
  // ignore: only_throw_errors, the presentation layer expects a Failure
  throw mapCheckInFailure(error);
}

Future<Result<T>> tryCheckIn<T>(Future<T> Function() run) async {
  try {
    return Success(await run());
  } on Object catch (e) {
    return Err(mapCheckInFailure(e));
  }
}
