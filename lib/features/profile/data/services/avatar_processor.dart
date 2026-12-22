import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Edge length of a stored avatar in pixels (BR-02).
const avatarSize = 512;

/// Encodes PNG [bytes] as JPEG; replaced in tests, where the plugin is missing.
typedef JpegEncoder = Future<Uint8List> Function(Uint8List bytes);

Future<Uint8List> _encodeJpeg(Uint8List png) =>
    FlutterImageCompress.compressWithList(
      png,
      minWidth: avatarSize,
      minHeight: avatarSize,
      quality: 80,
    );

/// Turns any photo into a centred square avatar. The pixels are redrawn, so no
/// metadata (location, camera, …) of the original survives.
class AvatarProcessor {
  const new({this.encode = _encodeJpeg});

  final JpegEncoder encode;

  Future<Uint8List> process(Uint8List original) async =>
      await encode(await cropToSquarePng(original));

  /// Decoding applies the EXIF orientation. Large photos are scaled down
  /// while decoding, which keeps memory use low.
  static Future<Uint8List> cropToSquarePng(Uint8List original) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(original);
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (width, height) {
        final shortest = width < height ? width : height;
        if (shortest <= avatarSize) return ui.TargetImageSize(width: width);
        final scale = avatarSize / shortest;
        return ui.TargetImageSize(
          width: (width * scale).ceil(),
          height: (height * scale).ceil(),
        );
      },
    );
    final photo = (await codec.getNextFrame()).image;
    codec.dispose();
    final side = (photo.width < photo.height ? photo.width : photo.height)
        .toDouble();
    const target = ui.Rect.fromLTWH(0, 0, avatarSize + 0.0, avatarSize + 0.0);
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder)
      // JPEG has no transparency; without this it would turn black.
      ..drawRect(target, ui.Paint()..color = const ui.Color(0xFFFFFFFF))
      ..drawImageRect(
        photo,
        ui.Rect.fromLTWH(
          (photo.width - side) / 2,
          (photo.height - side) / 2,
          side,
          side,
        ),
        target,
        ui.Paint()..filterQuality = ui.FilterQuality.medium,
      );
    final picture = recorder.endRecording();
    final square = await picture.toImage(avatarSize, avatarSize);
    final png = await square.toByteData(format: ui.ImageByteFormat.png);
    photo.dispose();
    picture.dispose();
    square.dispose();
    return png!.buffer.asUint8List();
  }
}
