import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/firebase_failure_mapper.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/data/datasources/check_in_firestore_data_source.dart';
import 'package:vow/features/checkins/data/datasources/proof_storage_data_source.dart';
import 'package:vow/features/checkins/data/repositories/check_in_repository_impl.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/repositories/proof_photo_repository.dart';

class ProofPhotoRepositoryImpl implements ProofPhotoRepository {
  const new(this._store, this._files);

  final CheckInFirestoreDataSource _store;
  final ProofStorageDataSource _files;

  @override
  String newId() => _store.newMediaId();

  @override
  ProofUpload upload(String path, Uint8List jpeg) =>
      _FirebaseUpload(_files.upload(path, jpeg));

  @override
  Future<Result<Uint8List>> load(String path) async {
    try {
      final bytes = await _files.read(path);
      return bytes == null ? const Err(Failure.notFound()) : Success(bytes);
    } on Object catch (e) {
      return Err(mapFirebaseFailure(e));
    }
  }

  @override
  Stream<List<ProofMedia>> watchMedia(String challengeId, String checkInId) =>
      _store
          .watchMedia(challengeId, checkInId)
          .map(
            (photos) => [
              for (final (id, source) in photos)
                (id: id, source: ProofSource.parse(source)),
            ],
          )
          .handleError(rethrowAsFailure);
}

class _FirebaseUpload implements ProofUpload {
  new(this._task) {
    result = _finish();
  }

  final UploadTask _task;

  @override
  late final Future<Result<void>> result;

  Future<Result<void>> _finish() async {
    try {
      await _task;
      return const Success(null);
    } on Object catch (e) {
      return Err(mapFirebaseFailure(e));
    }
  }

  @override
  Stream<double> get progress => _task.snapshotEvents
      .where((s) => s.totalBytes > 0)
      .map((s) => s.bytesTransferred / s.totalBytes)
      // Failures are reported by [result].
      .handleError((_) {});

  @override
  Future<void> cancel() async => await _task.cancel();
}
