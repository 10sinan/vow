import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart'
    show FirebaseFunctionsException;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/data/datasources/profile_functions_data_source.dart';
import 'package:vow/features/auth/data/datasources/user_firestore_data_source.dart';
import 'package:vow/features/auth/data/repositories/user_repository_impl.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/auth/domain/value_objects/username.dart';

class _MockFunctions extends Mock implements ProfileFunctionsDataSource;

final Username _username = (Username.create('ayse') as Success<Username>).value;

void main() {
  late FakeFirebaseFirestore firestore;
  late _MockFunctions functions;
  late UserRepositoryImpl repo;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    functions = _MockFunctions();
    repo = UserRepositoryImpl(UserFirestoreDataSource(firestore), functions);
  });

  test('why the account is blocked, and until when (modules/admin)', () async {
    final until = DateTime.utc(2027, 1, 20, 9);
    await firestore.doc('users/u1').set({
      'uid': 'u1',
      'status': 'suspended',
      'suspendedUntil': Timestamp.fromDate(until),
    });
    await firestore.doc('users/u1/private/data').set({
      'email': 'a@b.co',
      'moderation': {'status': 'suspended', 'reason': 'Hakaret', 'until': null},
    });
    final user = await repo.watchUser('u1').first;
    expect(user!.suspendedUntil!.isAtSameMomentAs(until), isTrue);
    expect(await repo.watchBlockReason('u1').first, 'Hakaret');
    await firestore.doc('users/u2/private/data').set({'email': 'b@b.co'});
    expect(await repo.watchBlockReason('u2').first, isNull);
  });

  group('watchUser', () {
    test('emits null until onUserCreate writes the document', () async {
      final stream = repo.watchUser('u1');
      final expectation = expectLater(
        stream,
        emitsInOrder([
          isNull,
          isA<AppUser>()
              .having((u) => u.username, 'username', isNull)
              .having((u) => u.isProfileComplete, 'complete', isFalse),
        ]),
      );
      await Future<void>.delayed(Duration.zero);
      await firestore.doc('users/u1').set({
        'uid': 'u1',
        'username': null,
        'displayName': '',
        'status': 'active',
        'globalRole': 'user',
        'timezone': 'Europe/Istanbul',
        'locale': 'tr',
        'createdAt': Timestamp.now(),
        'stats': {'totalScore': 0},
      });
      await expectation;
    });

    test('maps every field to the domain', () async {
      await firestore.doc('users/u1').set({
        'uid': 'u1',
        'username': 'ayse',
        'displayName': 'Ayşe',
        'status': 'suspended',
        'globalRole': 'admin',
        'timezone': 'Asia/Tokyo',
        'locale': 'en',
      });
      final user = await repo.watchUser('u1').first;
      expect(
        user,
        const AppUser(
          uid: 'u1',
          username: 'ayse',
          displayName: 'Ayşe',
          status: UserStatus.suspended,
          globalRole: GlobalRole.admin,
          timezone: 'Asia/Tokyo',
          locale: 'en',
        ),
      );
    });

    test('unknown status values fail closed (banned)', () async {
      await firestore.doc('users/u1').set({'uid': 'u1', 'status': 'weird'});
      final user = await repo.watchUser('u1').first;
      expect(user!.status, UserStatus.banned);
    });

    test('falls back to the document id when uid is missing', () async {
      await firestore.doc('users/u9').set({'username': 'x_y'});
      expect((await repo.watchUser('u9').first)!.uid, 'u9');
    });
  });

  group('completeProfile', () {
    Future<Result<void>> call() => repo.completeProfile(
      username: _username,
      displayName: '  Ayşe ',
      timezone: 'Europe/Istanbul',
    );

    void throws(String code, [String? message]) =>
        when(
          () => functions.completeProfile(
            username: any(named: 'username'),
            displayName: any(named: 'displayName'),
            timezone: any(named: 'timezone'),
          ),
        ).thenThrow(
          FirebaseFunctionsException(code: code, message: message ?? code),
        );

    test('sends normalized values to the callable', () async {
      when(
        () => functions.completeProfile(
          username: any(named: 'username'),
          displayName: any(named: 'displayName'),
          timezone: any(named: 'timezone'),
        ),
      ).thenAnswer((_) async {});
      expect((await call()).isSuccess, isTrue);
      verify(
        () => functions.completeProfile(
          username: 'ayse',
          displayName: 'Ayşe',
          timezone: 'Europe/Istanbul',
        ),
      ).called(1);
    });

    test('already-exists → usernameTaken', () async {
      throws('already-exists', 'username-taken');
      final f = (await call() as Err<void>).failure;
      expect((f as AuthFailure).code, AuthErrorCode.usernameTaken);
    });

    test('failed-precondition (unverified) → emailNotVerified', () async {
      throws('failed-precondition', 'email-not-verified');
      final f = (await call() as Err<void>).failure;
      expect((f as AuthFailure).code, AuthErrorCode.emailNotVerified);
    });

    test('second call → profileAlreadyCompleted', () async {
      throws('failed-precondition', 'profile-already-completed');
      final f = (await call() as Err<void>).failure;
      expect((f as AuthFailure).code, AuthErrorCode.profileAlreadyCompleted);
    });

    test('invalid-argument → ValidationFailure', () async {
      throws('invalid-argument', 'invalid-timezone');
      expect((await call() as Err<void>).failure, isA<ValidationFailure>());
    });

    test('unavailable → NetworkFailure', () async {
      throws('unavailable');
      expect((await call() as Err<void>).failure, isA<NetworkFailure>());
    });
  });
}
