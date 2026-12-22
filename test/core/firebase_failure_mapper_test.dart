import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/firebase_failure_mapper.dart';

FirebaseException _fx(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code, message: 'm');

void main() {
  group('mapFirebaseFailure', () {
    test('permission-denied → PermissionFailure', () {
      expect(
        mapFirebaseFailure(_fx('permission-denied')),
        const Failure.permission(message: 'm'),
      );
    });

    test('unavailable → NetworkFailure', () {
      expect(mapFirebaseFailure(_fx('unavailable')), isA<NetworkFailure>());
    });

    test('not-found → NotFoundFailure', () {
      expect(mapFirebaseFailure(_fx('not-found')), isA<NotFoundFailure>());
    });

    test('invalid-argument → ValidationFailure', () {
      expect(
        mapFirebaseFailure(_fx('invalid-argument')),
        isA<ValidationFailure>(),
      );
    });

    test('unknown code → UnknownFailure keeping the message', () {
      expect(
        mapFirebaseFailure(_fx('something-new')),
        const Failure.unknown(message: 'm'),
      );
    });

    test('FirebaseAuthException is mapped by code', () {
      expect(
        mapFirebaseAuthFailure(
          FirebaseAuthException(code: 'network-request-failed'),
        ),
        isA<NetworkFailure>(),
      );
    });

    test('non-Firebase error → UnknownFailure', () {
      expect(mapFirebaseFailure(StateError('x')), const Failure.unknown());
    });
  });

  group('mapFirebaseAuthFailure', () {
    test('refines auth codes into AuthFailure', () {
      expect(
        mapFirebaseAuthFailure(FirebaseAuthException(code: 'user-not-found')),
        isA<AuthFailure>().having(
          (f) => f.code,
          'code',
          AuthErrorCode.invalidCredentials,
        ),
      );
    });

    test('falls back to the generic mapping', () {
      expect(
        mapFirebaseAuthFailure(_fx('permission-denied')),
        isA<PermissionFailure>(),
      );
      expect(mapFirebaseAuthFailure(StateError('x')), isA<UnknownFailure>());
    });
  });
}
