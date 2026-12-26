import 'dart:typed_data';

import 'package:meta/meta.dart';

enum ProofSource {
  camera,
  gallery;

  static ProofSource parse(String? value) =>
      value == 'camera' ? camera : gallery;
}

/// What is known about a stored photo (`proofMedia/{id}`).
typedef ProofMedia = ({String id, ProofSource source});

/// A photo that is ready to be uploaded: a JPEG without metadata (BR-06).
@immutable
final class PreparedPhoto {
  const new({
    required this.jpeg,
    required this.width,
    required this.height,
    required this.source,
    this.capturedAt,
  });

  final Uint8List jpeg;
  final int width;
  final int height;
  final ProofSource source;

  /// Only for the camera, by the clock of the device.
  final DateTime? capturedAt;
}

/// A photo of a check-in that is being written.
@immutable
sealed class ProofPhoto {
  const new(this.mediaId);

  /// Names the file. It serves only once (§5).
  final String mediaId;
}

/// Part of the check-in already.
final class SavedPhoto extends ProofPhoto {
  const new(super.mediaId);
}

final class NewPhoto extends ProofPhoto {
  const new(super.mediaId, this.photo, {this.isUploaded = false});

  final PreparedPhoto photo;

  /// Known to be stored, so it must not be sent again: files are written once.
  final bool isUploaded;

  NewPhoto uploaded() => NewPhoto(mediaId, photo, isUploaded: true);

  /// To be uploaded again, because what became of the last try is unknown.
  NewPhoto renamed(String mediaId) => NewPhoto(mediaId, photo);
}
