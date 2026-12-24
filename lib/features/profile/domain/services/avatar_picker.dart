import 'dart:typed_data';

import 'package:vow/core/result/result.dart';

enum AvatarSource { camera, gallery }

/// Picks a photo and turns it into an upload-ready avatar: a centred 512×512
/// JPEG without metadata (BR-02).
abstract interface class AvatarPicker {
  /// `null` when the user backs out of the picker.
  Future<Result<Uint8List?>> pick(AvatarSource source);

  /// Android may kill the app while the camera is open; this returns the photo
  /// taken then, if any.
  Future<Uint8List?> retrieveLost();
}
