import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/callable_failure_mapper.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/data/datasources/check_in_firestore_data_source.dart';
import 'package:vow/features/checkins/data/datasources/check_in_functions_data_source.dart';
import 'package:vow/features/checkins/data/datasources/proof_storage_data_source.dart';
import 'package:vow/features/checkins/data/repositories/check_in_repository_impl.dart';
import 'package:vow/features/checkins/data/repositories/proof_photo_repository_impl.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/entities/reaction.dart';
import 'package:vow/features/reviews/data/repositories/review_repository_impl.dart';

import '../check_in_samples.dart';

class _MockFunctions extends Mock implements CheckInFunctionsDataSource;

class _MockStorage extends Mock implements FirebaseStorage;

class _MockReference extends Mock implements Reference;

FirebaseFunctionsException _error(
  String code,
  String message, [
  Object? details,
]) =>
    FirebaseFunctionsException(code: code, message: message, details: details);

void main() {
  late FakeFirebaseFirestore firestore;
  late _MockFunctions functions;
  late CheckInRepositoryImpl checkIns;
  late ReviewRepositoryImpl reviews;

  setUp(() {
    registerFallbackValue(<String, Object?>{});
    firestore = FakeFirebaseFirestore();
    functions = _MockFunctions();
    final store = CheckInFirestoreDataSource(firestore);
    checkIns = CheckInRepositoryImpl(store, functions);
    reviews = ReviewRepositoryImpl(firestore, store, functions);
    when(() => functions.call(any(), any())).thenAnswer((_) async => {});
  });

  T value<T>(Result<T> result) => (result as Success<T>).value;
  Map<String, Object?> sent(String name) =>
      verify(() => functions.call(name, captureAny())).captured.single
          as Map<String, Object?>;

  Future<void> store(
    int day, {
    String uid = 'u1',
    String challengeId = 'c1',
    String status = 'pending_review',
    int deadline = 48,
  }) {
    final key = CalendarDay(2027, 1, day).key;
    return firestore.doc('dailyCheckIns/${challengeId}_${uid}_$key').set({
      'challengeId': challengeId,
      'userId': uid,
      'dayKey': key,
      'status': status,
      'revision': 'r$day',
      'note': null,
      'mediaIds': ['m$day'],
      'statusDeadline': Timestamp.fromDate(
        activeNow.add(Duration(hours: deadline)),
      ),
      'submittedAt': Timestamp.fromDate(activeNow),
      'lastReviewId': null,
      'extraProofUsed': false,
      'appealUsed': false,
      'appealReason': null,
    });
  }

  group('reading', () {
    test('every field', () async {
      await store(13);
      final c = await checkIns.watch('c1_u1_20270113').first;
      expect(
        c.copyWith(deadline: c.deadline?.toUtc(), submittedAt: null),
        checkIn(
          revision: 'r13',
          note: null,
          mediaIds: ['m13'],
          left: const Duration(hours: 48),
        ).copyWith(submittedAt: null),
      );
      expect(c.photoPath('m13'), 'proofs/c1/u1/c1_u1_20270113/m13.jpg');
    });

    test('a missed day, as the scheduler writes it', () async {
      await firestore.doc('dailyCheckIns/c1_u1_20270112').set({
        'challengeId': 'c1',
        'userId': 'u1',
        'dayKey': '20270112',
        'note': null,
        'mediaIds': <String>[],
        'status': 'missed',
        'submittedAt': null,
        'statusDeadline': null,
        'revision': 'x',
        'lastReviewId': null,
        'extraProofUsed': false,
        'appealUsed': false,
        'appealReason': null,
        'pointsAwarded': -5,
      });
      final c = await checkIns.watch('c1_u1_20270112').first;
      expect(c.status, CheckInStatus.missed);
      expect((c.submittedAt, c.deadline, c.note), (null, null, null));
      expect(c.mediaIds, isEmpty);
      expect(c.pointsAwarded, -5);
    });

    test('no points before the result is final', () async {
      await store(13);
      final c = await checkIns.watch('c1_u1_20270113').first;
      expect(c.pointsAwarded, isNull);
    });

    test('every status of the server is known', () {
      final source = File('functions/src/domain/checkIn.ts').readAsStringSync();
      final union = source
          .split('export type CheckInStatus =')[1]
          .split(';')
          .first;
      expect(
        {for (final m in RegExp('"([a-z_]+)"').allMatches(union)) m.group(1)},
        {for (final s in CheckInStatus.values) s.wire},
      );
      // Allows nothing.
      expect(CheckInStatus.parse('new'), CheckInStatus.missed);
    });

    test('the own ones by day, or only the latest', () async {
      for (final day in [13, 11, 12]) {
        await store(day);
      }
      await store(13, uid: 'u2');
      await store(13, challengeId: 'c2');
      final all = await checkIns.watchOwn('c1', 'u1').first;
      expect([for (final c in all) c.day.day], [11, 12, 13]);
      final latest = await checkIns
          .watchOwn('c1', 'u1', from: CalendarDay(2027, 1, 12))
          .first;
      expect([for (final c in latest) c.day.day], [12, 13]);
    });

    test('the feed comes in pages, latest day first', () async {
      for (var i = 0; i < 25; i++) {
        await store(11 + i % 7, uid: 'p$i');
      }
      final first = value(await checkIns.feed('c1'));
      expect(first.items, hasLength(20));
      expect(first.items.first.day.day, 17);
      final second = value(await checkIns.feed('c1', after: first.next));
      expect(second.items, hasLength(5));
      expect(second.items.last.day.day, 11);
      expect(second.next, isNull);
      expect({
        for (final c in [...first.items, ...second.items]) c.id,
      }, hasLength(25));
    });

    test(
      'the queue: what waits for the moderator, most urgent first',
      () async {
        await store(11, deadline: 5);
        await store(12, deadline: 3, status: 'appealed');
        await store(13, deadline: 4);
        await store(14, deadline: 1, status: 'needs_more_proof');
        await store(15, deadline: 2, status: 'approved');
        final queue = await reviews.watchQueue('c1').first;
        expect([for (final c in queue) c.day.day], [12, 13, 11]);
      },
    );

    test('the history, oldest first, without unknown decisions', () async {
      Future<void> decided(String id, String decision, int hour) =>
          firestore.doc('checkInReviews/$id').set({
            'checkInId': 'x',
            'challengeId': 'c1',
            'reviewerId': 'mod',
            'decision': decision,
            'reason': 'because',
            'createdAt': Timestamp.fromDate(
              activeNow.add(Duration(hours: hour)),
            ),
          });
      await decided('b', 'appeal', 2);
      await decided('a', 'reject', 1);
      await decided('c', 'something_new', 3);
      final history = await reviews.watchHistory('c1', 'x').first;
      expect(
        [for (final r in history) r.decision],
        [ReviewDecision.reject, ReviewDecision.appeal],
      );
    });

    test('every decision of the server is known', () {
      final source = File('functions/src/domain/checkIn.ts').readAsStringSync();
      final outcomes = source.split('const OUTCOME')[1].split('};').first;
      expect(
        {
          for (final m in RegExp(
            r'^  ([a-z_]+): \{',
            multiLine: true,
          ).allMatches(outcomes))
            m.group(1),
        },
        {for (final d in ReviewDecision.values) d.wire},
      );
    });

    test('a check-in that is gone is a failure', () async {
      await expectLater(
        checkIns.watch('gone'),
        emitsError(isA<NotFoundFailure>()),
      );
    });
  });

  group('callables', () {
    final camera = NewPhoto(
      'new-1',
      PreparedPhoto(
        jpeg: Uint8List(3),
        width: 1080,
        height: 1920,
        source: ProofSource.camera,
        capturedAt: activeNow,
      ),
      isUploaded: true,
    );
    final gallery = NewPhoto(
      'new-2',
      PreparedPhoto(
        jpeg: Uint8List(3),
        width: 800,
        height: 600,
        source: ProofSource.gallery,
      ),
    );
    final cameraJson = {
      'mediaId': 'new-1',
      'width': 1080,
      'height': 1920,
      'source': 'camera',
      'capturedAt': activeNow.millisecondsSinceEpoch,
    };
    const galleryJson = {
      'mediaId': 'new-2',
      'width': 800,
      'height': 600,
      'source': 'gallery',
    };

    test('submitting', () async {
      await checkIns.submit(
        'c1',
        activeDay,
        note: 'done',
        photos: [camera, gallery],
      );
      expect(sent('submitCheckIn'), {
        'challengeId': 'c1',
        'dayKey': '20270113',
        'note': 'done',
        'photos': [cameraJson, galleryJson],
      });
    });

    test('editing names the photos that stay', () async {
      await checkIns.edit(
        'x',
        revision: 'r1',
        note: null,
        photos: [const SavedPhoto('old'), gallery],
      );
      expect(sent('updateCheckIn'), {
        'checkInId': 'x',
        'revision': 'r1',
        'note': null,
        'photos': [
          {'mediaId': 'old'},
          galleryJson,
        ],
      });
    });

    test('the others', () async {
      await checkIns.delete('x', revision: 'r1');
      expect(sent('deleteCheckIn'), {'checkInId': 'x', 'revision': 'r1'});
      await checkIns.addProof('x', [gallery]);
      expect(sent('addExtraProof'), {
        'checkInId': 'x',
        'photos': [galleryJson],
      });
      await checkIns.appeal('x', 'look again');
      expect(sent('appealCheckIn'), {'checkInId': 'x', 'reason': 'look again'});
      await checkIns.react('x', Reaction.clap);
      expect(sent('reactToCheckIn'), {'checkInId': 'x', 'reaction': 'clap'});
      await checkIns.react('x', null);
      expect(sent('reactToCheckIn'), {'checkInId': 'x', 'reaction': null});
      await reviews.decide(
        'x',
        revision: 'r1',
        decision: ReviewDecision.requestMoreProof,
      );
      expect(sent('reviewCheckIn'), {
        'checkInId': 'x',
        'revision': 'r1',
        'decision': 'request_more_proof',
        'reason': null,
      });
    });

    test('a refusal arrives as a failure', () async {
      when(
        () => functions.call(any(), any()),
      ).thenThrow(_error('aborted', 'check-in-changed', <Object?, Object?>{}));
      final result = await checkIns.delete('x', revision: 'r1');
      expect(
        (result as Err).failure,
        const Failure.checkIn(
          CheckInErrorCode.changed,
          message: 'check-in-changed',
        ),
      );
    });
  });

  group('error mapping (§11)', () {
    test('knows exactly the names of the server', () {
      final names = {
        for (final m in RegExp('"([a-z-]+)"').allMatches(
          File('functions/src/domain/checkInError.ts')
              .readAsStringSync()
              .split('/** Which photo')
              .first,
        ))
          m.group(1)!,
      };
      expect(names, hasLength(16));
      expect({for (final c in CheckInErrorCode.values) c.wire}, names);
    });

    test('carries what the error is about', () {
      expect(
        mapCheckInFailure(
          _error('failed-precondition', 'photo-missing', {'mediaId': 'm1'}),
        ),
        const Failure.checkIn(
          CheckInErrorCode.photoMissing,
          mediaId: 'm1',
          message: 'photo-missing',
        ),
      );
    });

    test('each module only reads its own names', () {
      final error = _error('failed-precondition', 'window-closed');
      expect(mapChallengeFailure(error), isA<UnknownFailure>());
      expect(
        mapCheckInFailure(_error('not-found', 'invalid-code')),
        isA<UnknownFailure>(),
      );
      // In both.
      final denied = _error('permission-denied', 'not-allowed');
      expect(mapChallengeFailure(denied), isA<ChallengeFailure>());
      expect(mapCheckInFailure(denied), isA<CheckInFailure>());
    });

    test('account and transport problems', () {
      expect(
        mapCheckInFailure(_error('failed-precondition', 'email-not-verified')),
        isA<AuthFailure>().having(
          (f) => f.code,
          'code',
          AuthErrorCode.emailNotVerified,
        ),
      );
      expect(
        mapCheckInFailure(_error('unavailable', 'x')),
        isA<NetworkFailure>(),
      );
      expect(
        mapCheckInFailure(_error('permission-denied', 'account-blocked')),
        isA<PermissionFailure>(),
      );
      expect(mapCheckInFailure(TimeoutException('x')), isA<NetworkFailure>());
    });
  });

  group('photos', () {
    late _MockStorage storage;
    late _MockReference file;
    late ProofPhotoRepositoryImpl photos;

    setUp(() {
      registerFallbackValue(Uint8List(0));
      registerFallbackValue(SettableMetadata());
      storage = _MockStorage();
      file = _MockReference();
      when(() => storage.ref(any())).thenReturn(file);
      photos = ProofPhotoRepositoryImpl(
        CheckInFirestoreDataSource(firestore),
        ProofStorageDataSource(storage),
      );
    });

    test('an ID the server and the Storage rules accept', () {
      final ids = {for (var i = 0; i < 20; i++) photos.newId()};
      expect(ids, hasLength(20));
      expect(ids, everyElement(matches(RegExp(r'^[A-Za-z0-9_-]{16,64}$'))));
    });

    test('are read as bytes, never through a public address (D15)', () async {
      final bytes = Uint8List.fromList([1, 2]);
      when(() => file.getData(any())).thenAnswer((_) async => bytes);
      expect(value(await photos.load('proofs/a.jpg')), bytes);
      verify(() => storage.ref('proofs/a.jpg')).called(1);
      verifyNever(() => file.getDownloadURL());
    });

    test('that cannot be read say why', () async {
      when(() => file.getData(any())).thenThrow(
        FirebaseException(plugin: 'firebase_storage', code: 'unauthorized'),
      );
      expect((await photos.load('x') as Err).failure, isA<PermissionFailure>());
    });

    test('know where they come from', () async {
      for (final (id, source) in [('a', 'camera'), ('b', 'gallery')]) {
        await firestore.doc('proofMedia/$id').set({
          'challengeId': 'c1',
          'checkInId': 'x',
          'source': source,
        });
      }
      expect(await photos.watchMedia('c1', 'x').first, [
        (id: 'a', source: ProofSource.camera),
        (id: 'b', source: ProofSource.gallery),
      ]);
    });
  });
}
