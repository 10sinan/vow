import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/photos/photo_desk.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/data/services/image_proof_photo_picker.dart';
import 'package:vow/features/checkins/data/services/proof_photo_processor.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/services/proof_photo_size.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';
import 'package:vow/features/profile/data/services/avatar_image_picker.dart';
import 'package:vow/features/profile/data/services/avatar_processor.dart';
import 'package:vow/features/profile/data/services/image_avatar_picker.dart';
import 'package:vow/features/profile/domain/services/avatar_picker.dart';

import '../../../helpers/exif_jpeg.dart';
import '../check_in_samples.dart';

class _MockPicker extends Mock implements ImagePicker;

Future<Uint8List> _png(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, width / 2, height + 0.0),
    ui.Paint()..color = const ui.Color(0xFFFF0000),
  );
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

Future<ui.Image> _decode(Uint8List bytes) async =>
    (await (await ui.instantiateImageCodec(bytes)).getNextFrame()).image;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    registerFallbackValue(ImageSource.camera);
    registerFallbackValue(CameraDevice.rear);
  });

  group('the size (BR-06)', () {
    for (final (why, (w, h), expected) in [
      ('landscape', (4000, 3000), (1920, 1440)),
      ('portrait', (3000, 4000), (1440, 1920)),
      ('panorama', (12000, 1000), (1920, 160)),
      ('a line stays visible', (10000, 1), (1920, 1)),
      ('square', (1921, 1921), (1920, 1920)),
      ('exactly the limit', (1920, 1080), (1920, 1080)),
      ('small ones are not enlarged', (640, 480), (640, 480)),
    ]) {
      test(why, () {
        final size = proofPhotoSize(w, h);
        expect((size.width, size.height), expected);
      });
    }
  });

  group('ProofPhotoProcessor', () {
    test('turns upright, keeps the shape, drops metadata', () async {
      // Stored 240×80, to be shown rotated by 90°.
      final original = exifJpeg();
      expect(String.fromCharCodes(original), contains('Exif'));
      final result = await ProofPhotoProcessor.redraw(original);
      expect((result.width, result.height), (80, 240));
      final text = String.fromCharCodes(result.png);
      expect(text, isNot(contains('Exif')));
      expect(text, isNot(contains('eXIf')));
      final image = await _decode(result.png);
      expect((image.width, image.height), (80, 240));
    });

    test('scales down and tells the encoder the real size', () async {
      late (int, int) encoded;
      final result = await ProofPhotoProcessor(
        encode: (png, width, height) async {
          encoded = (width, height);
          final image = await _decode(png);
          expect((image.width, image.height), (width, height));
          return png;
        },
      ).process(await _png(2400, 1200));
      expect((result.width, result.height), (1920, 960));
      expect(encoded, (1920, 960));
    });

    test('what is transparent becomes white, not black', () async {
      final result = await ProofPhotoProcessor.redraw(await _png(20, 20));
      final pixels = (await (await _decode(result.png)).toByteData())!;
      expect(
        [for (var i = 0; i < 4; i++) pixels.getUint8(18 * 4 + i)],
        [255, 255, 255, 255],
      );
    });
  });

  group('a photo from before Android closed the app (§11)', () {
    late _MockPicker plugin;
    late SharedPreferences preferences;
    String? signedIn;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      preferences = await SharedPreferences.getInstance();
      plugin = _MockPicker();
      signedIn = 'u1';
      when(() => plugin.retrieveLostData())
          .thenAnswer((_) async => LostDataResponse.empty());
    });

    void answer(Future<XFile?> Function() pick) => when(
      () => plugin.pickImage(
        source: any(named: 'source'),
        preferredCameraDevice: any(named: 'preferredCameraDevice'),
        requestFullMetadata: any(named: 'requestFullMetadata'),
      ),
    ).thenAnswer((_) => pick());

    // What the app builds from one desk, as after every start.
    PhotoDesk desk() => PhotoDesk(plugin, preferences, () async => signedIn);
    ImageProofPhotoPicker proofs(PhotoDesk desk) => ImageProofPhotoPicker(
      desk,
      () => activeNow,
      ProofPhotoProcessor(encode: (png, _, _) async => png),
    );
    ImageAvatarPicker avatars(PhotoDesk desk) => ImageAvatarPicker(
      AvatarImagePicker(desk, () async => signedIn),
      AvatarProcessor(encode: (png) async => png),
    );

    /// Closes the app while the camera is open, with a photo waiting.
    Future<void> closeWhile(
      Future<Object?> Function(PhotoDesk desk) pick,
    ) async {
      String? stored;
      answer(() async {
        stored = preferences.getString('photo_request');
        return null;
      });
      await pick(desk());
      // Coming back cleans up; an app that was closed never comes back.
      expect(preferences.getString('photo_request'), isNull);
      expect(stored, isNotNull);
      await preferences.setString('photo_request', stored!);
      when(() => plugin.retrieveLostData()).thenAnswer(
        (_) async => LostDataResponse(file: XFile.fromData(exifJpeg())),
      );
    }

    Future<Object?> proof(PhotoDesk d) =>
        proofs(d).pick(ProofSource.camera, uid: 'u1', target: 'x');
    Future<Object?> avatar(PhotoDesk d) => avatars(d).pick(AvatarSource.camera);

    test('a proof goes back to its check-in, once', () async {
      await closeWhile(proof);
      final restarted = desk();
      final picker = proofs(restarted);
      expect(await avatars(restarted).retrieveLost(), isNull);
      expect(await picker.takeLost(uid: 'u1', target: 'other'), isNull);
      expect(await picker.takeLost(uid: 'u2', target: 'x'), isNull);
      final results = await Future.wait([
        for (var i = 0; i < 2; i++) picker.takeLost(uid: 'u1', target: 'x'),
      ]);
      final photo = results.nonNulls.single;
      expect(photo.source, ProofSource.camera);
      expect((photo.width, photo.height), (80, 240));
      verify(() => plugin.retrieveLostData()).called(2);
    });

    test('a check-in and its penalty, which share an ID, never swap', () async {
      const id = 'c1_u1_20270112';
      final penalty = penaltyPhotoTarget(id);
      for (final (from, to) in [(id, penalty), (penalty, id)]) {
        await closeWhile(
          (d) => proofs(d).pick(ProofSource.camera, uid: 'u1', target: from),
        );
        final picker = proofs(desk());
        expect(await picker.takeLost(uid: 'u1', target: to), isNull);
        expect(await picker.takeLost(uid: 'u1', target: from), isNotNull);
      }
    });

    test('what the old version stored still goes to its check-in', () async {
      await closeWhile(proof);
      await preferences.setString(
        'photo_request',
        '{"purpose":"proof","uid":"u1","target":"c1_u1_20270112",'
            '"source":"camera"}',
      );
      final picker = proofs(desk());
      expect(
        await picker.takeLost(
          uid: 'u1',
          target: penaltyPhotoTarget('c1_u1_20270112'),
        ),
        isNull,
      );
      expect(
        await picker.takeLost(uid: 'u1', target: 'c1_u1_20270112'),
        isNotNull,
      );
    });

    test('an avatar never becomes a proof', () async {
      await closeWhile(avatar);
      final restarted = desk();
      expect(await proofs(restarted).takeLost(uid: 'u1', target: ''), isNull);
      expect(await avatars(restarted).retrieveLost(), isNotNull);
      expect(await avatars(restarted).retrieveLost(), isNull);
    });

    test('is dropped if nobody knows what it was for', () async {
      for (final stored in [
        null,
        'nonsense',
        '{"purpose":"new","uid":"u1","target":"","source":"camera"}',
        '{"purpose":"avatar"}',
      ]) {
        await closeWhile(avatar);
        await (stored == null
            ? preferences.remove('photo_request')
            : preferences.setString('photo_request', stored));
        final restarted = desk();
        expect(await avatars(restarted).retrieveLost(), isNull);
        expect(preferences.getString('photo_request'), isNull);
      }
    });

    test('is dropped if somebody else is signed in now', () async {
      for (final uid in ['u2', null]) {
        signedIn = 'u1';
        await closeWhile(proof);
        signedIn = uid;
        final restarted = desk();
        expect(await avatars(restarted).retrieveLost(), isNull);
        signedIn = 'u1';
        expect(
          await proofs(restarted).takeLost(uid: 'u1', target: 'x'),
          isNull,
        );
      }
    });

    test('is dropped when the session ends', () async {
      await closeWhile(proof);
      final restarted = desk();
      expect(await avatars(restarted).retrieveLost(), isNull);
      restarted.forget();
      expect(await proofs(restarted).takeLost(uid: 'u1', target: 'x'), isNull);
    });

    test('iOS has nothing of the kind', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await desk().takeLost(PhotoPurpose.proof, uid: 'u1');
      verifyNever(() => plugin.retrieveLostData());
    });

    test('the request is forgotten after an error too', () async {
      answer(() => throw PlatformException(code: 'camera_access_denied'));
      final result = await proof(desk());
      expect((result! as Err).failure, isA<PhotoAccessFailure>());
      expect(preferences.getString('photo_request'), isNull);
    });

    test('only the camera says when a photo was taken', () async {
      answer(() async => XFile.fromData(exifJpeg()));
      for (final source in ProofSource.values) {
        final result = await proofs(desk())
            .pick(source, uid: 'u1', target: 'x');
        final photo = (result as Success<PreparedPhoto?>).value!;
        expect(photo.source, source);
        expect(
          photo.capturedAt,
          source == ProofSource.camera ? activeNow : null,
        );
      }
    });

    test('a file that is no image is a validation failure', () async {
      answer(() async => XFile.fromData(Uint8List.fromList([1, 2, 3])));
      final result = await proof(desk());
      expect((result! as Err).failure, isA<ValidationFailure>());
    });
  });
}
