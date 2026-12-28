import 'package:vow/core/result/result.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/entities/reaction.dart';

/// `next` continues after this page; it is `null` on the last one.
typedef CheckInPage = ({List<CheckIn> items, Object? next});

/// Check-ins are read directly and written only by Cloud Functions (D12).
/// Streams fail with a `Failure`.
abstract interface class CheckInRepository {
  /// Those of [uid], by day; only from [from] on if given.
  Stream<List<CheckIn>> watchOwn(
    String challengeId,
    String uid, {
    CalendarDay? from,
  });

  Stream<CheckIn> watch(String id);

  /// Everybody's, latest day first.
  Future<Result<CheckInPage>> feed(String challengeId, {Object? after});

  Future<Result<void>> submit(
    String challengeId,
    CalendarDay day, {
    required String? note,
    required List<NewPhoto> photos,
  });

  /// [revision] is the one the changes are based on (BR-11).
  Future<Result<void>> edit(
    String id, {
    required String revision,
    required String? note,
    required List<ProofPhoto> photos,
  });

  Future<Result<void>> delete(String id, {required String revision});

  Future<Result<void>> addProof(String id, List<NewPhoto> photos);

  Future<Result<void>> appeal(String id, String reason);

  /// Sets the one reaction of the signed-in user; `null` takes it back.
  Future<Result<void>> react(String id, Reaction? reaction);
}
