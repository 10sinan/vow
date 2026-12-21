import 'package:firebase_auth/firebase_auth.dart';
import 'package:vow/core/errors/failure.dart';

/// Maps a thrown error (usually a [FirebaseException]) to a domain [Failure].
///
/// [FirebaseAuthException] extends [FirebaseException], so both are covered.
/// Auth-specific codes are refined in Prompt 02.
Failure mapFirebaseFailure(Object error) {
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
    'deadline-exceeded' => Failure.network(message: message),
    'not-found' ||
    'object-not-found' ||
    'user-not-found' => Failure.notFound(message: message),
    'invalid-argument' ||
    'failed-precondition' ||
    'already-exists' => Failure.validation(message: message),
    _ => Failure.unknown(message: message),
  };
}

/// Convenience for callers that only hold a [FirebaseAuthException].
Failure mapFirebaseAuthFailure(FirebaseAuthException error) =>
    mapFirebaseFailure(error);
