import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/domain/entities/auth_user.dart';
import 'package:vow/features/auth/domain/value_objects/password.dart';

/// Firebase Auth operations (modules/auth §8.1). Failures are
/// `Failure.auth` / `Failure.network` / `Failure.unknown`.
abstract interface class AuthRepository {
  /// Current account, re-emitted on sign-in/out and after [reloadUser].
  Stream<AuthUser?> authStateChanges();

  AuthUser? get currentUser;

  /// Creates the account and sends the verification e-mail (US-01).
  Future<Result<AuthUser>> signUp({
    required String email,
    required Password password,
  });

  Future<Result<AuthUser>> signIn({
    required String email,
    required String password,
  });

  Future<Result<void>> sendEmailVerification();

  /// Reloads the account (BR-02) and refreshes the ID token so callables see
  /// the new `email_verified` claim.
  Future<Result<AuthUser>> reloadUser();

  /// Succeeds for unknown e-mails too (US-03: no account enumeration).
  Future<Result<void>> sendPasswordReset(String email);

  Future<Result<void>> reauthenticate(String password);

  /// BR-08: signs out and clears the local Firestore cache.
  Future<Result<void>> signOut();

  /// BR-09: deletes the Auth account; `onUserDelete` cleans up data.
  Future<Result<void>> deleteAccount();
}
