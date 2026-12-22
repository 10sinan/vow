import 'dart:async';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/data/datasources/user_firestore_data_source.dart';
import 'package:vow/features/auth/domain/entities/notification_prefs.dart';
import 'package:vow/features/profile/data/datasources/avatar_storage_data_source.dart';
import 'package:vow/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:vow/features/profile/data/services/avatar_processor.dart';
import 'package:vow/features/profile/data/services/image_avatar_picker.dart';
import 'package:vow/features/profile/domain/entities/profile_update.dart';
import 'package:vow/features/profile/domain/services/avatar_picker.dart';
import 'package:vow/features/reports/data/repositories/report_repository_impl.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

import '../../../helpers/exif_jpeg.dart';

class _MockStorage extends Mock implements FirebaseStorage;

class _MockReference extends Mock implements Reference;

class _MockSnapshot extends Mock implements TaskSnapshot;

class _MockPicker extends Mock implements ImagePicker;

class _FakeTask extends Fake implements UploadTask {
  final completer = Completer<TaskSnapshot>();
  final snapshots = StreamController<TaskSnapshot>();

  /// What the plugin answers; `false` when it does not know the task yet.
  bool cancellable = true;
  int cancels = 0;

  @override
  Stream<TaskSnapshot> get snapshotEvents => snapshots.stream;

  @override
  Future<bool> cancel() async {
    cancels++;
    if (!cancellable) return false;
    if (completer.isCompleted) return false;
    completer.completeError(
      FirebaseException(plugin: 'firebase_storage', code: 'canceled'),
    );
    return true;
  }

  @override
  Future<S> then<S>(
    FutureOr<S> Function(TaskSnapshot) onValue, {
    Function? onError,
  }) => completer.future.then(onValue, onError: onError);
}

void main() {
  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(Duration.zero);
    registerFallbackValue(ImageSource.camera);
    registerFallbackValue(CameraDevice.front);
  });

  late FakeFirebaseFirestore firestore;
  late _MockReference file;
  late ProfileRepositoryImpl repo;
  final jpeg = Uint8List.fromList([1, 2, 3]);

  Future<Map<String, dynamic>> user() async =>
      (await firestore.doc('users/u1').get()).data()!;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    await firestore.doc('users/u1').set({'uid': 'u1', 'photoUrl': 'old'});
    final storage = _MockStorage();
    file = _MockReference();
    when(() => storage.ref('avatars/u1/avatar.jpg')).thenReturn(file);
    repo = ProfileRepositoryImpl(
      UserFirestoreDataSource(firestore),
      AvatarStorageDataSource(storage),
    );
    verify(() => storage.setMaxUploadRetryTime(const Duration(seconds: 20)));
  });

  group('updateProfile', () {
    test('writes only the changed fields and no updatedAt', () async {
      await repo.updateProfile(
        'u1',
        const ProfileUpdate(displayName: 'Ada', bio: (value: null)),
      );
      expect(await user(), {
        'uid': 'u1',
        'photoUrl': 'old',
        'displayName': 'Ada',
        'bio': null,
      });
    });

    test('writes the notification map as a whole', () async {
      await repo.updateProfile(
        'u1',
        const ProfileUpdate(
          locale: 'en',
          timezone: 'UTC',
          notificationPrefs: NotificationPrefs(social: false),
        ),
      );
      expect((await user())['notificationPrefs'], {
        'reminders': true,
        'reviews': true,
        'social': false,
        'penalties': true,
      });
    });
  });

  group('avatar', () {
    late _FakeTask task;

    setUp(() {
      task = _FakeTask();
      when(() => file.putData(any(), any())).thenAnswer((_) => task);
      when(() => file.getDownloadURL()).thenAnswer((_) async => 'https://new');
    });

    test(
      'uploads as image/jpeg, reports progress and returns the URL',
      () async {
        final upload = repo.uploadAvatar('u1', jpeg);
        final snapshot = _MockSnapshot();
        when(() => snapshot.bytesTransferred).thenReturn(1);
        when(() => snapshot.totalBytes).thenReturn(4);
        final progress = upload.progress.first;
        task.snapshots.add(snapshot);
        expect(await progress, 0.25);
        task.completer.complete(snapshot);
        expect((await upload.result as Success<String>).value, 'https://new');

        final metadata =
            verify(() => file.putData(jpeg, captureAny())).captured.single
                as SettableMetadata;
        expect(metadata.contentType, 'image/jpeg');
        // Nobody sees the photo before its URL is saved.
        expect((await user())['photoUrl'], 'old');
      },
    );

    test('cancelling reports a cancellation', () async {
      final upload = repo.uploadAvatar('u1', jpeg);
      await upload.cancel();
      await upload.cancel();
      expect(
        (await upload.result as Err<String>).failure,
        isA<CancelledFailure>(),
      );
    });

    test('a cancel that came too early can be repeated', () async {
      final upload = repo.uploadAvatar('u1', jpeg);
      task.cancellable = false;
      await upload.cancel();
      task.cancellable = true;
      await upload.cancel();
      expect(
        (await upload.result as Err<String>).failure,
        isA<CancelledFailure>(),
      );
    });

    test('a stored file is not cancelled any more', () async {
      final url = Completer<String>();
      when(() => file.getDownloadURL()).thenAnswer((_) => url.future);
      final upload = repo.uploadAvatar('u1', jpeg);
      task.completer.complete(_MockSnapshot());
      await pumpEventQueue();
      await upload.cancel();
      expect(task.cancels, 0);
      url.complete('https://new');
      expect((await upload.result as Success<String>).value, 'https://new');
    });

    test('discarding deletes the file and leaves the profile alone', () async {
      when(() => file.delete()).thenAnswer((_) async {});
      await repo.discardAvatar('u1');
      verify(() => file.delete()).called(1);
      expect((await user())['photoUrl'], 'old');
    });

    test('removal clears the URL before deleting the file', () async {
      Object? urlAtDelete = 'not deleted';
      when(() => file.delete()).thenAnswer((_) async {
        urlAtDelete = (await user())['photoUrl'];
      });
      expect((await repo.removeAvatar('u1')).isSuccess, isTrue);
      expect(urlAtDelete, isNull);
    });

    test('a file that is already gone does not matter', () async {
      when(() => file.delete()).thenThrow(
        FirebaseException(plugin: 'firebase_storage', code: 'object-not-found'),
      );
      expect((await repo.removeAvatar('u1')).isSuccess, isTrue);
    });
  });

  group('AvatarProcessor', () {
    test(
      'applies the EXIF orientation, crops the centre, drops metadata',
      () async {
        // 60×20 pixels: red | green | blue, to be shown rotated by 90°.
        final original = exifJpeg();
        expect(String.fromCharCodes(original), contains('Exif'));

        final png = await AvatarProcessor.cropToSquarePng(original);
        expect(String.fromCharCodes(png), isNot(contains('Exif')));
        expect(String.fromCharCodes(png), isNot(contains('eXIf')));

        final codec = await ui.instantiateImageCodec(png);
        final image = (await codec.getNextFrame()).image;
        expect((image.width, image.height), (avatarSize, avatarSize));
        final pixels = (await image.toByteData())!;
        // Only the green middle is left, whichever way the photo is turned.
        for (final (x, y) in [(20, 20), (490, 20), (256, 256), (20, 490)]) {
          final o = (y * avatarSize + x) * 4;
          expect(pixels.getUint8(o), lessThan(90), reason: 'red at $x,$y');
          expect(pixels.getUint8(o + 1), greaterThan(150), reason: 'green');
          expect(pixels.getUint8(o + 2), lessThan(90), reason: 'blue');
        }
      },
    );

    test('a portrait photo stored sideways is turned upright', () async {
      final png = await AvatarProcessor.cropToSquarePng(exifJpeg(halves: true));
      final codec = await ui.instantiateImageCodec(png);
      final image = (await codec.getNextFrame()).image;
      final pixels = (await image.toByteData())!;
      int red(int x, int y) => pixels.getUint8((y * avatarSize + x) * 4);
      // Stored: red left, blue right. Orientation 6 turns left to top.
      expect(red(256, 40), greaterThan(150));
      expect(red(256, 470), lessThan(90));
      expect(red(40, 40), greaterThan(150));
    });
  });

  group('ImageAvatarPicker', () {
    late _MockPicker picker;
    late ImageAvatarPicker service;

    void answer(Future<XFile?> Function() pick) => when(
      () => picker.pickImage(
        source: any(named: 'source'),
        preferredCameraDevice: any(named: 'preferredCameraDevice'),
        requestFullMetadata: any(named: 'requestFullMetadata'),
      ),
    ).thenAnswer((_) => pick());

    setUp(() {
      picker = _MockPicker();
      service = ImageAvatarPicker(
        picker,
        AvatarProcessor(encode: (png) async => png),
      );
    });

    test('backing out is not an error', () async {
      answer(() async => null);
      final result = await service.pick(AvatarSource.gallery);
      expect((result as Success<Uint8List?>).value, isNull);
    });

    test('a processed photo comes back', () async {
      answer(() async => XFile.fromData(exifJpeg()));
      final result = await service.pick(AvatarSource.camera);
      expect((result as Success<Uint8List?>).value, isNotEmpty);
    });

    test('a photo from before Android killed the app', () async {
      // Tests run as Android by default.
      when(() => picker.retrieveLostData()).thenAnswer(
        (_) async => LostDataResponse(file: XFile.fromData(exifJpeg())),
      );
      expect(await service.retrieveLost(), isNotEmpty);
      when(() => picker.retrieveLostData()).thenThrow(StateError('x'));
      expect(await service.retrieveLost(), isNull);
    });

    test('a denied permission is explained', () async {
      answer(() => throw PlatformException(code: 'camera_access_denied'));
      final result = await service.pick(AvatarSource.camera);
      expect((result as Err).failure, isA<PhotoAccessFailure>());
    });

    test('a file that is not an image is a validation failure', () async {
      answer(() async => XFile.fromData(jpeg));
      final result = await service.pick(AvatarSource.gallery);
      expect((result as Err).failure, isA<ValidationFailure>());
    });
  });

  test('a report has exactly the fields the rules accept', () async {
    final result = await ReportRepositoryImpl(firestore).create(
      reporterId: 'u1',
      targetType: ReportTargetType.user,
      targetId: 'u2',
      reason: ' spam ',
    );
    expect(result.isSuccess, isTrue);
    final data = (await firestore.collection('reports').get()).docs.single
        .data();
    expect(data.remove('createdAt'), isA<Timestamp>());
    expect(data.remove('updatedAt'), isA<Timestamp>());
    expect(data, {
      'reporterId': 'u1',
      'targetType': 'user',
      'targetId': 'u2',
      'reason': 'spam',
      'status': 'open',
    });
  });
}
