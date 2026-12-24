import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/profile/data/services/avatar_processor.dart';
import 'package:vow/features/profile/domain/services/avatar_picker.dart';

class ImageAvatarPicker implements AvatarPicker {
  const new(this._picker, [this._processor = const AvatarProcessor()]);

  final ImagePicker _picker;
  final AvatarProcessor _processor;

  @override
  Future<Result<Uint8List?>> pick(AvatarSource source) async {
    try {
      final file = await _picker.pickImage(
        source: switch (source) {
          AvatarSource.camera => ImageSource.camera,
          AvatarSource.gallery => ImageSource.gallery,
        },
        preferredCameraDevice: CameraDevice.front,
        // Otherwise iOS asks for full library access just to read metadata.
        requestFullMetadata: false,
      );
      if (file == null) return const Success(null);
      return Success(await _processor.process(await file.readAsBytes()));
    } on PlatformException catch (e) {
      return Err(
        e.code.contains('access_denied') || e.code.contains('access_restricted')
            ? Failure.photoAccess(message: e.code)
            : Failure.unknown(message: e.code),
      );
    } on Object catch (e) {
      // Not an image, or a format the device cannot decode.
      return Err(Failure.validation(message: '$e'));
    }
  }

  @override
  Future<Uint8List?> retrieveLost() async {
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      final file = (await _picker.retrieveLostData()).file;
      return file == null
          ? null
          : await _processor.process(await file.readAsBytes());
    } on Object catch (e) {
      debugPrint('retrieveLost failed: $e');
      return null;
    }
  }
}
