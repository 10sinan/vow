import 'dart:typed_data';

import 'package:flutter/painting.dart' show PaintingBinding;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/providers/session_value.dart';
import 'package:vow/features/checkins/data/check_ins_data_providers.dart';

part 'proof_image_providers.g.dart';

/// The latest photos, so that scrolling back does not download them again.
class ProofImageCache {
  static const maxPhotos = 30;

  final _photos = <String, Uint8List>{};
  bool _isClosed = false;

  int get length => _photos.length;

  Uint8List? operator [](String path) {
    final photo = _photos.remove(path);
    // Moves it to the end: the first one is the one not used for longest.
    return photo == null ? null : _photos[path] = photo;
  }

  void operator []=(String path, Uint8List photo) {
    if (_isClosed) return;
    _photos.remove(path);
    _photos[path] = photo;
    if (_photos.length > maxPhotos) _photos.remove(_photos.keys.first);
  }

  /// Forgets everything, also what is still being downloaded.
  void close() {
    _isClosed = true;
    _photos.clear();
  }
}

/// Belongs to one session: whoever signs in next finds nothing (§8.2).
@Riverpod(keepAlive: true)
ProofImageCache proofImageCache(Ref ref) {
  final cache = ProofImageCache();
  ref
    ..watch(activeUidProvider)
    // At once: nobody may ask for this provider again for a long time.
    ..onDispose(() {
      cache.close();
      // The decoded ones as well.
      PaintingBinding.instance.imageCache
        ..clear()
        ..clearLiveImages();
    });
  return cache;
}

/// The photo at [path], read with the rights of the signed-in user (D15).
@Riverpod(retry: noRetry)
Future<Uint8List> proofImage(Ref ref, String path) async {
  final cache = ref.watch(proofImageCacheProvider);
  // ignore: only_throw_errors, the screen turns a Failure into a message
  if (ref.watch(activeUidProvider) == null) throw const Failure.permission();
  final cached = cache[path];
  if (cached != null) return cached;
  final photo = valueOrThrow(
    await ref.watch(proofPhotoRepositoryProvider).load(path),
  );
  return cache[path] = photo;
}
