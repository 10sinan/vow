import 'package:firebase_auth/firebase_auth.dart';

/// Thin wrapper around [FirebaseAuth] so repositories can be unit-tested
/// with a mock. Throws [FirebaseAuthException]s unchanged.
class FirebaseAuthDataSource {
  const new(this._auth);

  final FirebaseAuth _auth;

  /// `userChanges` (not `authStateChanges`) so profile/verification updates
  /// are delivered too.
  Stream<User?> userChanges() => _auth.userChanges();

  User? get currentUser => _auth.currentUser;

  Future<User> createUser(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return cred.user!;
  }

  Future<User> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return cred.user!;
  }

  Future<void> sendEmailVerification() =>
      _requireUser().sendEmailVerification();

  /// Reloads the user and forces a fresh ID token (new `email_verified`).
  Future<User> reload() async {
    await _requireUser().reload();
    final user = _requireUser();
    await user.getIdToken(true);
    return user;
  }

  /// Whether the ID token names the account an admin; [refresh] asks the server
  /// for a new one (modules/admin §8.2).
  Future<bool> hasAdminClaim({required bool refresh}) async {
    final token = await _requireUser().getIdTokenResult(refresh);
    return token.claims?['role'] == 'admin';
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> reauthenticate(String password) async {
    final user = _requireUser();
    final email = user.email;
    if (email == null) {
      throw FirebaseAuthException(code: 'requires-recent-login');
    }
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> delete() => _requireUser().delete();

  User _requireUser() =>
      _auth.currentUser ??
      (throw FirebaseAuthException(code: 'no-current-user'));
}
