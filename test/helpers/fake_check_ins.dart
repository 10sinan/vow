import 'dart:async';
import 'dart:typed_data';

import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/entities/reaction.dart';
import 'package:vow/features/checkins/domain/repositories/check_in_repository.dart';
import 'package:vow/features/checkins/domain/repositories/proof_photo_repository.dart';
import 'package:vow/features/checkins/domain/services/proof_photo_picker.dart';
import 'package:vow/features/reviews/domain/repositories/review_repository.dart';

import 'fake_challenges.dart';
import 'fakes.dart';

/// Writes that are recorded as text and answered from a list.
mixin _Writes {
  /// The outcome of the next writes: `null` is a success, as is every write
  /// once these are used up.
  final failures = <Failure?>[];
  Completer<void>? pending;
  final calls = <String>[];

  Future<Result<void>> _do(String call) async {
    calls.add(call);
    await pending?.future;
    final failure = failures.isEmpty ? null : failures.removeAt(0);
    return failure == null ? const Success(null) : Err(failure);
  }
}

/// In-memory [CheckInRepository]. Lists start empty; single check-ins keep
/// loading until they are given a value.
class FakeCheckInRepository with _Writes implements CheckInRepository {
  final _own = <String, FakeLive<List<CheckIn>>>{};
  final _byId = <String, FakeLive<CheckIn>>{};

  /// The first day asked for with `watchOwn`, by challenge.
  final askedFrom = <String, CalendarDay?>{};

  /// Pages of the feed, in order.
  List<Result<List<CheckIn>>> feedPages = [const Success([])];
  int feedReads = 0;

  /// Holds back the pages after the first one.
  Completer<void>? morePending;

  /// The photos of the last write.
  List<ProofPhoto> photos = const [];

  /// Those of the signed-in user in one challenge.
  FakeLive<List<CheckIn>> own(String challengeId) =>
      _own[challengeId] ??= FakeLive(const []);

  FakeLive<CheckIn> live(String id) => _byId[id] ??= FakeLive();

  /// Puts check-ins on record; those of `u1` are also in the own list.
  void put(List<CheckIn> checkIns) {
    for (final c in checkIns) {
      live(c.id).emit(c);
    }
    final mine = [
      for (final c in checkIns)
        if (c.userId == 'u1') c,
    ];
    for (final id in {for (final c in mine) c.challengeId}) {
      own(id).emit([
        for (final c in mine)
          if (c.challengeId == id) c,
      ]);
    }
  }

  bool get hasListeners =>
      _own.values.any((l) => l.hasListener) ||
      _byId.values.any((l) => l.hasListener);

  @override
  Stream<List<CheckIn>> watchOwn(
    String challengeId,
    String uid, {
    CalendarDay? from,
  }) {
    askedFrom[challengeId] = from;
    return own(challengeId).watch();
  }

  @override
  Stream<CheckIn> watch(String id) => live(id).watch();

  @override
  Future<Result<CheckInPage>> feed(String challengeId, {Object? after}) async {
    feedReads++;
    final index = after as int? ?? 0;
    if (index > 0) await morePending?.future;
    return switch (feedPages[index]) {
      Success(value: final items) => Success((
        items: items,
        next: index + 1 < feedPages.length ? index + 1 : null,
      )),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<void>> submit(
    String challengeId,
    CalendarDay day, {
    required String? note,
    required List<NewPhoto> photos,
  }) {
    this.photos = photos;
    return _do('submit $challengeId ${day.key} $note ${_ids(photos)}');
  }

  @override
  Future<Result<void>> edit(
    String id, {
    required String revision,
    required String? note,
    required List<ProofPhoto> photos,
  }) {
    this.photos = photos;
    return _do('edit $id $revision $note ${_ids(photos)}');
  }

  @override
  Future<Result<void>> delete(String id, {required String revision}) =>
      _do('delete $id $revision');

  @override
  Future<Result<void>> addProof(String id, List<NewPhoto> photos) {
    this.photos = photos;
    return _do('addProof $id ${_ids(photos)}');
  }

  @override
  Future<Result<void>> appeal(String id, String reason) =>
      _do('appeal $id $reason');

  @override
  Future<Result<void>> react(String id, Reaction? reaction) =>
      _do('react $id ${reaction?.wire}');

  static String _ids(List<ProofPhoto> photos) =>
      photos.map((p) => p.mediaId).join(',');
}

class FakeReviewRepository with _Writes implements ReviewRepository {
  final _queues = <String, FakeLive<List<CheckIn>>>{};
  final _histories = <String, FakeLive<List<CheckInReview>>>{};

  FakeLive<List<CheckIn>> queue(String challengeId) =>
      _queues[challengeId] ??= FakeLive(const []);

  FakeLive<List<CheckInReview>> history(String checkInId) =>
      _histories[checkInId] ??= FakeLive(const []);

  bool get hasListeners =>
      _queues.values.any((l) => l.hasListener) ||
      _histories.values.any((l) => l.hasListener);

  @override
  Stream<List<CheckIn>> watchQueue(String challengeId) =>
      queue(challengeId).watch();

  @override
  Stream<List<CheckInReview>> watchHistory(
    String challengeId,
    String checkInId,
  ) => history(checkInId).watch();

  @override
  Future<Result<void>> decide(
    String checkInId, {
    required String revision,
    required ReviewDecision decision,
    String? reason,
  }) => _do('${decision.name} $checkInId $revision $reason');
}

class FakeProofUpload implements ProofUpload {
  new(this.path);

  final String path;
  final progressController = StreamController<double>();
  final completer = Completer<Result<void>>();
  bool cancelled = false;

  void finish([Result<void> result = const Success(null)]) {
    completer.complete(result);
    unawaited(progressController.close());
  }

  @override
  Stream<double> get progress => progressController.stream;

  @override
  Future<Result<void>> get result => completer.future;

  @override
  Future<void> cancel() async {
    cancelled = true;
    if (!completer.isCompleted) finish(const Err(Failure.cancelled()));
  }
}

class FakeProofPhotoRepository implements ProofPhotoRepository {
  final uploads = <FakeProofUpload>[];

  /// Completes uploads by itself unless `false`.
  bool autoUpload = true;

  /// The outcome of the next uploads; success once used up.
  final uploadResults = <Result<void>>[];

  /// What [load] answers for a path; every other photo opens.
  final loadFailures = <String, Failure>{};
  final loads = <String>[];
  final _media = <String, FakeLive<List<ProofMedia>>>{};
  int _ids = 0;

  FakeLive<List<ProofMedia>> media(String checkInId) =>
      _media[checkInId] ??= FakeLive(const []);

  @override
  String newId() => 'new-${++_ids}';

  @override
  ProofUpload upload(String path, Uint8List jpeg) {
    final upload = FakeProofUpload(path);
    uploads.add(upload);
    if (autoUpload) {
      upload.finish(
        uploadResults.isEmpty ? const Success(null) : uploadResults.removeAt(0),
      );
    }
    return upload;
  }

  @override
  Future<Result<Uint8List>> load(String path) async {
    loads.add(path);
    final failure = loadFailures[path];
    return failure == null ? Success(onePixelPng) : Err(failure);
  }

  @override
  Stream<List<ProofMedia>> watchMedia(String challengeId, String checkInId) =>
      media(checkInId).watch();
}

class FakeProofPhotoPicker implements ProofPhotoPicker {
  /// Overrides the photo that is picked; a success with `null` backs out.
  Result<PreparedPhoto?>? result;
  Completer<void>? pending;
  final asked = <(ProofSource, String)>[];

  /// The photo Android kept for one target.
  (String, PreparedPhoto)? lost;
  Completer<void>? lostPending;

  @override
  Future<Result<PreparedPhoto?>> pick(
    ProofSource source, {
    required String uid,
    required String target,
  }) async {
    asked.add((source, target));
    await pending?.future;
    return result ?? Success(preparedPhoto(source));
  }

  @override
  Future<PreparedPhoto?> takeLost({
    required String uid,
    required String target,
  }) async {
    await lostPending?.future;
    final photo = lost;
    if (photo == null || photo.$1 != target) return null;
    lost = null;
    return photo.$2;
  }
}

PreparedPhoto preparedPhoto([ProofSource source = ProofSource.camera]) =>
    PreparedPhoto(jpeg: onePixelPng, width: 1, height: 1, source: source);
