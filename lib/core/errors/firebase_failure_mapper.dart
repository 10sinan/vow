import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/failure.dart';

/// Maps a thrown error (usually a [FirebaseException]) to a domain [Failure].
///
/// [FirebaseAuthException] extends [FirebaseException], so both are covered.
/// Use [mapFirebaseAuthFailure] for Auth calls to get [AuthFailure]s.
Failure mapFirebaseFailure(Object error) {
  if (error is TimeoutException) return const Failure.network();
  if (error is! FirebaseException) {
    return const Failure.unknown();
  }
  final message = error.message;
  return switch (error.code) {
    'permission-denied' ||
    'unauthenticated' ||
    'unauthorized' => Failure.permission(message: message),
    'unavailable' ||
    'network-request-failed' ||
    'retry-limit-exceeded' ||
    'deadline-exceeded' => Failure.network(message: message),
    'not-found' ||
    'object-not-found' ||
    'user-not-found' => Failure.notFound(message: message),
    'invalid-argument' ||
    'failed-precondition' ||
    'already-exists' => Failure.validation(message: message),
    'canceled' => Failure.cancelled(message: message),
    _ => Failure.unknown(message: message),
  };
}

/// Maps a Firebase Auth error to a [Failure], refining auth codes into
/// [AuthFailure] (modules/auth BR-10). Anything else falls back to
/// [mapFirebaseFailure].
Failure mapFirebaseAuthFailure(Object error) {
  if (error is! FirebaseAuthException) return mapFirebaseFailure(error);
  final code = switch (error.code) {
    // BR-10: never reveal whether the account exists.
    'wrong-password' ||
    'user-not-found' ||
    'invalid-credential' ||
    'invalid-login-credentials' => AuthErrorCode.invalidCredentials,
    'invalid-email' => AuthErrorCode.invalidEmail,
    'email-already-in-use' => AuthErrorCode.emailInUse,
    'weak-password' ||
    'password-does-not-meet-requirements' => AuthErrorCode.weakPassword,
    'too-many-requests' => AuthErrorCode.tooManyRequests,
    'requires-recent-login' => AuthErrorCode.requiresRecentLogin,
    'user-disabled' => AuthErrorCode.userDisabled,
    _ => null,
  };
  return code == null
      ? mapFirebaseFailure(error)
      : Failure.auth(code, message: error.message);
}
