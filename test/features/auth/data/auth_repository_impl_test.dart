import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/data/datasources/firebase_auth_data_source.dart';
import 'package:vow/features/auth/data/datasources/user_firestore_data_source.dart';
import 'package:vow/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:vow/features/auth/domain/entities/auth_user.dart';
import 'package:vow/features/auth/domain/value_objects/password.dart';

class _MockAuth extends Mock implements FirebaseAuthDataSource;

class _MockUsers extends Mock implements UserFirestoreDataSource;

class _MockUser extends Mock implements User;

User _user({bool verified = false}) {
  final u = _MockUser();
  when(() => u.uid).thenReturn('u1');
  when(() => u.email).thenReturn('a@b.co');
  when(() => u.emailVerified).thenReturn(verified);
  return u;
}

final Password _password =
    (Password.create('secret123') as Success<Password>).value;

void main() {
  late _MockAuth auth;
  late _MockUsers users;
  late AuthRepositoryImpl repo;

  setUp(() {
    auth = _MockAuth();
    users = _MockUsers();
    repo = AuthRepositoryImpl(auth, users);
  });

  Failure failureOf<T>(Result<T> r) => (r as Err<T>).failure;

  group('signIn', () {
    test('returns the AuthUser and trims the e-mail', () async {
      when(() => auth.signIn(any(), any())).thenAnswer((_) async => _user());
      final r = await repo.signIn(email: ' a@b.co ', password: 'pw');
      expect(
        r,
        isA<Success<AuthUser>>().having(
          (s) => s.value,
          'value',
          const AuthUser(uid: 'u1', email: 'a@b.co', emailVerified: false),
        ),
      );
      verify(() => auth.signIn('a@b.co', 'pw')).called(1);
    });

    // BR-10: the same failure whether the password or the account is wrong.
    for (final code in [
      'wrong-password',
      'user-not-found',
      'invalid-credential',
      'invalid-login-credentials',
    ]) {
      test('$code → invalidCredentials', () async {
        when(() => auth.signIn(any(), any()))
            .thenThrow(FirebaseAuthException(code: code));
        final r = await repo.signIn(email: 'a@b.co', password: 'pw');
        expect(
          failureOf(r),
          isA<AuthFailure>().having(
            (f) => f.code,
            'code',
            AuthErrorCode.invalidCredentials,
          ),
        );
      });
    }

    final mapped = {
      'too-many-requests': AuthErrorCode.tooManyRequests,
      'user-disabled': AuthErrorCode.userDisabled,
      'invalid-email': AuthErrorCode.invalidEmail,
    };
    for (final MapEntry(key: code, value: expected) in mapped.entries) {
      test('$code → $expected', () async {
        when(() => auth.signIn(any(), any()))
            .thenThrow(FirebaseAuthException(code: code));
        final r = await repo.signIn(email: 'a@b.co', password: 'pw');
        expect((failureOf(r) as AuthFailure).code, expected);
      });
    }

    test('network-request-failed → NetworkFailure', () async {
      when(() => auth.signIn(any(), any()))
          .thenThrow(FirebaseAuthException(code: 'network-request-failed'));
      final r = await repo.signIn(email: 'a@b.co', password: 'pw');
      expect(failureOf(r), isA<NetworkFailure>());
    });

    test('non-Firebase errors → UnknownFailure', () async {
      when(() => auth.signIn(any(), any())).thenThrow(StateError('boom'));
      final r = await repo.signIn(email: 'a@b.co', password: 'pw');
      expect(failureOf(r), isA<UnknownFailure>());
    });
  });

  group('signUp', () {
    test('creates the account and sends the verification e-mail', () async {
      when(() => auth.createUser(any(), any()))
          .thenAnswer((_) async => _user());
      when(() => auth.sendEmailVerification()).thenAnswer((_) async {});
      final r = await repo.signUp(email: 'a@b.co', password: _password);
      expect(r.isSuccess, isTrue);
      verify(() => auth.createUser('a@b.co', 'secret123')).called(1);
      verify(() => auth.sendEmailVerification()).called(1);
    });

    test('still succeeds if the verification e-mail fails', () async {
      when(() => auth.createUser(any(), any()))
          .thenAnswer((_) async => _user());
      when(() => auth.sendEmailVerification())
          .thenThrow(FirebaseAuthException(code: 'too-many-requests'));
      final r = await repo.signUp(email: 'a@b.co', password: _password);
      expect(r.isSuccess, isTrue);
    });

    test('email-already-in-use → emailInUse', () async {
      when(() => auth.createUser(any(), any()))
          .thenThrow(FirebaseAuthException(code: 'email-already-in-use'));
      final r = await repo.signUp(email: 'a@b.co', password: _password);
      expect((failureOf(r) as AuthFailure).code, AuthErrorCode.emailInUse);
    });

    test('weak-password → weakPassword', () async {
      when(() => auth.createUser(any(), any()))
          .thenThrow(FirebaseAuthException(code: 'weak-password'));
      final r = await repo.signUp(email: 'a@b.co', password: _password);
      expect((failureOf(r) as AuthFailure).code, AuthErrorCode.weakPassword);
    });
  });

  group('sendPasswordReset (US-03)', () {
    test('succeeds for a known e-mail', () async {
      when(() => auth.sendPasswordReset(any())).thenAnswer((_) async {});
      expect((await repo.sendPasswordReset('a@b.co')).isSuccess, isTrue);
    });

    test('succeeds for an unknown e-mail too', () async {
      when(() => auth.sendPasswordReset(any()))
          .thenThrow(FirebaseAuthException(code: 'user-not-found'));
      expect((await repo.sendPasswordReset('x@y.co')).isSuccess, isTrue);
    });

    test('still reports network errors', () async {
      when(() => auth.sendPasswordReset(any()))
          .thenThrow(FirebaseAuthException(code: 'network-request-failed'));
      final r = await repo.sendPasswordReset('a@b.co');
      expect(failureOf(r), isA<NetworkFailure>());
    });
  });

  group('reloadUser / authStateChanges', () {
    test('re-emits the reloaded user on authStateChanges', () async {
      final changes = StreamController<User?>();
      when(() => auth.userChanges()).thenAnswer((_) => changes.stream);
      when(() => auth.reload()).thenAnswer((_) async => _user(verified: true));

      final seen = <AuthUser?>[];
      final sub = repo.authStateChanges().listen(seen.add);
      changes.add(_user());
      await pumpEventQueue();
      await repo.reloadUser();
      await pumpEventQueue();

      expect(seen.map((u) => u?.emailVerified), [false, true]);
      await sub.cancel();
      await changes.close();
    });

    test('drops consecutive duplicates', () async {
      final changes = StreamController<User?>();
      when(() => auth.userChanges()).thenAnswer((_) => changes.stream);
      final seen = <AuthUser?>[];
      final sub = repo.authStateChanges().listen(seen.add);
      changes
        ..add(_user())
        ..add(_user())
        ..add(null);
      await pumpEventQueue();
      expect(seen, hasLength(2));
      await sub.cancel();
      await changes.close();
    });
  });

  group('signOut (BR-08)', () {
    test('signs out and clears the local cache', () async {
      when(() => auth.signOut()).thenAnswer((_) async {});
      when(() => users.clearLocalCache()).thenAnswer((_) async {});
      expect((await repo.signOut()).isSuccess, isTrue);
      verifyInOrder([() => auth.signOut(), () => users.clearLocalCache()]);
    });

    test('succeeds even if clearing the cache fails', () async {
      when(() => auth.signOut()).thenAnswer((_) async {});
      when(() => users.clearLocalCache()).thenThrow(StateError('busy'));
      expect((await repo.signOut()).isSuccess, isTrue);
    });
  });

  group('reauthenticate / deleteAccount (BR-09)', () {
    test('wrong password → invalidCredentials', () async {
      when(() => auth.reauthenticate(any()))
          .thenThrow(FirebaseAuthException(code: 'wrong-password'));
      final r = await repo.reauthenticate('nope');
      expect(
        (failureOf(r) as AuthFailure).code,
        AuthErrorCode.invalidCredentials,
      );
    });

    test('requires-recent-login → requiresRecentLogin', () async {
      when(() => auth.delete())
          .thenThrow(FirebaseAuthException(code: 'requires-recent-login'));
      final r = await repo.deleteAccount();
      expect(
        (failureOf(r) as AuthFailure).code,
        AuthErrorCode.requiresRecentLogin,
      );
    });

    test('deletes the account', () async {
      when(() => auth.delete()).thenAnswer((_) async {});
      expect((await repo.deleteAccount()).isSuccess, isTrue);
    });
  });
}
