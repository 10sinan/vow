import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:vow/features/checkins/domain/services/proof_photo_size.dart';

/// Encodes a PNG of the given size as JPEG; replaced in tests, where the
/// plugin is missing.
typedef ProofEncoder = Future<Uint8List> Function(
  Uint8List png,
  int width,
  int height,
);

Future<Uint8List> _encodeJpeg(Uint8List png, int width, int height) =>
    FlutterImageCompress.compressWithList(
      png,
      // These limit the shorter edge, so they have to be the exact size: then
      // nothing is scaled.
      minWidth: width,
      minHeight: height,
      quality: 80,
    );

/// Scales a photo down and draws it anew, upright and without any metadata of
/// the original, such as the location (BR-06).
class ProofPhotoProcessor {
  const new({this.encode = _encodeJpeg});

  final ProofEncoder encode;

  Future<({Uint8List jpeg, int width, int height})> process(
    Uint8List original,
  ) async {
    final (:png, :width, :height) = await redraw(original);
    return (
      jpeg: await encode(png, width, height),
      width: width,
      height: height,
    );
  }

  /// Decoding applies the EXIF orientation and scales, which keeps memory use
  /// low.
  static Future<({Uint8List png, int width, int height})> redraw(
    Uint8List original,
  ) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(original);
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (width, height) {
        final size = proofPhotoSize(width, height);
        return ui.TargetImageSize(width: size.width, height: size.height);
      },
    );
    final photo = (await codec.getNextFrame()).image;
    codec.dispose();
    final (width, height) = (photo.width, photo.height);
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder)
      // JPEG has no transparency; without this it would turn black.
      ..drawRect(
        ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        ui.Paint()..color = const ui.Color(0xFFFFFFFF),
      )
      ..drawImage(photo, ui.Offset.zero, ui.Paint());
    final picture = recorder.endRecording();
    final flat = await picture.toImage(width, height);
    final png = await flat.toByteData(format: ui.ImageByteFormat.png);
    photo.dispose();
    picture.dispose();
    flat.dispose();
    return (png: png!.buffer.asUint8List(), width: width, height: height);
  }
}
